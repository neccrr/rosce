--!strict
-- Decides what is on screen, and connects the room, the interface and the server.
-- Roblox's own character, camera, touch controls, chat and player list stay as they are.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = script.Parent

local AudioController = require(Client.Controllers.AudioController)
local GraphicsController = require(Client.Controllers.GraphicsController)
local Hud = require(Client.UI.Hud)
local Lobby = require(Client.UI.Lobby)
local Locale = require(Client.Controllers.Locale)
local Make = require(Client.UI.Make)
local PanelController = require(Client.Controllers.PanelController)
local PatientController = require(Client.Controllers.PatientController)
local Places = require(Shared.Content.Places) :: any
local Remotes = require(Shared.Remotes)
local Results = require(Client.UI.Results)
local RoomController = require(Client.Controllers.RoomController)
local SelfController = require(Client.Controllers.SelfController)
local ShiftController = require(Client.Controllers.ShiftController)
local Theme = require(Client.UI.UITheme)
local Types = require(Shared.Types)
local WayfinderController = require(Client.Controllers.WayfinderController)
local WorldLifeController = require(Client.Controllers.WorldLifeController)

local CONFIRM_SECONDS = 3
local LOW_TIME = 60
local MAX_NOTES = 80

-- "walk" is free walking, with or without a room to go to. During a clinic shift the
-- ShiftController draws everything and this file draws nothing.
type Screen = "menu" | "walk" | "shift" | "station" | "card" | "report"
type Destination = { mode: Types.Mode, station: string, position: number, total: number }

local screen: Screen = "menu"
local lobbyState: Types.LobbyState? = nil
local menuChoice: Lobby.Choice = { page = "shift", shift = "Morning" }
local destination: Destination? = nil
local view: Hud.View? = nil
local card: Types.ScoreCard? = nil
local cardHasNext = false
local report: Types.ExamReport? = nil
local timerLabel: any = nil
local drawn: Screen? = nil -- so that only a new window slides in

local root = Make.layer("OsceGui", {
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
})

local render: () -> ()

local function send(name: string, ...: any)
	Remotes.get(name):FireServer(...)
end

local function perform(action: any)
	send("PerformAction", action)
end

local function stationList(): { { id: string, title: Types.Text, available: boolean } }
	return if lobbyState then lobbyState.stations else {}
end

local function titleOf(station: string): string
	for _, entry in stationList() do
		if entry.id == station then
			return Locale.pick(entry.title)
		end
	end
	return station
end

-- Offers only the prompts that do something now.
local function updatePrompts()
	local prompt = RoomController.setPrompt
	local free = screen == "walk" or screen == "menu"
	local playing = if view then view.start.station else nil
	prompt(
		"Hall:Reception",
		if free and not destination
			then { action = Locale.get("promptReception"), object = Locale.get("receptionist") }
			else nil
	)
	prompt(
		"Hall:Shop",
		if free and not destination
			then { action = Locale.get("promptShop"), object = Locale.get("roomShop") }
			else nil
	)
	for _, entry in stationList() do
		local id = entry.id
		local running = playing == id
		local examiner: RoomController.Prompt? = nil
		if running then
			examiner = { action = Locale.get("promptAnswers"), object = Locale.get("examiner") }
		elseif free and destination and destination.station == id then
			examiner = { action = Locale.get("promptBegin"), object = Locale.get("examiner") }
		elseif free and not destination and entry.available then
			examiner = { action = Locale.get("promptPractice"), object = Locale.get("examiner") }
		end
		prompt(`{id}:Examiner`, examiner)
		local wash = Locale.get("promptWash")
		prompt(`{id}:Sink`, if running then { action = wash, object = Locale.get("sink") } else nil)
		prompt(`{id}:HandRub`, if running then { action = wash, object = Locale.get("handRub") } else nil)
	end
	prompt(
		"Patient",
		if playing then { action = Locale.get("promptTalk"), object = Locale.get("patient") } else nil
	)
end

