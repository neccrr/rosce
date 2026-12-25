--!strict
-- Decides which screen is shown and connects it to the server.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = script.Parent

local CameraController = require(Client.Controllers.CameraController)
local Hud = require(Client.UI.Hud)
local Lobby = require(Client.UI.Lobby)
local Locale = require(Client.Controllers.Locale)
local Make = require(Client.UI.Make)
local Remotes = require(Shared.Remotes)
local Results = require(Client.UI.Results)
local TargetController = require(Client.Controllers.TargetController)
local Theme = require(Client.UI.Theme)
local Types = require(Shared.Types)

local CONFIRM_SECONDS = 3
local LOW_TIME = 60
local MAX_READINGS = 60
local DESIGN_SIZE = Vector2.new(1280, 720)

type Screen = "lobby" | "station" | "card" | "report"

local screen: Screen = "lobby"
local lobbyState: Types.LobbyState? = nil
local view: Hud.View? = nil
local card: Types.ScoreCard? = nil
local cardHasNext = false
local report: Types.ExamReport? = nil
local timerLabel: any = nil

local gui = Make.new("ScreenGui", {
	Name = "OsceGui",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
})
local uiScale = Make.new("UIScale")
local root = Make.new("Frame", {
	Name = "Root",
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	Parent = gui,
}, { uiScale })

-- Small screens get a smaller interface, but never so small that text is unreadable.
local function updateScale()
	local size = gui.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local scale = math.clamp(math.min(size.X / DESIGN_SIZE.X, size.Y / DESIGN_SIZE.Y), 0.7, 1.5)
	uiScale.Scale = scale
	root.Size = UDim2.fromScale(1 / scale, 1 / scale)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateScale)
updateScale()

-- The menu does all the moving, and the thumbstick and jump button would cover it.
GuiService.TouchControlsEnabled = false

-- Chat and the player list sit on top of the station panels.
local function setRobloxPanels(visible: boolean)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, visible)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, visible)
end

local render: () -> ()

local function send(name: string, ...: any)
	Remotes.get(name):FireServer(...)
end

local function toggleLanguage()
	Locale.toggle()
	render()
end

local function selectedTool(current: Hud.View): Types.Tool?
	for _, tool in current.start.tools do
		if tool.id == current.tool then
			return tool
		end
	end
	return nil
end

local function useTool(tool: Types.Tool, target: string)
	send("PerformAction", { type = tool.action, tool = tool.id, technique = tool.technique, target = target })
end

local function focusCamera(current: Hud.View)
	local name = if current.closeUp then "CameraTorso" else "CameraWhole"
	CameraController.focus(TargetController.getCamera(current.start.station, name))
end

-- The first press asks for confirmation; a second press within a few seconds acts.
local function confirmThen(current: Hud.View, key: string, act: () -> ())
	if current.confirming == key then
		current.confirming = nil
		act()
		return
	end
	current.confirming = key
	render()
	task.delay(CONFIRM_SECONDS, function()
		if view == current and current.confirming == key then
			current.confirming = nil
			render()
		end
	end)
end

local function hudActions(current: Hud.View): Hud.Actions
	return {
		setTab = function(tab)
			current.tab = tab
			render()
		end,
		pickTool = function(tool)
			if tool.instant then
				useTool(tool, tool.targets[1])
				return
			end
			current.tool = tool.id
			current.toast = {
				tone = "info",
				text = function()
					return Locale.get("pickTarget", Locale.pick(tool.name))
				end,
			}
			TargetController.show(tool.targets)
			render()
		end,
		setCloseUp = function(closeUp)
			current.closeUp = closeUp
			focusCamera(current)
			render()
		end,
		say = function(choice)
			current.spoken[choice] = true
			send("PerformAction", { type = "Say", choice = choice })
		end,
		draft = function(field, text)
			current.drafts[field] = text
		end,
		answer = function(field, value)
			if value == "" then
				current.answerStatus[field] = "notNumber"
				render()
				return
			end
			send("PerformAction", { type = "Answer", field = field, value = value })
		end,
		finish = function()
			confirmThen(current, "finish", function()
				send("FinishStation")
			end)
		end,
		leave = function()
			confirmThen(current, "leave", function()
				send("LeaveSession")
			end)
		end,
		toggleLanguage = toggleLanguage,
	}
end

local function leaveSession()
	send("LeaveSession")
end

