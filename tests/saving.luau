-- Saved progress when loading is slow or fails, and the messages between players.

local task = require("@lune/task")

local harness = require("./harness")

return function(test, equal)
	local USER = 91
	local KEY = `player_{USER}`
	harness.reset()

	local function saved(coins, xp)
		return { version = 2, xp = xp or 0, coins = coins, patients = 0, cured = 0, shifts = 0 }
	end
	-- A fresh server with its own memory.
	local function open()
		local context = harness.context()
		local settings = context.require(harness.Shared.Config).dataStore
		settings.firstRetryDelay = 0.001
		settings.reloadAfter = 0.05
		local ProfileService = context.require(harness.Server.Services.ProfileService)
		ProfileService.start()
		return ProfileService
	end
	local function load(service)
		return service.load(USER, function() end)
	end

	test("leaving while the progress loads does not count it twice afterwards", function()
		harness.stored = { [KEY] = saved(100, 600) }
		local service = open()
		harness.storeDelay = 0.03
		local first
		task.spawn(function()
			first = load(service)
		end)
		service.forget(USER)
		equal(load(service), true)
		harness.settle(0.05)
		harness.storeDelay = 0
		equal(first, false)
		equal(service.get(USER).coins, 100)
		equal(service.get(USER).xp, 600)
		service.forget(USER)
		equal(service.isLoaded(USER), false)
	end)

	test("the same coins cannot be spent on two servers", function()
		harness.stored = { [KEY] = saved(100) }
		local one, two = open(), open()
		load(one)
		load(two)
		local refused = 0
		local function onRefused()
			refused += 1
		end
		equal(one.buy(USER, "desk_bear", 100, onRefused), true)
		equal(two.buy(USER, "desk_cactus", 90, onRefused), true)
		harness.settle(0.02)
		equal(refused, 1)
		equal(harness.stored[KEY].coins, 0)
		equal(harness.stored[KEY].owned.desk_bear, true)
		equal(harness.stored[KEY].owned.desk_cactus, nil)
		equal(two.get(USER).owned.desk_cactus, nil)
		equal(two.get(USER).coins, 0)
	end)

	test("coins that were just earned are saved before they are spent", function()
		harness.stored = { [KEY] = saved(0) }
		local service = open()
		load(service)
		harness.storeFailures = 2 -- the first save has to be repeated
		service.earn(USER, { coins = 50 })
		equal(service.buy(USER, "desk_cactus", 40, error), true)
		harness.settle(0.05)
		equal(harness.stored[KEY].coins, 10)
		equal(harness.stored[KEY].owned.desk_cactus, true)
	end)

	test("a failed load is noticed, repeated, and what was earned meanwhile is added once", function()
		harness.stored = { [KEY] = saved(30, 500) }
		harness.storeFailures = 4 -- one whole round
		local service = open()
		local problems = 0
		task.spawn(service.load, USER, function()
			problems += 1
		end)
		harness.settle(0.03)
		equal(problems, 1)
		equal(service.isLoaded(USER), false)
		service.earn(USER, { coins = 5, xp = 10 })
		harness.settle(0.1)
		equal(service.isLoaded(USER), true)
		equal(service.get(USER).coins, 35)
		equal(harness.stored[KEY].coins, 35)
		equal(harness.stored[KEY].xp, 510)
		table.clear(harness.warnings)
	end)

	test("choices that were still waiting are saved when the server closes", function()
		harness.stored = { [KEY] = saved(0) }
		local service = open()
		load(service)
		service.choose(USER, "settings", "master", 0.25)
		equal(harness.stored[KEY].settings, nil)
		service.flushAll()
		harness.settle(0.01)
		equal(harness.stored[KEY].settings.master, 0.25)
	end)

	test("nobody can keep ringing two doctors at once", function()
		harness.reset()
		harness.stored = {}
		local server = harness.context()
		local limits = server.require(harness.Shared.Config).limits
		limits.actionsPerSecond, limits.actionBurst = 1e6, 1e6
		server.run(harness.Server.Main)
		harness.settle()
		local doctors = {}
		for index, id in { 201, 202 } do
			local doctor, act = harness.guest(id, `Doctor {index}`)
			act("ClinicStart", "Morning")
			doctors[index] = doctor
		end
		local pest, ask = harness.guest(203, "Pest")
		local rings = 0
		for _ = 1, 5 do
			for index, id in { 201, 202 } do
				ask("TeamAsk", id)
				local inbox = harness.inbox[doctors[index]]
				if inbox.TeamRequest then
					rings += 1
					inbox.TeamRequest = nil
				end
			end
		end
		equal(rings, 2)

		-- An invalid action does not hide what time has changed.
		local ShiftMachine = server.require(harness.Shared.Clinic.ShiftMachine)
		local tick = ShiftMachine.tick
		local inbox = harness.inbox[doctors[1]]
		inbox.ClinicState = nil
		ShiftMachine.tick = function(...)
			tick(...)
			return true
		end
		harness
			.signal(harness.game:GetService("ReplicatedStorage").Remotes.ClinicAction, "OnServerEvent")
			:Fire(doctors[1], { type = "Nonsense" })
		ShiftMachine.tick = tick
		assert(inbox.ClinicState, "the team hears about it")
		for _, player in { pest, doctors[1], doctors[2] } do
			harness.part(player)
		end
		harness.reset()
	end)
end
