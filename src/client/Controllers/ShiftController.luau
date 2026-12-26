--!strict
-- A clinic shift on this player's side. The server's snapshot decides what is shown;
-- this file keeps only what is open, and turns prompts, clicks and buttons into requests.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local AudioController = require(script.Parent.AudioController)
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local ClinicPatient = require(script.Parent.ClinicPatient)
local GraphicsController = require(script.Parent.GraphicsController)
local HUDController = require(script.Parent.HUDController)
local Locale = require(script.Parent.Locale)
local Make = require(Client.UI.Make)
local TabletUI = require(Client.UI.TabletUI)
local PanelController = require(script.Parent.PanelController)
local PatientActors = require(script.Parent.PatientActors)
local Progress = require(Shared.Clinic.Progress)
local Remotes = require(Shared.Remotes)
local RoomController = require(script.Parent.RoomController)
local Codex = require(Shared.Clinic.Codex)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local ShiftResults = require(Client.UI.ShiftResults)

local CONFIRM_SECONDS = 3
local TEST_SECONDS = 1.2 -- how long E is held to do a test
local TEST_SOUNDS: { [string]: string } = { Xray = "xray", Ecg = "ecg" }

local ShiftController = {}

local snapshot: ShiftMachine.Snapshot? = nil
local profile: PanelController.Profile? = nil
local hasLoaded = false -- the saved progress has arrived
local departments: { string } = {} -- the open ones
local hud: HUDController.HUD? = nil
local windows: any = nil -- the layer that the windows are drawn on
local hudLayer: any = nil
local open: string? = nil -- "tablet" | "gear"
local drawn: string? = nil -- the window drawn last, so that only a new one slides in
local draft: TabletUI.Draft = TabletUI.newDraft()
local scrolls: { [string]: Vector2 } = {}
local unread = false -- a result that has not been read
local unreadPages = false -- a new page in the case book
local confirming = false

local render: () -> ()

local function send(name: string, ...: any)
	Remotes.get(name):FireServer(...)
end

local function perform(action: any)
	send("ClinicAction", action)
end

local function roomOf(id: string): Instance
	for index, room in Choices.rooms do
		if room.id == id then
			return RoomController.building():WaitForChild(`Clinic{index}`)
		end
	end
	error(`There is no clinic room "{id}"`)
end

local function placeName(id: string): string
	for _, room in Choices.rooms do
		if room.id == id then
			return Locale.pick(room.name)
		end
	end
	return Locale.get("receptionist")
end

local function setOpen(window: string?)
	open = window
	AudioController.play(if window then "open" else "close")
	if window == "tablet" then
		unread = false
	end
	render()
end

local tabletActions: TabletUI.Actions = {
	close = function()
		setOpen(nil)
	end,
	change = function(key, value)
		if key == "tab" and draft.tab ~= value then
			AudioController.play("tab")
		end
		(draft :: any)[key] = value
		render()
	end,
	remember = function(key, value)
		(draft :: any)[key] = value
	end,
	ask = function(question)
		perform({ type = "Ask", question = question })
	end,
	order = function(order)
		perform({ type = "Order", order = order })
	end,
	treat = function()
		perform({
			type = "Treat",
			diagnosis = draft.diagnosis,
			therapy = draft.therapy,
			formula = draft.formula,
			tablets = draft.tablets,
			dose = draft.dose,
			steps = draft.steps,
		})
	end,
	wash = function()
		perform({ type = "Wash" })
	end,
	equip = function(item)
		perform({ type = "Equip", item = item })
	end,
	remove = function(item)
		perform({ type = "Remove", item = item })
	end,
}

local function isSeeing(current: ShiftMachine.Snapshot): boolean
	local stage = current.stage
	return stage == "Anamnesis" or stage == "Workup" or stage == "Treatment"
end

local function isGearing(current: ShiftMachine.Snapshot): boolean
	return current.stage == "Protection" or current.stage == "Decontamination"
end

