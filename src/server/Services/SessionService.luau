--!strict
-- Runs each player's practice or exam session and handles every client request.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local ContentIndex = require(Shared.Logic.ContentIndex)
local DataService = require(script.Parent.DataService)
local Remotes = require(Shared.Remotes)
local StationRun = require(script.Parent.Parent.StationRun)
local Types = require(Shared.Types)
local WorldService = require(script.Parent.WorldService)

type Session = {
	mode: Types.Mode,
	queue: { string },
	index: number,
	run: StationRun.StationRun?, -- nil while walking to a room or reading a score card
	ended: boolean, -- the current station has its score card
	cards: { Types.ScoreCard },
}

local OUTSIDE: Types.Text = {
	ID = "Kamu di luar ruangan. Kembali ke pasien dulu.",
	EN = "You are outside the room. Go back to the patient first.",
}

local SessionService = {}

local generator = Random.new()
local available: { [string]: boolean } = {}
local sessions: { [number]: Session } = {}
local lastCase: { [number]: { [string]: string } } = {}
local budgets: { [number]: { tokens: number, at: number } } = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function random(min: number, max: number): number
	return generator:NextNumber(min, max)
end

local function withinRate(player: Player): boolean
	local limits = Config.limits
	local time = os.clock()
	local budget = budgets[player.UserId] or { tokens = limits.actionBurst, at = time }
	budget.tokens = math.min(limits.actionBurst, budget.tokens + (time - budget.at) * limits.actionsPerSecond)
	budget.at = time
	budgets[player.UserId] = budget
	if budget.tokens < 1 then
		return false
	end
	budget.tokens -= 1
	return true
end

local function sendLobby(player: Player)
	local stations = {}
	for _, id in Config.stationOrder do
		table.insert(stations, {
			id = id,
			title = ContentIndex.title(id),
			available = available[id] == true,
		})
	end
	local state: Types.LobbyState = {
		stations = stations,
		best = DataService.getBest(player.UserId),
		savingAvailable = DataService.isAvailable(),
	}
	Remotes.get("LobbyState"):FireClient(player, state)
end

local function pickCase(player: Player, station: string): Types.Case
	local cases = ContentIndex.cases(station)
	local seen = lastCase[player.UserId] or {}
	lastCase[player.UserId] = seen
	local choices = {}
	for _, case in cases do
		if case.id ~= seen[station] or #cases == 1 then
			table.insert(choices, case)
		end
	end
	local case = choices[generator:NextInteger(1, #choices)]
	seen[station] = case.id
	return case
end

-- The player walks to the room; the clock starts once they report to the examiner.
local function sendToRoom(player: Player, session: Session)
	session.ended = false
	local station = session.queue[session.index]
	Remotes.get("GoToRoom"):FireClient(player, session.mode, station, session.index, #session.queue)
end

local function onBeginStation(player: Player)
	local session = sessions[player.UserId]
	if not session or session.run or session.ended then
		return
	end
	local station = session.queue[session.index]
	if not WorldService.isInRoom(player, station) then
		return
	end
	local run = StationRun.new(station, pickCase(player, station), session.mode, random, now())
	session.run = run
	Remotes.get("StationStarted"):FireClient(player, run:startPayload(session.index, #session.queue))
end

local function finishStation(player: Player, session: Session, timedOut: boolean)
	local run = session.run
	if not run then
		return
	end
	session.run = nil
	session.ended = true
	local card = run:finish(now(), timedOut)
	if session.mode == "Exam" then
		card.newBest = DataService.submit(player.UserId, card.station, {
			percent = card.percent,
			timeUsed = card.timeUsed,
			savedAt = os.time(),
		})
	end
	table.insert(session.cards, card)
	Remotes.get("StationEnded"):FireClient(player, card, session.index < #session.queue)
end

local function endSession(player: Player)
	sessions[player.UserId] = nil
	Remotes.get("SessionEnded"):FireClient(player)
	sendLobby(player)
end

local function sendReport(player: Player, session: Session)
	local earned, possible, flagged = 0, 0, 0
	for _, card in session.cards do
		earned += card.earned
		possible += card.possible
		flagged += card.flagged
	end
	local report: Types.ExamReport = {
		cards = session.cards,
		percent = if possible > 0 then math.floor(earned / possible * 100 + 0.5) else 0,
		flagged = flagged,
	}
	Remotes.get("ExamReport"):FireClient(player, report)
end

local function onStartSession(player: Player, mode: any, station: any)
	local current = sessions[player.UserId]
	if current and current.run then
		return
	end
	local queue = {}
	if mode == "Practice" then
		if type(station) ~= "string" or not available[station] then
			return
		end
		queue = { station }
	elseif mode == "Exam" then
		for _, id in Config.stationOrder do
			if available[id] then
				table.insert(queue, id)
			end
		end
	end
	if #queue == 0 then
		return
	end
	local session: Session = { mode = mode, queue = queue, index = 1, run = nil, ended = false, cards = {} }
	sessions[player.UserId] = session
	sendToRoom(player, session)
end

local function onPerformAction(player: Player, raw: any)
	local session = sessions[player.UserId]
	if not session or not session.run then
		return
	end
	if session.run:isExpired(now()) then
		finishStation(player, session, true)
		return
	end
	local inRoom = WorldService.isInRoom(player, session.queue[session.index])
	local result = if inRoom then session.run:perform(raw) else session.run:refuse(OUTSIDE)
	Remotes.get("ActionResult"):FireClient(player, result)
end

local function onFinishStation(player: Player)
	local session = sessions[player.UserId]
	if session and session.run then
		finishStation(player, session, session.run:isExpired(now()))
	end
end

local function onNextStation(player: Player)
	local session = sessions[player.UserId]
	if not session or not session.ended then
		return
	end
	if session.index < #session.queue then
		session.index += 1
		sendToRoom(player, session)
	elseif session.mode == "Exam" then
		sendReport(player, session)
	end
end

local function onLeaveSession(player: Player)
	if sessions[player.UserId] then
		endSession(player)
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(WorldService.prepareCharacter)
	if player.Character then
		WorldService.prepareCharacter(player.Character)
	end
	DataService.load(player.UserId)
	sendLobby(player)
end

-- `stations` names the stations with valid content.
function SessionService.start(stations: { [string]: boolean })
	available = stations

	local function listen(name: string, callback: (Player, ...any) -> ())
		Remotes.get(name).OnServerEvent:Connect(function(player, ...)
			if withinRate(player) then
				callback(player, ...)
			end
		end)
	end
	listen("ClientReady", sendLobby)
	listen("StartSession", onStartSession)
	listen("BeginStation", onBeginStation)
	listen("PerformAction", onPerformAction)
	listen("FinishStation", onFinishStation)
	listen("NextStation", onNextStation)
	listen("LeaveSession", onLeaveSession)

	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayer, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		sessions[player.UserId] = nil
		lastCase[player.UserId] = nil
		budgets[player.UserId] = nil
		DataService.forget(player.UserId)
	end)

	task.spawn(function()
		while true do
			task.wait(0.25)
			for _, player in Players:GetPlayers() do
				local session = sessions[player.UserId]
				if session and session.run and session.run:isExpired(now()) then
					finishStation(player, session, true)
				end
			end
		end
	end)
end

return SessionService
