--!strict
-- Windows that can open from the menu and while walking: the case book, teams, the
-- player's own room and the settings. Also the short messages from the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local AudioController = require(script.Parent.AudioController)
local Choices = require(Shared.Content.Clinic.Choices)
local CodexUI = require(Client.UI.CodexUI)
local DecorUI = require(Client.UI.DecorUI)
local Locale = require(script.Parent.Locale)
local Make = require(Client.UI.Make)
local PartyUI = require(Client.UI.PartyUI)
local Remotes = require(Shared.Remotes)
local RoomController = require(script.Parent.RoomController)
local SettingsUI = require(Client.UI.SettingsUI)
local Theme = require(Client.UI.UITheme)
local Types = require(Shared.Types)

export type Profile = {
	xp: number,
	coins: number,
	codex: { [string]: number },
	owned: { [string]: boolean },
	room: { [string]: string },
	settings: { [string]: number },
}

local NOTICE_SECONDS = 4

local PanelController = {}

local content: any = nil
local request: any = nil
local toast: any = nil
local shown: string? = nil -- "codex" | "teams" | "room" | "settings"
local profile: Profile? = nil
local teams: { PartyUI.Team } = {}
local asked: { [number]: boolean } = {}
local requests: { PartyUI.Request } = {}
local codexState: CodexUI.State = {}
local slot = "wall"
local noticeCount = 0
local toggleLanguage: () -> ()
local onTeams: () -> ()

local render: (boolean?) -> ()

local function send(name: string, ...: any)
	Remotes.get(name):FireServer(...)
end

-- The player's own exam room, or the first one that is free.
local function findRoom(owner: number?): any
	for index, room in Choices.rooms do
		if string.find(room.id, "Consult") then
			local model = RoomController.building():WaitForChild(`Clinic{index}`)
			if model:GetAttribute("Owner") == owner then
				return room
			end
		end
	end
	return nil
end

local function close()
	PanelController.open(nil)
end

local function renderRequest()
	Make.clear(request)
	local first = requests[1]
	if first then
		PartyUI.renderRequest(request, first, function(accepted)
			table.remove(requests, 1)
			send("TeamAnswer", first.id, accepted)
			renderRequest()
		end)
	end
end

function render(animate: boolean?)
	Make.clear(content)
	local progress = profile
	if not shown or not progress then
		return
	elseif shown == "codex" then
		CodexUI.render(content, progress.codex, codexState, {
			close = close,
			filter = function(department)
				codexState.department = department
				render()
			end,
			open = function(page)
				codexState.page = page
				render()
			end,
		}, animate == true)
	elseif shown == "teams" then
		PartyUI.render(content, teams, asked, function(id)
			asked[id] = true
			send("TeamAsk", id)
			render()
		end, close, animate == true)
	elseif shown == "room" then
		local own = findRoom(Players.LocalPlayer.UserId)
		DecorUI.render(content, progress, if own then Locale.pick(own.name) else nil, slot, {
			close = close,
			choose = function(id)
				slot = id
				render()
			end,
			put = function(id, item)
				send("RoomDecorate", id, item)
			end,
			claim = function()
				local free = findRoom(nil)
				if free then
					send("RoomClaim", free.id)
				else
					PanelController.notify(Locale.get("roomsFull"))
				end
			end,
		}, animate == true)
	else
		SettingsUI.render(content, {
			close = close,
			setVolume = function(group, volume)
				AudioController.setVolume(group, volume)
				progress.settings[group] = volume
				send("SaveSetting", group, volume)
				render()
			end,
			toggleLanguage = toggleLanguage,
		}, animate == true)
	end
end

function PanelController.open(name: string?)
	shown = name
	if name then
		table.clear(asked)
		AudioController.play("open")
	else
		AudioController.play("close")
	end
	render(true)
end

function PanelController.refresh()
	render()
	renderRequest()
end

-- `useVolumes` is for the moment the saved progress arrives.
function PanelController.setProfile(new: Profile, useVolumes: boolean)
	if useVolumes then
		for group, volume in new.settings do
			AudioController.setVolume(group, volume)
		end
	end
	profile = new
	render()
end

function PanelController.teamCount(): number
	return #teams
end

function PanelController.notify(text: string)
	noticeCount += 1
	local count = noticeCount
	toast.Text = text
	toast.Visible = true
	task.delay(NOTICE_SECONDS, function()
		if noticeCount == count then
			toast.Visible = false
		end
	end)
end

-- `onChange` hears when the list of teams changes.
function PanelController.start(language: () -> (), onChange: () -> ())
	toggleLanguage, onTeams = language, onChange
	local root = Make.layer("Panels", {
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 5, -- over the menu and the shift
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	local function sheet(name: string, order: number): any
		return Make.new("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = order,
			Parent = root,
		})
	end
	request = sheet("Request", 1)
	content = sheet("Content", 2)
	toast = Make.new("TextLabel", {
		Name = "Notice",
		Visible = false,
		BackgroundColor3 = Theme.ink,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -30),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 42),
		Font = Theme.bold,
		TextSize = Theme.body,
		TextColor3 = Theme.onAccent,
		ZIndex = 3,
		Parent = root,
	}, { Make.corner(Theme.pill), Make.padding(20, 0) })

	Remotes.get("Notice").OnClientEvent:Connect(function(text: Types.Text)
		PanelController.notify(Locale.pick(text))
		-- A room may have changed hands.
		if shown == "room" then
			render()
		end
	end)
	Remotes.get("TeamList").OnClientEvent:Connect(function(new)
		teams = new
		if shown == "teams" then
			render()
		end
		onTeams()
	end)
	Remotes.get("TeamRequest").OnClientEvent:Connect(function(id, name, seconds)
		for _, waiting in requests do
			if waiting.id == id then
				return
			end
		end
		local new = { id = id, name = name }
		table.insert(requests, new)
		AudioController.play("good")
		renderRequest()
		task.delay(seconds, function()
			local index = table.find(requests, new)
			if index then
				table.remove(requests, index)
				renderRequest()
			end
		end)
	end)
end

return PanelController