-- Offers only the prompts that do something now.
local function updatePrompts()
	local current = snapshot
	local function offer(key: string, action: string, object: string, wanted: boolean)
		RoomController.setPrompt(
			`Clinic:{key}`,
			if wanted then { action = Locale.get(action), object = object } else nil
		)
	end
	offer(
		"Reception",
		"promptCall",
		Locale.get("patient"),
		current ~= nil and current.stage == "Registration"
	)
	for _, room in Choices.rooms do
		if string.find(room.id, "Consult") then
			local wanted = current ~= nil and current.room == room.id and isSeeing(current)
			offer(`{room.id}:Consult`, "promptChart", Locale.get("patient"), wanted)
			-- Between shifts a free room can be claimed, and one's own decorated.
			local owner = roomOf(room.id):GetAttribute("Owner")
			local isOwn = owner == Players.LocalPlayer.UserId
			offer(
				`{room.id}:Claim`,
				if isOwn then "promptDecorate" else "promptClaim",
				Locale.pick(room.name),
				isOwn or (current == nil and owner == nil)
			)
		end
	end
	offer("Decon:Decon", "promptGear", placeName("Decon"), current ~= nil and isGearing(current))
	for _, order in Choices.orders do
		local state = if current then current.orders[order.id] else nil
		-- An examination can be in more than one room.
		for _, room in Choices.rooms do
			offer(
				`{room.id}:{order.id}`,
				"promptTest",
				Locale.pick(order.name),
				state ~= nil and state.status == "ordered" and state.room == room.id
			)
		end
	end
end

local function goalText(current: ShiftMachine.Snapshot): string
	local goal = current.goal
	return if goal then Locale.get(goal.key, placeName(goal.place)) else ""
end

local function updateGuide()
	local goal = if snapshot then snapshot.goal else nil
	if not goal or open then
		RoomController.guideAt(nil, "")
	elseif goal.place == "Reception" then
		local spot = RoomController.building():WaitForChild("ClinicReceptionSpot") :: BasePart
		local place = spot.CFrame.Position
		RoomController.guideAt(CFrame.new(place.X, 0, place.Z + 3), Locale.get("receptionist"))
	else
		local name = goal.order or (if goal.place == "Decon" then "Decon" else "Consult")
		RoomController.guideAt(RoomController.spot(roomOf(goal.place), name), placeName(goal.place))
	end
end

-- Keeps each list where it was when the window is drawn again.
local function rememberScrolls(window: string)
	for _, item in windows:GetDescendants() do
		if item:IsA("ScrollingFrame") then
			local key = `{window}:{draft.tab}:{item.Name}`
			item:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				scrolls[key] = item.CanvasPosition
			end)
			local before = scrolls[key]
			if before then
				-- The content has no height until the next frame.
				task.defer(function()
					item.CanvasPosition = before
				end)
			end
		end
	end
end

function render()
	local current, bars = snapshot, hud
	hudLayer.Parent.Enabled = current ~= nil
	updatePrompts()
	if not current or not bars then
		Make.clear(windows, drawn ~= nil)
		GraphicsController.focus("shift", false)
		drawn = nil
		ClinicPatient.clear()
		RoomController.guideAt(nil, "")
		return
	end
	bars:setUnread("Chart", unread)
	bars:setUnread("Codex", unreadPages)
	bars:setConfirming(confirming)

	-- Windows that no longer fit the stage close by themselves.
	if (open == "gear" and not isGearing(current)) or current.phase ~= "patient" then
		open = nil
	elseif open == "tablet" and not (current.patient and isSeeing(current)) then
		open = nil
	end
	local window: string? = if current.phase == "patient" then open else current.phase
	bars:setCovered(current.phase == "patient" and open ~= nil)
	bars:setSnapshot(current, goalText(current))
	local animate = window ~= drawn
	drawn = window
	Make.clear(windows, window == nil)
	GraphicsController.focus("shift", window ~= nil)
	if current.card then
		ShiftResults.renderCard(windows, current.card, function()
			send("ClinicNext")
		end, current.waiting, animate)
	elseif current.report then
		ShiftResults.renderReport(windows, current.report, function()
			send("ClinicLeave")
		end, animate)
	elseif window == "tablet" then
		TabletUI.render(windows, current, draft, tabletActions, animate)
	elseif window == "gear" then
		TabletUI.renderGear(windows, current, tabletActions, animate)
	end
	if window then
		rememberScrolls(window)
	end
	ClinicPatient.show(current, roomOf)
	updateGuide()