local function toolById(current: Hud.View, id: string?): Types.Tool?
	for _, tool in current.start.tools do
		if tool.id == id then
			return tool
		end
	end
	return nil
end

local function includes(value: any, id: string): boolean
	return value == id or (type(value) == "table" and table.find(value, id) ~= nil)
end

-- Draws the points for the chosen tool.
local function showPoints(current: Hud.View)
	local tool = toolById(current, current.tool)
	if not tool then
		PatientController.hidePoints()
		return
	end
	local nextStep = Hud.nextStep(current)
	local isNext = if nextStep
		then function(id: string): boolean
			local action = nextStep.action
			if tool.moves then
				return action.type == "MoveJoint" and action.joint == id and action.style == tool.id
			end
			return action.type == "UseTool" and action.tool == tool.id and includes(action.target, id)
		end
		else nil
	PatientController.showPoints(tool.moves, isNext, function(id)
		if tool.moves then
			current.joint = id
			current.panel = "joint"
			render()
		else
			perform({ type = "UseTool", tool = tool.id, target = id })
		end
	end)
end

local function pickTool(current: Hud.View, tool: Types.Tool, messageKey: string?)
	if tool.instant then
		perform({ type = "UseTool", tool = tool.id, target = tool.instant })
		return
	end
	current.tool = tool.id
	SelfController.hold(tool.id)
	local key = messageKey or (if tool.moves then "pickJoint" else "pickTarget")
	current.toast = {
		tone = "info",
		text = function()
			return Locale.get(key, Locale.pick(tool.name))
		end,
	}
	showPoints(current)
	render()
end

local function toggleLanguage()
	PanelController.choose("language", if Locale.language() == "ID" then 1 else 0)
end

local function onLanguage()
	if view then
		showPoints(view)
	end
	render()
	PanelController.refresh()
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
		openPanel = function(panel)
			current.panel = panel
			render()
		end,
		setTopic = function(topic)
			current.topic = topic
			render()
		end,
		toggleChecklist = function()
			current.checklistOpen = not current.checklistOpen
			render()
		end,
		pickTool = function(tool)
			pickTool(current, tool)
		end,
		takeOff = function(item)
			perform({ type = "Remove", item = item })
		end,
		moveJoint = function(movement)
			perform({
				type = "MoveJoint",
				joint = current.joint,
				movement = movement,
				style = current.tool,
			})
		end,
		say = function(choice)
			current.spoken[choice] = true
			perform({ type = "Say", choice = choice })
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
			perform({ type = "Answer", field = field, value = value })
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

local function renderWalking()
	local goal = destination
	if goal then
		local text = Locale.get("goToRoom", RoomController.number(goal.station), titleOf(goal.station))
		if goal.total > 1 then
			text = `{Locale.get("stationCount", goal.position, goal.total)}\n{text}`
		end
		Hud.toast(root, text, "info", 60)
	else
		Hud.toast(root, Locale.get("welcome"), "info", 60)
	end
	Make.button(Locale.get(if goal then "leave" else "menu"), if goal then nil else "primary", function()
		if goal then
			leaveSession()
		else
			screen = "menu"
			render()
		end
	end, {
		Name = if goal then "Leave" else "OpenMenu",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromOffset(160, Theme.touch),
		Parent = root,
	})
end

