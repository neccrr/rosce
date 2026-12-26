--!strict
-- Runs the hospital shifts, for one player or a team. ShiftMachine decides; this file
-- checks where a player stands, sends the results, moves the patient and pays out.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Services = script.Parent
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local GearService = require(Services.GearService)
local LobbyService = require(Services.LobbyService)
local PartyService = require(Services.PartyService)
local PatientService = require(Services.PatientService)
local ProfileService = require(Services.ProfileService)
local Progress = require(Shared.Clinic.Progress)
local RateLimit = require(Services.RateLimit)
local Remotes = require(Shared.Remotes)
local RoomService = require(Services.RoomService)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Settings = require(Shared.UI.Settings)
local Types = require(Shared.Types)
local WorldService = require(Services.WorldService)

type Paid = { xp: number, coins: number, cards: number, shift: boolean }
type Run = {
	machine: ShiftMachine.Machine,
	players: { [number]: Player },
	paid: { [number]: Paid }, -- what each member has received so far
	patient: string?, -- the one walking around for this shift
	name: string?, -- of that patient
	isWaiting: boolean, -- the patient has not been called yet
}

local TICK_SECONDS = 0.25
local LOBBY_TICKS = 4 -- the boards change once a second at most
local ARRIVAL_MARGIN = 0.75 -- seconds; the player's screen may be slightly ahead

local openAll = ClinicConfig.openAllInStudio and RunService:IsStudio()

local loadProblem = {
	ID = "Progresmu belum bisa dimuat. Kami terus mencoba, dan hasil baru tetap disimpan.",
	EN = "Your progress could not be loaded yet. We keep trying, and new results are still saved.",
}

local ShiftService = {}

local generator = Random.new()
local runs: { [number]: Run } = {} -- by member; a team shares one
local shiftCount = 0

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
	Remotes.get("ClinicProfile")
		:FireClient(player, profile, openDepartments(player), ProfileService.isLoaded(player.UserId))
end

local function notice(player: Player, text: Types.Text?)
	if text then
		Remotes.get("Notice"):FireClient(player, text)
	end
end

-- Every shift once, although each member of a team points to it.
local function eachRun(use: (Run) -> ())
	local seen: { [Run]: boolean } = {}
	for _, run in table.clone(runs) do
		if not seen[run] then
			seen[run] = true
			use(run)
		end
	end
end

local function announceTeams(newcomer: Player?)
	local teams: { PartyService.Team } = {}
	eachRun(function(run)
		local machine = run.machine
		local doctor = run.players[machine.members[1]]
		if doctor and ShiftMachine.canJoin(machine) then
			table.insert(teams, {
				id = doctor.UserId,
				name = doctor.DisplayName,
				shift = machine.shift.id,
				count = #machine.members,
			})
		end
	end)
	PartyService.announce(teams, newcomer)
end

-- Pays a member for what they earned since the last time.
local function pay(player: Player, run: Run)
	local machine = run.machine
	local id = player.UserId
	local paid, earned = run.paid[id], machine.earned[id]
	local codex: { [string]: number } = {}
	local gains =
		{ xp = earned.xp - paid.xp, coins = earned.coins - paid.coins, patients = 0, cured = 0, shifts = 0 }
	for index = paid.cards + 1, #machine.cards do
		local card = machine.cards[index]
		if table.find(card.helpers, id) then
			gains.patients += 1
			if card.cured then
				gains.cured += 1
				codex[card.condition] = math.floor(card.accuracy * 100 + 0.5)
			end
		end
	end
	paid.cards = #machine.cards
	if machine.report and not paid.shift then
		paid.shift = true
		gains.shifts = 1
	end
	if gains.patients + gains.shifts > 0 then
		paid.xp, paid.coins = earned.xp, earned.coins
		local all: { [string]: any } = gains :: any
		all.codex = codex
		ProfileService.earn(id, all)
		sendProfile(player)
	end
end

