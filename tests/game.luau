-- Plays the real server and client scripts against each other.

local harness = require("./harness")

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
	local Maths = server.require(harness.Shared.Logic.Anthropometry)

	server.run(harness.Server.Main)
	local player = harness.join(USER)
	local client = harness.context()
	local task = require("@lune/task")
	local clientThread = task.spawn(function()
		client.run(harness.Client.Main)
	end)
	harness.settle()

	local gui = player.PlayerGui.OsceGui.Root
	local stations = harness.Workspace.OsceWorld.Stations

	local function press(name)
		local button = gui:FindFirstChild(name, true)
		assert(button, `no button called "{name}"`)
		harness.signal(button, "Activated"):Fire()
		harness.settle(0.03)
	end
	local function clickTarget(name)
		local detector = stations.Anthropometry:FindFirstChild(name).ClickDetector
		harness.signal(detector, "MouseClick"):Fire(player)
		harness.settle(0.03)
	end
	local function shows(text)
		for _, item in gui:GetDescendants() do
			if
				(item:IsA("TextLabel") or item:IsA("TextButton")) and string.find(item.Text, text, 1, true)
			then
				return true
			end
		end
		return false
	end
	local function lastResult()
		return received.ActionResult[1]
	end
	local function type_(field, value)
		gui:FindFirstChild(field, true):FindFirstChild("Input", true).Text = value
		harness.signal(gui:FindFirstChild(field, true):FindFirstChild("Input", true), "Changed:Text"):Fire()
		harness.signal(gui:FindFirstChild(field, true):FindFirstChild("Save", true), "Activated"):Fire()
		harness.settle(0.03)
	end

	-- Plays the whole station through the interface and returns the score card.
	local function playPerfectly()
		local readings = { weight = {}, height = {}, waist = {}, hip = {}, arm = {} }
		local function measure(tool, target, key)
			press(tool)
			for _ = 1, 3 do
				clickTarget(target)
				table.insert(readings[key], lastResult().reading.value)
			end
		end
		for _, choice in { "greet", "identity", "consent", "remove_shoes", "stand_straight", "breathe_out" } do
			press(choice)
		end
		press("Sanitizer")
		press("Scale")
		clickTarget("ZeroKnob")
		measure("Scale", "ScalePlatform", "weight")
		measure("Stadiometer", "HeadBar", "height")
		press("Hands")
		clickTarget("LowestRib")
		clickTarget("IliacCrest")
		measure("TapeMeasure", "WaistMidpoint", "waist")
		measure("TapeMeasure", "HipWidest", "hip")
		measure("TapeMeasure", "ArmMidpoint", "arm")
		press("talk")
		press("close")
		press("Sanitizer")

		press("worksheet")
		local average = {}
		for key, list in readings do
			average[key] = Maths.average(list)
		end
		type_("avgWeight", string.format("%.1f", average.weight))
		type_("avgHeight", (string.gsub(string.format("%.1f", average.height), "%.", ","))) -- comma decimals
		type_("avgWaist", string.format("%.1f", average.waist))
		type_("avgHip", string.format("%.1f", average.hip))
		type_("avgArm", string.format("%.1f", average.arm))
		local bmi = Maths.bmi(average.weight, average.height)
		type_("bmi", string.format("%.1f", bmi))
		press(Maths.bmiClass(bmi))
		local ratio = average.waist / average.hip
		type_("whr", string.format("%.2f", ratio))
		local sex = received.StationStarted[1].patient.sex
		harness
			.signal(gui:FindFirstChild("whrRisk", true):FindFirstChild(Maths.whrRisk(ratio, sex), true), "Activated")
			:Fire()
		harness.settle(0.03)
		press("Finish")
		press("Finish")
		return received.StationEnded[1]
	end

	test("the server starts without warnings", function()
		equal(table.concat(harness.warnings, "\n"), "")
	end)

	test("every clickable target of the checklist exists in the world", function()
		for _, name in { "ZeroKnob", "ScalePlatform", "HeadBar", "WaistMidpoint", "ArmNearElbow" } do
			assert(stations.Anthropometry:FindFirstChild(name).ClickDetector, name)
		end
	end)

	test("the lobby shows the saved score and opens in Indonesian, then switches to English", function()
		assert(shows("Skor ujian terbaik: 10%"), "saved score")
		assert(shows("Segera hadir"), "planned stations")
		press("Language")
		assert(shows("Best exam score: 10%"), "English")
	end)

	test("practice shows hints and corrects a wrong site", function()
		press("Anthropometry")
		equal(received.StationStarted[1].mode, "Practice")
		equal(received.StationStarted[1].endsAt, nil)
		assert(gui:FindFirstChild("Hint", true), "hint")
		press("TapeMeasure")
		clickTarget("Navel")
		equal(lastResult().status, "wrong")
		assert(lastResult().reading, "a wrong site still gives a reading")
		-- Targets of other tools do nothing.
		received.ActionResult = nil
		clickTarget("HeadBar")
		equal(received.ActionResult, nil)
		press("Leave")
		press("Leave")
		assert(gui:FindFirstChild("Lobby"), "back in the lobby")
	end)

	test("a perfect practice run scores 100 and saves nothing", function()
		press("Anthropometry")
		local card = playPerfectly()
		for _, row in card.rows do
			equal(row.status, "done", row.text.EN)
		end
		equal(card.percent, 100)
		equal(card.flagged, 0)
		equal(card.newBest, nil)
		equal(harness.stored[`player_{USER}`].best.Anthropometry.percent, 10)
		press("Lobby")
	end)

	test("exam mode hides the checklist and never reveals results", function()
		press("StartExam")
		local start = received.StationStarted[1]
		equal(start.mode, "Exam")
		equal(start.steps, nil)
		equal(gui:FindFirstChild("ChecklistPanel"), nil)
		press("TapeMeasure")
		clickTarget("Navel")
		equal(lastResult().status, "noted")
		equal(lastResult().progress, nil)
		press("talk")
		press("Leave")
		press("Leave")
	end)

	test("a perfect exam saves the score, survives DataStore failures, and shows the report", function()
		press("StartExam")
		harness.storeFailures = 2
		local card = playPerfectly()
		equal(card.percent, 100)
		equal(card.newBest, true)
		harness.settle(0.3)
		equal(harness.stored[`player_{USER}`].best.Anthropometry.percent, 100)
		press("Next")
		equal(received.ExamReport[1].percent, 100)
		assert(shows("Exam report"), "report")
		press("Lobby")
		assert(shows("Best exam score: 100%"), "new best in the lobby")
	end)

	test("time running out ends the exam station, and a worse score is not saved", function()
		press("StartExam")
		press("greet")
		harness.advance(421)
		harness.settle(0.4)
		local card = received.StationEnded[1]
		equal(card.timedOut, true)
		equal(card.timeUsed, 420)
		equal(card.newBest, false)
		equal(harness.stored[`player_{USER}`].best.Anthropometry.percent, 100)
		assert(shows("Time is up"), "time up")
		press("Lobby")
	end)

	test("requests that do not fit the session are ignored", function()
		local remotes = harness.game:GetService("ReplicatedStorage").Remotes
		received.StationStarted, received.StationEnded, received.ActionResult = nil, nil, nil
		remotes.PerformAction:FireServer({ type = "Say", choice = "greet" })
		remotes.FinishStation:FireServer()
		remotes.NextStation:FireServer()
		remotes.StartSession:FireServer("Practice", "PPE")
		remotes.StartSession:FireServer("Practice", { "Anthropometry" })
		remotes.StartSession:FireServer("Cheat")
		harness.settle()
		equal(received.StationStarted, nil)
		equal(received.StationEnded, nil)
		equal(received.ActionResult, nil)
		remotes.StartSession:FireServer("Practice", "Anthropometry")
		harness.settle()
		remotes.PerformAction:FireServer({ type = "UseTool", tool = "Scale", target = "HeadBar" })
		harness.settle()
		equal(lastResult().status, "rejected")
		press("Leave")
		press("Leave")
	end)

	task.cancel(clientThread)
end