function render()
	local isWindow = screen == "menu" or screen == "card" or screen == "report"
	local animate = screen ~= drawn
	drawn = screen
	Make.clear(root, not isWindow)
	GraphicsController.focus("main", isWindow)
	-- Windows stay clear of Roblox's own buttons and of the notch. The two free screens
	-- only have things in the middle at the top, so they use the whole height.
	root.Parent.ScreenInsets = if isWindow
		then Enum.ScreenInsets.CoreUISafeInsets
		else Enum.ScreenInsets.DeviceSafeInsets
	timerLabel = nil

	if screen == "station" and view then
		timerLabel = Hud.render(root, view, hudActions(view))
	elseif screen == "walk" then
		renderWalking()
	elseif screen == "shift" then
		ShiftController.refresh()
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
		Results.renderCard(root, shown, buttons, animate)
	elseif screen == "report" and report then
		Results.renderReport(root, report, {
			{
				text = Locale.get("backToLobby"),
				style = "primary",
				name = "Lobby",
				onActivated = leaveSession,
			},
		}, animate)
	else
		Lobby.render(
			root,
			lobbyState,
			ShiftController.profile(),
			ShiftController.departments(),
			menuChoice,
			PanelController.teamCount(),
			{
				practice = function(station)
					send("StartSession", "Practice", station)
				end,
				exam = function()
					send("StartSession", "Exam")
				end,
				choose = function(key, value)
					(menuChoice :: any)[key] = value
					render()
				end,
				startShift = function()
					send("ClinicStart", menuChoice.shift, menuChoice.department)
				end,
				toggleLanguage = toggleLanguage,
				open = PanelController.open,
				close = function()
					screen = "walk"
					render()
				end,
			},
			animate
		)
	end
	updatePrompts()
end

local function closeStation()
	local current = view
	if current then
		for tool in current.held do
			RoomController.setVisible(current.start.station, tool, true)
		end
	end
	RoomController.forgetPrompt("Patient")
	PatientController.clear()
	SelfController.clear()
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
		panel = nil,
		topic = "opening",
		joint = nil,
		checklistOpen = true,
		tool = nil,
		held = {},
		worn = {},
		ticks = 0,
		progress = {},
		display = start.display,
		notes = {},
		spoken = {},
		drafts = {},
		answerStatus = {},
		toast = {
			tone = "info",
			text = function()
				return Locale.pick(start.intro)
			end,
		},
		confirming = nil,
		scroll = {},
	}
	view = current
	destination = nil
	screen = "station"
	RoomController.guideTo(nil, "")
	local spot = PatientController.show(start, RoomController.room(start.station))
	if spot then
		RoomController.addPrompt(spot, "Patient", function()
			current.panel = "talk"
			render()
		end)
	end
	render()
end

local TOAST_TONES = { correct = "good", outOfOrder = "warn", wrong = "bad", blocked = "warn" }
local STATUS_KEYS = {
	correct = "statusCorrect",
	outOfOrder = "statusOutOfOrder",
	["repeat"] = "statusRepeat",
	wrong = "statusWrong",
	noted = "statusNoted",
}

-- What a note in the notebook is about.
local function labelFor(current: Hud.View, action: Types.Action): Types.Text
	local tool = toolById(current, action.tool or action.style)
	local place = if action.type == "MoveJoint"
		then Places[action.joint .. "Joint"]
		else Places[action.target]
	if tool and place then
		return { ID = `{tool.name.ID}: {place.ID}`, EN = `{tool.name.EN}: {place.EN}` }
	end
	return place or { ID = "", EN = "" }
end