-- The patient of this shift comes in, goes where the shift says, and walks out at the end.
local function movePatient(run: Run)
	local snapshot = if #run.machine.members > 0
		then ShiftMachine.snapshot(run.machine, run.machine.members[1])
		else nil
	local patient = if snapshot then snapshot.patient else nil
	local before = run.patient
	if before and (not patient or patient.id ~= before) then
		PatientService.discharge(before, now())
	end
	run.patient = if patient then patient.id else nil
	run.name = if patient then patient.name else nil
	run.isWaiting = snapshot ~= nil and snapshot.stage == "Registration"
	if patient then
		PatientService.sync(patient, now())
	end
end

-- Sends the shift to all its members. Only the one who acted hears the outcome.
local function update(run: Run, actor: Player?, outcome: ShiftMachine.Outcome?)
	movePatient(run)
	for id, player in table.clone(run.players) do
		local snapshot = ShiftMachine.snapshot(run.machine, id)
		for _, member in snapshot.team do
			member.name = run.players[member.id].DisplayName
		end
		GearService.wear(player, snapshot.worn)
		pay(player, run)
		Remotes.get("ClinicState"):FireClient(player, snapshot, if player == actor then outcome else nil)
	end
end

local function enter(run: Run, player: Player)
	runs[player.UserId] = run
	run.players[player.UserId] = player
	run.paid[player.UserId] = { xp = 0, coins = 0, cards = #run.machine.cards, shift = false }
end

local function leave(player: Player)
	local run = runs[player.UserId]
	if not run then
		return
	end
	local machine = run.machine
	local wasDoctor = machine.members[1] == player.UserId
	runs[player.UserId] = nil
	run.players[player.UserId] = nil
	GearService.wear(player, {})
	if ShiftMachine.leave(machine, player.UserId, now()) == 0 then
		movePatient(run)
	else
		update(run)
		if wasDoctor and machine.phase ~= "report" then
			notice(run.players[machine.members[1]], {
				ID = "Dokter tim keluar. Sekarang kamu dokternya.",
				EN = "The team's doctor left. You are the doctor now.",
			})
		end
	end
	announceTeams()
end

-- The consulting room with the fewest shifts, when every room has an owner.
local function quietestRoom(): string
	local counts = {}
	eachRun(function(run)
		counts[run.machine.room] = (counts[run.machine.room] or 0) + 1
	end)
	local best = ClinicConfig.consultRooms[1]
	for _, room in ClinicConfig.consultRooms do
		if (counts[room] or 0) < (counts[best] or 0) then
			best = room
		end
	end
	return best
end

function ShiftService.isActive(player: Player): boolean
	return runs[player.UserId] ~= nil
end

-- The boards in the atrium and the lights over the exam rooms.
local function showLobby()
	local seen: { LobbyService.Visit } = {}
	eachRun(function(run)
		if run.patient then
			table.insert(
				seen,
				{ room = run.machine.room, patient = run.name or "", isWaiting = run.isWaiting }
			)
		end
	end)
	LobbyService.show(seen)
end

-- `isBusy` tells whether the player is at an OSCE station.
function ShiftService.start(isBusy: (Player) -> boolean)
	ProfileService.start()
	PatientService.start()
	RoomService.start()
	LobbyService.start()

	local function listen(name: string, callback: (Player, ...any) -> ())
		Remotes.get(name).OnServerEvent:Connect(function(player, ...)
			if RateLimit.allow(player) then
				callback(player, ...)
			end
		end)
	end

	-- After time has changed a shift by itself.
	local function onTick(run: Run)
		update(run)
		if run.machine.phase == "report" then
			announceTeams()
		end
	end

	listen("ClientReady", function(player)
		sendProfile(player)
		announceTeams(player)
	end)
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
		shiftCount += 1
		local room = RoomService.assign(player) or quietestRoom()
		local machine =
			ShiftMachine.new(shift, room, generator, now(), departments, player.UserId, `shift{shiftCount}`)
		local run: Run = { machine = machine, players = {}, paid = {}, patient = nil, isWaiting = false }
		PartyService.forget(player)
		enter(run, player)
		update(run)
		announceTeams()
	end)
	listen("ClinicAction", function(player, action)
		local run = runs[player.UserId]
		if not run then
			return
		end
		local machine = run.machine
		if ShiftMachine.tick(machine, now()) then
			onTick(run)
		end
		local place = ShiftMachine.placeFor(machine, action)
		if not place then
			return
		end
		local isThere = WorldService.isInRoom(player, place)
		local hasArrived = run.patient == nil
			or PatientService.hasArrived(run.patient, now() + ARRIVAL_MARGIN)
		update(run, player, ShiftMachine.act(machine, action, isThere, now(), player.UserId, hasArrived))
	end)
	listen("ClinicNext", function(player)
		local run = runs[player.UserId]
		if run then
			ShiftMachine.advance(run.machine, now(), player.UserId)
			update(run)
			if run.machine.phase == "report" then
				announceTeams()
			end
		end
	end)
	listen("ClinicLeave", function(player)
		if runs[player.UserId] then
			leave(player)
			Remotes.get("ClinicState"):FireClient(player, nil)
		end
	end)

	listen("TeamAsk", function(player, doctorId)
		if runs[player.UserId] or isBusy(player) then
			return
		end
		local run = if type(doctorId) == "number" then runs[doctorId] else nil
		local isOpen = run and run.machine.members[1] == doctorId and ShiftMachine.canJoin(run.machine)
		PartyService.ask(player, if run and isOpen then run.players[doctorId] else nil)
	end)
	listen("TeamAnswer", function(player, askerId, accepted)
		local run = runs[player.UserId]
		if not run or run.machine.members[1] ~= player.UserId then
			return
		end
		local asker = PartyService.answer(player, askerId, accepted)
		if not asker or runs[asker.UserId] or isBusy(asker) then
			return
		elseif ShiftMachine.join(run.machine, asker.UserId) then
			enter(run, asker)
			update(run)
			announceTeams()
		else
			notice(asker, {
				ID = "Tim ini sudah penuh atau selesai.",
				EN = "That team is full or has finished.",
			})
		end
	end)

	listen("RoomClaim", function(player, id)
		if runs[player.UserId] then
			notice(player, {
				ID = "Pindah ruang bisa dilakukan setelah shift ini.",
				EN = "You can change rooms after this shift.",
			})
			return
		end
		local _, text = RoomService.claim(player, id)
		notice(player, text)
	end)
	listen("RoomDecorate", function(player, slot, item)
		local ok, text = RoomService.decorate(player, slot, item, function(refusal)
			notice(player, refusal)
			sendProfile(player)
		end)
		notice(player, text)
		if ok then
			sendProfile(player)
		end
	end)
	listen("SaveSetting", function(player, name, value)
		if table.find(Settings, name) and type(value) == "number" and value >= 0 and value <= 1 then
			ProfileService.choose(player.UserId, "settings", name, value)
		end
	end)

	local function onPlayer(player: Player)
		GearService.watch(player)
		local isTold = false
		local isHere = ProfileService.load(player.UserId, function()
			if not isTold then
				isTold = true
				notice(player, loadProblem)
			end
		end)
		if isHere then
			sendProfile(player)
		end
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		leave(player)
		PartyService.leave(player)
		RoomService.release(player)
		ProfileService.forget(player.UserId)
		GearService.forget(player)
	end)

	task.spawn(function()
		local ticks = 0
		while true do
			task.wait(TICK_SECONDS)
			eachRun(function(run)
				if ShiftMachine.tick(run.machine, now()) then
					onTick(run)
				end
			end)
			PatientService.tick(now())
			ticks += 1
			if ticks % LOBBY_TICKS == 0 then
				showLobby()
			end
		end
	end)
end

return ShiftService
