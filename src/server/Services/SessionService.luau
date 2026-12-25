--!strict
-- Runs each player's practice or exam session and handles every client request.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local ContentIndex = require(Shared.Logic.ContentIndex)
local DataService = require(script.Parent.DataService)
local Handler = require(script.Parent.Parent.Stations.Handler)
local Remotes = require(Shared.Remotes)
local StationRun = require(script.Parent.Parent.StationRun)
local Types = require(Shared.Types)
local WorldService = require(script.Parent.WorldService)

type Session = {
	mode: Types.Mode,
	queue: { string },
	index: number,
	run: StationRun.StationRun?, -- nil between stations
	cards: { Types.ScoreCard },
}

type Built = { content: ContentIndex.StationContent, handler: Handler.Handler }

local SessionService = {}

local generator = Random.new()
local built: { [string]: Built } = {}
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
			available = built[id] ~= nil,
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
	local cases = built[station].content.cases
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

local function beginStation(player: Player, session: Session)
	local station = session.queue[session.index]
	local entry = built[station]
	local case = pickCase(player, station)
	local run = StationRun.new(entry.content.checklist, case, entry.handler, session.mode, random, now())
	session.run = run
	WorldService.seat(player, station)
	Remotes.get("StationStarted"):FireClient(player, run:startPayload(session.index, #session.queue))
end

local function finishStation(player: Player, session: Session, timedOut: boolean)
	local run = session.run
	if not run then
		return
	end
	session.run = nil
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
	WorldService.returnToLobby(player)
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
		if type(station) ~= "string" or not built[station] then
			return
		end
		queue = { station }
	elseif mode == "Exam" then
		for _, id in Config.stationOrder do
			if built[id] then
				table.insert(queue, id)
			end
		end
	end
	if #queue == 0 then
		return
	end
	local session: Session = { mode = mode, queue = queue, index = 1, run = nil, cards = {} }
	sessions[player.UserId] = session
	beginStation(player, session)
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
	Remotes.get("ActionResult"):FireClient(player, session.run:perform(raw))
end

local function onFinishStation(player: Player)
	local session = sessions[player.UserId]
	if session and session.run then
		finishStation(player, session, session.run:isExpired(now()))
	end
end

local function onNextStation(player: Player)
	local session = sessions[player.UserId]
	if not session or session.run then
		return
	end
	if session.index < #session.queue then
		session.index += 1
		beginStation(player, session)
	elseif session.mode == "Exam" then
		sendReport(player, session)
	end
end

local function onLeaveSession(player: Player)
	if sessions[player.UserId] then
		endSession(player)
	end
end

local function onCharacter(player: Player, character: Model)
	WorldService.prepareCharacter(character)
	-- A respawn in the middle of a station goes back to that station.
	local session = sessions[player.UserId]
	if session then
		WorldService.seat(player, session.queue[session.index])
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	if player.Character then
		onCharacter(player, player.Character)
	end
	DataService.load(player.UserId)
	sendLobby(player)
end

-- `stations` holds the stations with valid content and a handler.
function SessionService.start(stations: { [string]: Built })
	built = stations

	local function listen(name: string, callback: (Player, ...any) -> ())
		Remotes.get(name).OnServerEvent:Connect(function(player, ...)
			if withinRate(player) then
				callback(player, ...)
			end
		end)
	end
	listen("ClientReady", sendLobby)
	listen("StartSession", onStartSession)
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