end

local function countResults(from: ShiftMachine.Snapshot?): number
	local count = 0
	for _, order in if from then from.orders else {} do
		if order.status == "done" then
			count += 1
		end
	end
	return count
end

local function openChart()
	local current = snapshot
	if not current or not hud then
		return
	elseif isSeeing(current) then
		setOpen(if open == "tablet" then nil else "tablet")
	else
		hud:notify(goalText(current))
	end
end

local function leave()
	if confirming then
		confirming = false
		send("ClinicLeave")
		return
	end
	confirming = true
	if hud then
		hud:notify(Locale.get("confirmLeaveShift"))
	end
	render()
	task.delay(CONFIRM_SECONDS, function()
		if confirming then
			confirming = false
			render()
		end
	end)
end

local function connectRooms()
	local building = RoomController.building()
	RoomController.addPrompt(building:WaitForChild("ClinicReceptionSpot"), "Clinic:Reception", function()
		perform({ type = "Call" })
	end)
	for _, room in Choices.rooms do
		for _, part in roomOf(room.id):GetDescendants() do
			local place = part:GetAttribute("Place")
			if place == "Claim" then
				RoomController.addPrompt(part, `Clinic:{room.id}:Claim`, function()
					if roomOf(room.id):GetAttribute("Owner") then
						PanelController.open("room")
					else
						send("RoomClaim", room.id)
					end
				end)
				roomOf(room.id):GetAttributeChangedSignal("Owner"):Connect(updatePrompts)
			elseif type(place) == "string" and place ~= "Sink" and place ~= "HandRub" then
				local prompt = RoomController.addPrompt(part, `Clinic:{room.id}:{place}`, function()
					if place == "Consult" then
						setOpen("tablet")
					elseif place == "Decon" then
						setOpen("gear")
					else
						perform({ type = "Examine", order = place })
					end
				end)
				if place ~= "Consult" and place ~= "Decon" then
					prompt.HoldDuration = TEST_SECONDS
				end
			end
			-- The equipment on the table works too.
			local detector = part:FindFirstChildOfClass("ClickDetector")
			local item = part:GetAttribute("Item")
			if detector and (type(item) == "string" or part:GetAttribute("Wash")) then
				detector.MouseClick:Connect(function()
					local current = snapshot
					if not current or not isGearing(current) then
						return
					elseif type(item) ~= "string" then
						perform({ type = "Wash" })
					elseif current.stage == "Decontamination" then
						perform({ type = "Remove", item = item })
					else
						perform({ type = "Equip", item = item })
					end
				end)
			end
		end
	end
end

-- The sounds of what changed between two snapshots of the same patient.
local function playChanges(before: ShiftMachine.Snapshot, new: ShiftMachine.Snapshot)
	if #new.worn ~= #before.worn then
		AudioController.play("gear")
	elseif new.washed and not before.washed then
		AudioController.play("wash")
	end
	for id, order in new.orders do
		local old = before.orders[id]
		if not old then
			AudioController.play("paper")
		elseif order.status == "processing" and old.status ~= "processing" and TEST_SOUNDS[id] then
			AudioController.play(TEST_SOUNDS[id])
		end
	end
	local card = new.card
	if card and not before.card then
		if card.cured then
			AudioController.streak(card.streak)
		else
			AudioController.play("bad")
		end
	end
end