function render()
	for _, child in root:GetChildren() do
		if child ~= uiScale then
			child:Destroy()
		end
	end
	timerLabel = nil

	if screen == "station" and view then
		timerLabel = Hud.render(root, view, hudActions(view))
	elseif screen == "card" and card then
		local shown = card
		local buttons: { Results.Button } =
			{ { text = Locale.get("backToLobby"), name = "Lobby", onActivated = leaveSession } }
		if shown.mode == "Practice" then
			table.insert(buttons, {
				text = Locale.get("tryAgain"),
				style = "primary",
				name = "Again",
				onActivated = function()
					send("StartSession", "Practice", shown.station)
				end,
			})
		else
			table.insert(buttons, {
				text = Locale.get(if cardHasNext then "nextStation" else "seeReport"),
				style = "primary",
				name = "Next",
				onActivated = function()
					send("NextStation")
				end,
			})
		end
		Results.renderCard(root, shown, buttons)
	elseif screen == "report" and report then
		Results.renderReport(root, report, {
			{
				text = Locale.get("backToLobby"),
				style = "primary",
				name = "Lobby",
				onActivated = leaveSession,
			},
		})
	else
		Lobby.render(root, lobbyState, {
			practice = function(station)
				send("StartSession", "Practice", station)
			end,
			exam = function()
				send("StartSession", "Exam")
			end,
			toggleLanguage = toggleLanguage,
		})
	end
end

local function closeStation()
	TargetController.detach()
	view = nil
end

local function shuffled<T>(list: { T }): { T }
	local copy = table.clone(list)
	local generator = Random.new()
	for index = #copy, 2, -1 do
		local other = generator:NextInteger(1, index)
		copy[index], copy[other] = copy[other], copy[index]
	end
	return copy
end

local function onStationStarted(start: Types.StationStart)
	-- The order in the content file would give the right sequence away.
	start.dialogue = shuffled(start.dialogue)
	local current: Hud.View = {
		start = start,
		tab = "talk",
		tool = nil,
		closeUp = false,
		ticks = 0,
		progress = {},
		display = start.display,
		readings = {},
		spoken = {},
		drafts = {},
		answerStatus = {},
		toast = nil,
		confirming = nil,
		scroll = {},
	}
	view = current
	screen = "station"
	TargetController.attach(start.station, function(target)
		local tool = selectedTool(current)
		if tool then
			useTool(tool, target)
		end
	end)
	focusCamera(current)
	setRobloxPanels(false)
	render()
end

local TOAST_TONES = { correct = "good", outOfOrder = "warn", wrong = "bad" }
local STATUS_KEYS = {
	correct = "statusCorrect",
	outOfOrder = "statusOutOfOrder",
	["repeat"] = "statusRepeat",
	wrong = "statusWrong",
	noted = "statusNoted",
}

local function onActionResult(result: Types.ActionResult)
	local current = view
	if not current or result.status == "rejected" then
		return
	end
	current.ticks = result.ticks
	current.display = result.display
	current.progress = result.progress or current.progress
	local action = result.action
	if action and action.type == "Answer" and action.field then
		current.answerStatus[action.field] = result.status
	end
	local reading = result.reading
	if reading then
		table.insert(current.readings, 1, { reading = reading, status = result.status })
		current.readings[MAX_READINGS + 1] = nil
	end

	local isTalk = action ~= nil and action.type == "Say"
	current.toast = {
		tone = TOAST_TONES[result.status] or "info",
		text = function()
			local parts = {}
			if isTalk and result.message then
				table.insert(parts, `{current.start.patient.name}: "{Locale.pick(result.message)}"`)
			elseif result.message then
				table.insert(parts, Locale.pick(result.message))
			end
			if reading then
				table.insert(
					parts,
					`{Locale.pick(reading.label)}: {Locale.number(reading.value, 1)} {reading.unit}`
				)
			end
			-- "Noted" adds nothing when there is already something to read.
			if result.status ~= "noted" or #parts == 0 then
				table.insert(parts, 1, Locale.get(STATUS_KEYS[result.status]))
			end
			return table.concat(parts, "\n")
		end,
	}
	render()
end

Remotes.get("LobbyState").OnClientEvent:Connect(function(state)
	lobbyState = state
	if screen == "lobby" then
		render()
	end
end)
Remotes.get("StationStarted").OnClientEvent:Connect(onStationStarted)
Remotes.get("ActionResult").OnClientEvent:Connect(onActionResult)
Remotes.get("StationEnded").OnClientEvent:Connect(function(newCard, hasNext)
	closeStation()
	card, cardHasNext = newCard, hasNext
	screen = "card"
	render()
end)
Remotes.get("ExamReport").OnClientEvent:Connect(function(newReport)
	report = newReport
	screen = "report"
	render()
end)
Remotes.get("SessionEnded").OnClientEvent:Connect(function()
	closeStation()
	CameraController.release()
	setRobloxPanels(true)
	screen = "lobby"
	render()
end)

render()
send("ClientReady")

while true do
	local current = view
	local endsAt = if current then current.start.endsAt else nil
	if timerLabel and endsAt then
		local left = endsAt - Workspace:GetServerTimeNow()
		timerLabel.Text = Make.clock(left)
		timerLabel.TextColor3 = if left <= LOW_TIME then Theme.bad else Theme.ink
	end
	task.wait(0.2)
end