local function onActionResult(result: Types.ActionResult)
	local current = view
	if not current or result.status == "rejected" then
		return
	end
	current.ticks = result.ticks
	current.display = result.display
	current.progress = result.progress or current.progress
	local action = result.action
	local room = result.room
	if room then
		if #room.worn ~= #current.worn then
			AudioController.play("gear")
		end
		current.worn = room.worn
		if action and action.type == "Say" then
			PatientController.apply(room)
		end
	end
	if action and action.target == "OwnHands" and result.status ~= "blocked" then
		AudioController.play("wash")
	elseif result.status == "wrong" then
		AudioController.play("bad")
	end
	local reading, message = result.reading, result.message
	if action and action.type == "Answer" then
		current.answerStatus[action.field] = result.status
	elseif
		action
		and (action.type == "UseTool" or action.type == "MoveJoint")
		and result.status ~= "blocked"
		and (reading or message)
	then
		table.insert(current.notes, 1, {
			label = if reading then reading.label else labelFor(current, action),
			text = message,
			reading = reading,
			status = result.status,
		})
		current.notes[MAX_NOTES + 1] = nil
	end
	if action and action.type == "MoveJoint" then
		PatientController.move(`{action.joint}:{action.movement}`, result.limited == true)
	end

	local isTalk = action ~= nil and action.type == "Say"
	current.toast = {
		tone = TOAST_TONES[result.status] or "info",
		text = function()
			local parts = {}
			if message then
				table.insert(parts, if isTalk then `“{Locale.pick(message)}”` else Locale.pick(message))
			end
			if reading then
				table.insert(
					parts,
					`{Locale.pick(reading.label)}: {Locale.number(reading.value, 1)} {reading.unit}`
				)
			end
			-- "Noted" adds nothing when there is already something to read.
			local key = STATUS_KEYS[result.status]
			if key and (result.status ~= "noted" or #parts == 0) then
				table.insert(parts, 1, Locale.get(key))
			end
			return table.concat(parts, "\n")
		end,
	}
	showPoints(current)
	render()
end

-- Clicks on equipment in a room.
local function onUse(station: string, kind: string, name: string)
	local current = view
	if not current or current.start.station ~= station then
		return
	end
	if kind == "Tool" then
		local tool = toolById(current, name)
		if tool and not current.held[name] then
			current.held[name] = true
			AudioController.play("gear")
			RoomController.setVisible(station, name, false)
			pickTool(current, tool, "pickedUp")
		end
	elseif kind == "Item" then
		perform({ type = "Equip", item = name })
	elseif kind == "Wash" then
		perform({ type = "UseTool", tool = name, target = "OwnHands" })
	else
		perform({ type = "UseTool", tool = "Hand", target = name })
	end
end

local function onPlace(station: string?, place: string)
	if place == "Reception" then
		screen = "menu"
		render()
	elseif place == "Shop" then
		PanelController.open("room")
	elseif not station then
		return
	elseif place == "Examiner" then
		if view then
			view.panel = "answers"
			render()
		else
			if not destination then
				send("StartSession", "Practice", station)
			end
			send("BeginStation")
		end
	else
		onUse(station, "Wash", place)
	end
end

-- Number keys pick tools.
UserInputService.InputBegan:Connect(function(input, handled)
	local current = view
	if handled or not current or screen ~= "station" then
		return
	end
	local number = input.KeyCode.Value - Enum.KeyCode.One.Value + 1
	local tool = if number >= 1 and number <= 9 then Hud.tools(current)[number] else nil
	if tool then
		pickTool(current, tool)
	end
end)

Remotes.get("LobbyState").OnClientEvent:Connect(function(state)
	lobbyState = state
	if screen == "menu" or screen == "walk" then
		render()
	end
end)
Remotes.get("GoToRoom").OnClientEvent:Connect(function(mode, station, position, total)
	destination = { mode = mode, station = station, position = position, total = total }
	RoomController.guideTo(
		station,
		`{Locale.get("roomLabel", RoomController.number(station))}: {titleOf(station)}`
	)
	screen = "walk"
	render()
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
	destination = nil
	RoomController.guideTo(nil, "")
	screen = "walk"
	render()
end)
Players.LocalPlayer.CharacterAdded:Connect(SelfController.clear)
Make.whenResized(function()
	render()
	PanelController.refresh()
end)

RoomController.connect(onUse, onPlace)
AudioController.start()
WayfinderController.start()
WorldLifeController.start()
GraphicsController.start()
PanelController.start(onLanguage, function()
	if screen == "menu" then
		render()
	end
end)
ShiftController.start(function(active)
	screen = if active then "shift" else "menu"
	render()
end, function()
	if screen == "menu" then
		render()
	end
end)
render()
send("ClientReady")

while true do
	local current = view
	local endsAt = if current then current.start.endsAt else nil
	if timerLabel and endsAt then
		local left = endsAt - Workspace:GetServerTimeNow()
		timerLabel.Text = Make.clock(left)
		timerLabel.TextColor3 = if left <= LOW_TIME then Theme.badText else Theme.ink
	end
	task.wait(0.2)
end