local function onState(new: ShiftMachine.Snapshot?, outcome: ShiftMachine.Outcome?)
	local before = snapshot
	snapshot = new
	if new and (not before or before.number ~= new.number) then
		open = nil
		draft = TabletUI.newDraft()
		scrolls = {}
		unread = false
	end
	if new and before and new.report and not before.report then
		AudioController.play(if new.report.grade == "S" then "fanfare" else "good")
	end
	if new and before and before.number == new.number then
		playChanges(before, new)
		if countResults(new) > countResults(before) then
			unread = open ~= "tablet"
			draft.tab = "orders"
			local film = new.orders.Xray
			local old = before.orders.Xray
			if film and film.status == "done" and old and old.status ~= "done" then
				ClinicPatient.flash(roomOf("Radiology"))
				AudioController.play("flash")
			end
			AudioController.play("good")
			if hud then
				hud:notify(Locale.get("resultReady"))
			end
		end
	end
	if outcome and not outcome.ok and outcome.message and hud then
		AudioController.play("bad")
		hud:notify(Locale.pick(outcome.message))
	end
end

-- The names of the departments in `after` that were closed before.
local function newDepartments(before: { string }, after: { string }): { string }
	local names = {}
	for _, department in Choices.departments do
		if table.find(after, department.id) and not table.find(before, department.id) then
			table.insert(names, Locale.pick(department.short))
		end
	end
	return names
end

function ShiftController.profile(): PanelController.Profile?
	return profile
end

function ShiftController.departments(): { string }
	return departments
end

-- Draws again, for example in the other language.
function ShiftController.refresh()
	if hud and profile then
		hud:setProfile(profile)
	end
	render()
end

-- `onActive` hears when a shift starts and ends, and `onProfile` when progress changes.
function ShiftController.start(onActive: (boolean) -> (), onProfile: () -> ())
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	-- Both stay clear of Roblox's own buttons and of the notch on phones.
	hudLayer = Make.layer("ShiftHud", {
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 2, -- the message line shows over an open window
		Parent = playerGui,
	})
	windows = Make.layer("ShiftWindows", {
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		DisplayOrder = 1,
		Parent = playerGui,
	})
	hud = HUDController.new(hudLayer, {
		chart = openChart,
		codex = function()
			unreadPages = false
			render()
			PanelController.open("codex")
		end,
		settings = function()
			PanelController.open("settings")
		end,
		leave = leave,
	})
	connectRooms()
	PatientActors.start()

	Remotes.get("ClinicProfile").OnClientEvent:Connect(function(new, open, isLoaded)
		-- The first saved progress is not a reward.
		if profile and hasLoaded and new.xp > profile.xp then
			local rank = Progress.rank(new.xp)
			local isPromoted = rank > Progress.rank(profile.xp)
			AudioController.play(if isPromoted then "fanfare" else "coins")
			if isPromoted then
				PanelController.promote(
					Locale.pick(ClinicConfig.ranks[rank].title),
					newDepartments(departments, open)
				)
			end
			if snapshot and Codex.count(new.codex) > Codex.count(profile.codex) then
				unreadPages = true
				if hud then
					hud:setUnread("Codex", true)
				end
			end
		end
		profile = new
		departments = open
		PanelController.setProfile(new, isLoaded and not hasLoaded)
		hasLoaded = isLoaded
		if hud then
			hud:setProfile(new)
		end
		onProfile()
	end)
	Remotes.get("ClinicState").OnClientEvent:Connect(function(new, outcome)
		local wasActive = snapshot ~= nil
		onState(new, outcome)
		if wasActive ~= (new ~= nil) then
			onActive(new ~= nil)
		end
		render()
	end)
	task.spawn(function()
		while true do
			local current, bars = snapshot, hud
			local endsAt = if current then current.endsAt else nil
			if bars then
				bars:setClock(if endsAt then endsAt - Workspace:GetServerTimeNow() else nil)
			end
			task.wait(0.25)
		end
	end)
	render()
end

return ShiftController
