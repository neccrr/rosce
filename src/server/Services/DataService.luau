--!strict
-- Best exam scores, one DataStore key per player.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local BestScore = require(Shared.Logic.BestScore)
local Config = require(Shared.Config)
local Types = require(Shared.Types)

type Best = { [string]: Types.BestScore }

local SCHEMA_VERSION = 1

local DataService = {}

local store: DataStore? = nil
local cache: { [number]: Best } = {}
local pendingSaves = 0

-- Runs `callback` until it succeeds, waiting twice as long after each failure.
local function retry(label: string, callback: () -> any): (boolean, any)
	local settings = Config.dataStore
	local delaySeconds = settings.firstRetryDelay
	local problem: any = nil
	for attempt = 1, settings.attempts do
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end
		problem = result
		if attempt < settings.attempts then
			task.wait(delaySeconds)
			delaySeconds *= 2
		end
	end
	warn(`[DataService] {label} failed after {settings.attempts} attempts: {problem}`)
	return false, problem
end

local function keyFor(userId: number): string
	return `player_{userId}`
end

local function mergeInto(target: Best, source: any)
	if type(source) ~= "table" then
		return
	end
	for station, record in source do
		if
			type(station) == "string"
			and type(record) == "table"
			and type(record.percent) == "number"
			and type(record.timeUsed) == "number"
			and BestScore.isBetter(record, target[station])
		then
			target[station] = record
		end
	end
end

function DataService.start()
	-- Fails in Studio when the place is unpublished or API access is off.
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(Config.dataStore.name)
	end)
	if ok then
		store = result
	else
		warn(`[DataService] Scores will not be saved: {result}`)
	end

	game:BindToClose(function()
		local deadline = os.clock() + 25
		while pendingSaves > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

function DataService.isAvailable(): boolean
	return store ~= nil
end

function DataService.load(userId: number)
	local best: Best = cache[userId] or {}
	cache[userId] = best
	local currentStore = store
	if not currentStore then
		return
	end
	local ok, saved = retry("Loading scores", function()
		return currentStore:GetAsync(keyFor(userId))
	end)
	if ok and type(saved) == "table" then
		mergeInto(best, saved.best)
	end
end

function DataService.getBest(userId: number): Best
	return cache[userId] or {}
end

function DataService.forget(userId: number)
	cache[userId] = nil
end

-- Returns true if this is the player's new best. Saving goes on in the background.
function DataService.submit(userId: number, station: string, record: Types.BestScore): boolean
	local best = cache[userId] or {}
	cache[userId] = best
	if not BestScore.isBetter(record, best[station]) then
		return false
	end
	best[station] = record

	local currentStore = store
	if currentStore then
		pendingSaves += 1
		task.spawn(function()
			retry("Saving a score", function()
				-- Merging with what is stored means a failed load or another server
				-- can never make this overwrite a better score.
				return currentStore:UpdateAsync(keyFor(userId), function(old: any)
					local merged: Best = {}
					if type(old) == "table" then
						mergeInto(merged, old.best)
					end
					mergeInto(merged, { [station] = record })
					return { version = SCHEMA_VERSION, best = merged }
				end)
			end)
			pendingSaves -= 1
		end)
	end
	return true
end

return DataService
