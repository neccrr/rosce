--!strict
-- Runs each player's clinic shift. ShiftMachine decides; this file checks where the
-- player stands, sends the result, dresses the avatar and pays out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Services = script.Parent
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local GearService = require(Services.GearService)
local ProfileService = require(Services.ProfileService)
local Progress = require(Shared.Clinic.Progress)
local RateLimit = require(Services.RateLimit)
local Remotes = require(Shared.Remotes)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local WorldService = require(Services.WorldService)

type Run = { machine: ShiftMachine.Machine, paid: number, reported: boolean }

local TICK_SECONDS = 0.25

local openAll = ClinicConfig.openAllInStudio and RunService:IsStudio()

local ShiftService = {}

local generator = Random.new()
local runs: { [number]: Run } = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function openDepartments(player: Player): { string }
	return Progress.departments(ProfileService.get(player.UserId).xp, openAll)
end

local function sendProfile(player: Player)
	local profile = ProfileService.get(player.UserId)
	local rank = Progress.rank(profile.xp)
	GearService.setTitle(player, ClinicConfig.ranks[rank].title.ID)
	Remotes.get("ClinicProfile"):FireClient(player, profile, openDepartments(player))
end

-- Pays for patients finished since the last time.
local function pay(player: Player, run: Run)
	local cards = run.machine.cards
	local report = run.machine.report
	local gains = { xp = 0, coins = 0, patients = 0, cured = 0, shifts = 0 }
	for index = run.paid + 1, #cards do
		local card = cards[index]
		gains.xp += card.xp
		gains.coins += card.coins
		gains.patients += 1
		gains.cured += if card.cured then 1 else 0
	end
	if report and not run.reported then
		run.reported = true
		gains.shifts = 1
	end
	if gains.patients + gains.shifts > 0 then
		run.paid = #cards
		ProfileService.earn(player.UserId, gains)
		sendProfile(player)
	end
end

local function update(player: Player, run: Run, outcome: ShiftMachine.Outcome?)
	local snapshot = ShiftMachine.snapshot(run.machine)
	GearService.wear(player, snapshot.worn)
	pay(player, run)
	Remotes.get("ClinicState"):FireClient(player, snapshot, outcome)
end

-- The consulting room with the fewest doctors.
local function quietestRoom(): string
	local best, fewest = ClinicConfig.consultRooms[1], math.huge
	for _, room in ClinicConfig.consultRooms do
		local count = 0
		for _, run in runs do
			if run.machine.room == room then
				count += 1
			end
		end
		if count < fewest then
			best, fewest = room, count
		end
	end
	return best
end

function ShiftService.isActive(player: Player): boolean
	return runs[player.UserId] ~= nil
end

-- `isBusy` tells whether the player is at an OSCE station.
function ShiftService.start(isBusy: (Player) -> boolean)
	ProfileService.start()

	local function listen(name: string, callback: (Player, ...any) -> ())
		Remotes.get(name).OnServerEvent:Connect(function(player, ...)
			if RateLimit.allow(player) then
				callback(player, ...)
			end
		end)
	end

	listen("ClientReady", sendProfile)
	listen("ClinicStart", function(player, id, department)
		local shift = ShiftMachine.shift(id)
		if not shift or runs[player.UserId] or isBusy(player) then
			return
		end
		-- One department, or all the open ones.
		local departments = openDepartments(player)
		if department ~= nil then
			if not table.find(departments, department) then
				return
			end
			departments = { department }
		end
		local machine = ShiftMachine.new(shift, quietestRoom(), generator, now(), departments)
		local run: Run = { machine = machine, paid = 0, reported = false }
		runs[player.UserId] = run
		update(player, run)
	end)
	listen("ClinicAction", function(player, action)
		local run = runs[player.UserId]
		if not run then
			return
		end
		ShiftMachine.tick(run.machine, now())
		local place = ShiftMachine.placeFor(run.machine, action)
		if not place then
			return
		end
		local isThere = WorldService.isInRoom(player, place)
		update(player, run, ShiftMachine.act(run.machine, action, isThere, now()))
	end)
	listen("ClinicNext", function(player)
		local run = runs[player.UserId]
		if run then
			ShiftMachine.advance(run.machine, now())
			update(player, run)
		end
	end)
	listen("ClinicLeave", function(player)
		if runs[player.UserId] then
			runs[player.UserId] = nil
			GearService.wear(player, {})
			Remotes.get("ClinicState"):FireClient(player, nil)
		end
	end)

	local function onPlayer(player: Player)
		GearService.watch(player)
		ProfileService.load(player.UserId)
		sendProfile(player)
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		runs[player.UserId] = nil
		ProfileService.forget(player.UserId)
		GearService.forget(player)
	end)

	task.spawn(function()
		while true do
			task.wait(TICK_SECONDS)
			for _, player in Players:GetPlayers() do
				local run = runs[player.UserId]
				if run and ShiftMachine.tick(run.machine, now()) then
					update(player, run)
				end
			end
		end
	end)
end

return ShiftService
