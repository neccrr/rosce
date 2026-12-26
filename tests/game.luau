-- Plays the real server and client scripts against each other, through the same
-- clicks, prompts and buttons that a player uses.

local task = require("@lune/task")

local harness = require("./harness")
local play = require("./play")

local WAIT = 0.004

return function(test, equal)
	local received = harness.received
	local USER = 42

	harness.stored[`player_{USER}`] =
		{ version = 1, best = { Anthropometry = { percent = 10, timeUsed = 400, savedAt = 1 } } }

	local server = harness.context()
	local Config = server.require(harness.Shared.Config)
	Config.limits.actionsPerSecond = 1e6
	Config.limits.actionBurst = 1e6
	Config.dataStore.firstRetryDelay = 0.01
	local ContentIndex = server.require(harness.Shared.Logic.ContentIndex)
	local Maths = server.require(harness.Shared.Logic.Anthropometry)
	local Reference = server.require(harness.Shared.Content.Reference.Anthropometry)

	server.run(harness.Server.Main)
	local player = harness.join(USER)
	local client = harness.context()
	local clientThread = task.spawn(function()
		client.run(harness.Client.Main)
	end)
	harness.settle()

	local gui = player.PlayerGui.OsceGui.Root
	local building = harness.Workspace.OsceWorld.Building

	local function room(station)
		return building[`Room{table.find(Config.stationOrder, station)}`]
	end
	local function walkTo(cframe)
		player.Character.HumanoidRootPart.CFrame = cframe
	end
	local function enter(station)
		walkTo(room(station):GetAttribute("Frame"))
	end
	local function press(name, parent)
		local button = (parent or gui):FindFirstChild(name, true)
		assert(button, `no button called "{name}"`)
		harness.signal(button, "Activated"):Fire()
		harness.settle(WAIT)
	end
	local function click(part)
		local detector = part:FindFirstChildOfClass("ClickDetector")
		assert(detector, `{part.Name} cannot be clicked`)
		harness.signal(detector, "MouseClick"):Fire(player)
		harness.settle(WAIT)
	end
	-- Presses E at a spot; the prompt must be offered.
	local function pressE(spot)
		local prompt = spot:FindFirstChildOfClass("ProximityPrompt")
		assert(prompt and prompt.Enabled, `no prompt at {spot.Name}`)
		harness.signal(prompt, "Triggered"):Fire(player)
		harness.settle(WAIT)
	end
	local function shows(text)
		for _, item in gui:GetDescendants() do
			local isText = item:IsA("TextLabel") or item:IsA("TextButton")
			if isText and string.find(item.Text, text, 1, true) then
				return true
			end
		end
		return false
	end
	local function lastResult()
		return received.ActionResult[1]
	end

	local function begin(station)
		enter(station)
		pressE(room(station).Furniture.ExaminerSpot)
		local start = received.StationStarted[1]
		equal(start.station, station)
		return start
	end

	local function caseOf(start)
		for _, case in ContentIndex.cases(start.station) do
			if case.intro.EN == start.intro.EN then
				return case
			end
		end
		error("unknown case")
	end

	-- Does one action the way a player would.
	local function act(start, checklist, action)
		local furniture = room(start.station).Furniture
		if action.type == "Say" then
			if not gui:FindFirstChild("Topics", true) then
				press("talk", gui.Menu)
			end
			for _, line in checklist.dialogue do
				if line.id == action.choice then
					press("topic_" .. line.topic)
				end
			end
			press(action.choice)
		elseif action.type == "UseTool" and action.target == "OwnHands" then
			pressE(furniture[action.tool .. "Spot"])
		elseif action.type == "UseTool" and action.tool == "Hand" then
			click(furniture[action.target])
		elseif action.type == "UseTool" or action.type == "MoveJoint" then
			local id = action.tool or action.style
			if not gui.Hotbar:FindFirstChild(id, true) then
				click(furniture[id])
			end
			press(id, gui.Hotbar)
			local patient = room(start.station).LocalPatient
			if action.type == "MoveJoint" then
				click(patient[`Point_{action.joint}`])
				press(`move_{action.movement}`)
			elseif action.target ~= "Warm" then
				click(patient[`Point_{action.target}`])
			end
		elseif action.type == "Equip" then
			click(furniture[action.item])
		elseif action.type == "Remove" then
			press("Off_" .. action.item)
		elseif action.type == "Answer" then
			if not gui:FindFirstChild(action.field, true) then
				pressE(furniture.ExaminerSpot)
			end
			local group = gui:FindFirstChild(action.field, true)
			assert(group, action.field)
			if type(action.value) == "number" then
				-- Typed with a decimal comma, as in Indonesian.
				local box = group:FindFirstChild("Input", true)
				box.Text = (string.gsub(string.format("%.2f", action.value), "%.", ","))
				harness.signal(box, "Changed:Text"):Fire()
				press("Save", group)
			else
				press(action.value, group)
			end
		end
	end

	-- Plays the running station and returns the score card.
	local function playPerfectly(start)
		local case = caseOf(start)
		local checklist = ContentIndex.resolve(start.station, case)
		local readings = {}
		local keys = {
			ScaleDisplay = "weight",
			BabyScaleDisplay = "weight",
			HeadBar = "height",
			FootBoard = "height",
			WaistMidpoint = "waist",
			HipWidest = "hip",
			ArmMidpoint = "arm",
		}
		for _, step in checklist.steps do
			for _, action in play.actions(step) do
				if action.type == "Answer" then
					action.value = play.solve(action.field, checklist, case, readings, Maths, Reference)
				end
				received.ActionResult = nil
				act(start, checklist, action)
				local result = received.ActionResult and received.ActionResult[1]
				assert(result, `{step.id}: nothing reached the server`)
				local expected = if start.mode == "Exam" then "noted" else "correct"
				equal(result.status, expected, `{start.station}, {step.id}`)
				if result.reading then
					local key = keys[action.target]
					readings[key] = readings[key] or {}
					table.insert(readings[key], result.reading.value)
				end
			end
		end
		press("Finish")
		press("Finish")
		return received.StationEnded[1]
	end

	test("the server starts without warnings", function()
		equal(table.concat(harness.warnings, "\n"), "")
	end)

	test("the menu shows the saved score in Indonesian, then switches to English", function()
		-- Hospital shifts come first; the stations are behind their own tab.
		assert(
			gui:FindFirstChild("StartShift", true) and not gui:FindFirstChild("Thorax", true),
			"first page"
		)
		press("SwitchPage")
		assert(shows("Skor ujian terbaik: 10%"), "saved score")
		press("Language")
		assert(shows("Best exam score: 10%"), "English")
	end)

	test("closing the menu leaves the player free to walk, and the receptionist opens it", function()
		press("Close")
		equal(gui:FindFirstChild("Lobby"), nil)
		assert(gui:FindFirstChild("OpenMenu"), "menu button")
		pressE(building.ReceptionSpot)
		assert(gui:FindFirstChild("Lobby"), "menu")
	end)

	test("the entrance slides open for a player, and the clocks tell the time", function()
		local door = building.EntranceRight
		local closed = door.CFrame.Position.X
		walkTo(harness.roblox.CFrame.new(-32, 3, 13))
		harness.settle(0.5)
		assert(math.abs(door.CFrame.Position.X - closed - 5.4) < 0.01, "slides aside")
		walkTo(harness.roblox.CFrame.new(0, 3, 0))
		harness.settle(0.5)
		equal(door.CFrame.Position.X, closed)
		assert(harness.played.door, "the sound of the door")
		local face = building.WallClock:FindFirstChildWhichIsA("TextLabel", true)
		assert(string.match(face.Text, "^%d%d:%d%d$"), face.Text)
	end)

	test("a new camera replaces the old one, which is let go", function()
		local old = harness.Workspace.CurrentCamera
		local function listeners(camera)
			local count = 0
			for _ in harness.signal(camera, "Changed:ViewportSize").handlers do
				count += 1
			end
			return count
		end
		assert(listeners(old) > 0, "listens")
		local new = harness.roblox.Instance.new("Camera")
		new.ViewportSize = old.ViewportSize
		new.Parent = harness.Workspace
		harness.Workspace.CurrentCamera = new
		harness.signal(harness.Workspace, "Changed:CurrentCamera"):Fire()
		harness.settle(WAIT)
		equal(listeners(old), 0)
		assert(listeners(new) > 0, "listens to the new one") -- other test files may too
		old:Destroy()
	end)

	test("choosing a station shows the way, and it starts only inside the room", function()
		press("Thorax")
		equal(received.GoToRoom[2], "Thorax")
		assert(harness.Workspace:FindFirstChild("Guide"), "guide")
		assert(shows("Walk to Room 3"), "directions")
		walkTo(harness.roblox.CFrame.new(0, 3, 0))
		-- The path and the distance follow the player, and both fade on arrival.
		local guide = harness.Workspace.Guide
		local function frames(count)
			for _ = 1, count do
				harness.signal(harness.game:GetService("RunService"), "RenderStepped"):Fire(0.1)
			end
		end
		frames(3)
		local far = tonumber(string.match(guide.Marker.Text.Text, "(%d+)m$"))
		assert(far and far > 20, guide.Marker.Text.Text)
		equal(guide.Marker.Enabled, true)
		local made = #guide:GetDescendants()
		walkTo(room("Thorax").Furniture.ExaminerSpot.CFrame)
		frames(3)
		equal(guide.Marker.Enabled, false)
		for _, item in guide:GetChildren() do
			assert(not item:IsA("BasePart") or item.Transparency == 1, "the arrows are out")
		end
		equal(#guide:GetDescendants(), made, "nothing is made while it moves")
		walkTo(harness.roblox.CFrame.new(0, 3, 0))
		received.StationStarted = nil
		pressE(room("Thorax").Furniture.ExaminerSpot)
		equal(received.StationStarted, nil)
		begin("Thorax")
		equal(harness.Workspace:FindFirstChild("Guide"), nil)
		assert(room("Thorax").LocalPatient.Patient, "patient")
		assert(gui:FindFirstChild("Hint", true), "hint")
	end)

	test("walking out of the room stops the examination, not the station", function()
		walkTo(harness.roblox.CFrame.new(0, 3, 0))
		pressE(room("Thorax").Furniture.HandRubSpot)
		equal(lastResult().status, "blocked")
		enter("Thorax")
		pressE(room("Thorax").Furniture.HandRubSpot)
		equal(lastResult().status == "blocked", false)
	end)

	test("a tool must be picked up from the trolley first", function()
		equal(gui.Hotbar:FindFirstChild("Stethoscope", true), nil)
		click(room("Thorax").Furniture.Stethoscope)
		assert(gui.Hotbar:FindFirstChild("Stethoscope", true), "in the bar")
		equal(room("Thorax").Furniture.Stethoscope.Transparency, 1)
		press("Leave")
		press("Leave")
		equal(room("Thorax"):FindFirstChild("LocalPatient"), nil)
		equal(room("Thorax").Furniture.Stethoscope.Transparency, 0)
	end)

	test("the patient lies down, and joints move", function()
		local start = begin("Thorax") -- an examiner also starts practice without the menu
		local patient = room("Thorax").LocalPatient.Patient
		local before = patient.Head.CFrame.Position
		press("talk", gui.Menu)
		press("topic_position")
		press("stand")
		assert((patient.Head.CFrame.Position - before).Magnitude > 1, "head moved")
		equal(start.mode, "Practice")
		press("Leave")
		press("Leave")
	end)

	for _, station in Config.stationOrder do
		test(`{station}: a perfect practice run through the interface scores 100`, function()
			local card = playPerfectly(begin(station))
			for _, row in card.rows do
				equal(row.status, "done", row.text.EN)
			end
			equal(card.percent, 100)
			equal(card.newBest, nil)
			local saved = harness.stored[`player_{USER}`]
			local best = if saved then saved.best else nil
			equal(best == nil or best[station] == nil or station == "Anthropometry", true)
			press("Lobby")
		end)
	end

	test("an exam visits every room, saves the scores and shows the report", function()
		press("OpenMenu")
		press("StartExam")
		harness.storeFailures = 2
		for index, station in Config.stationOrder do
			equal(received.GoToRoom[2], station)
			equal(received.GoToRoom[3], index)
			local start = begin(station)
			equal(start.mode, "Exam")
			equal(start.steps, nil)
			equal(gui:FindFirstChild("ChecklistPanel"), nil)
			local card = playPerfectly(start)
			equal(card.percent, 100, station)
			equal(card.newBest, true)
			equal(lastResult().progress, nil)
			press("Next")
		end
		equal(received.ExamReport[1].percent, 100)
		equal(#received.ExamReport[1].cards, #Config.stationOrder)
		harness.settle(0.3)
		equal(harness.stored[`player_{USER}`].best.Anthropometry.percent, 100)
		press("Lobby")
		press("OpenMenu")
		assert(shows("Best exam score: 100%"), "new best")
	end)

	test("time running out ends the exam station, and a worse score is not saved", function()
		press("StartExam")
		harness.advance(1000) -- walking takes no exam time
		harness.settle(0.3)
		begin("Anamnesis")
		harness.advance(421)
		harness.settle(0.4)
		local card = received.StationEnded[1]
		equal(card.timedOut, true)
		equal(card.timeUsed, 420)
		equal(card.newBest, false)
		equal(harness.stored[`player_{USER}`].best.Anamnesis.percent, 100)
		assert(shows("Time is up"), "time up")
		press("Lobby")
	end)

	test("requests that do not fit the session are ignored", function()
		local remotes = harness.game:GetService("ReplicatedStorage").Remotes
		received.StationStarted, received.StationEnded, received.ActionResult = nil, nil, nil
		received.GoToRoom = nil
		remotes.PerformAction:FireServer({ type = "Say", choice = "greet" })
		remotes.FinishStation:FireServer()
		remotes.NextStation:FireServer()
		remotes.BeginStation:FireServer()
		remotes.StartSession:FireServer("Practice", "Surgery")
		remotes.StartSession:FireServer("Practice", { "Anthropometry" })
		remotes.StartSession:FireServer("Cheat")
		harness.settle()
		equal(received.GoToRoom, nil)
		equal(received.StationStarted, nil)
		equal(received.StationEnded, nil)
		equal(received.ActionResult, nil)
		remotes.StartSession:FireServer("Exam")
		remotes.NextStation:FireServer() -- cannot skip a station
		harness.settle()
		equal(received.GoToRoom[3], 1)
		begin("Anamnesis")
		remotes.PerformAction:FireServer({ type = "UseTool", tool = "Hand", target = "HeadBar" })
		harness.settle()
		equal(lastResult().status, "rejected")
		press("Leave")
		press("Leave")
	end)

	task.cancel(clientThread)
end
