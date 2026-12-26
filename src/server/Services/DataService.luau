--!strict
-- Best exam scores of the OSCE stations.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local BestScore = require(Shared.Logic.BestScore)
local Config = require(Shared.Config)
local Store = require(script.Parent.Store)
local Types = require(Shared.Types)

type Best = { [string]: Types.BestScore }

local SCHEMA_VERSION = 1

local DataService = {}

local store: Store.Store = { store = nil, waiting = {} }
local cache: { [number]: Best } = {}
local loaded: { [number]: boolean } = {}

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
	store = Store.open(Config.dataStore.name)
end

function DataService.isAvailable(): boolean
	return store.store ~= nil
end

function DataService.load(userId: number)
	local best: Best = cache[userId] or {}
	cache[userId] = best
	local ok, saved = Store.load(store, userId, function()
		return cache[userId] == best
	end)
	if ok then
		loaded[userId] = true
		if type(saved) == "table" then
			mergeInto(best, saved.best)
		end
	end
end

function DataService.getBest(userId: number): Best
	return cache[userId] or {}
end

function DataService.forget(userId: number)
	cache[userId] = nil
	loaded[userId] = nil
end

-- Returns true if this is the player's new best, as far as the saved scores are known.
-- Saving goes on in the background.
function DataService.submit(userId: number, station: string, record: Types.BestScore): boolean
	local best = cache[userId] or {}
	cache[userId] = best
	if not BestScore.isBetter(record, best[station]) then
		return false
	end
	best[station] = record
	Store.update(store, userId, function(old: any)
		local merged: Best = {}
		if type(old) == "table" then
			mergeInto(merged, old.best)
		end
		mergeInto(merged, { [station] = record })
		return { version = SCHEMA_VERSION, best = merged }
	end)
	return loaded[userId] == true
end

return DataService
