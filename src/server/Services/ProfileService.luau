--!strict
-- Progress in the hospital: experience points, coins, treated patients, the case book,
-- decorations and settings.
--
-- Every save is a small change made to what is stored at that moment (UpdateAsync), never
-- a copy of what this server remembers. So a failed load or a second server can never
-- wipe progress, and no lock on the profile is needed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Store = require(script.Parent.Store)

export type Profile = {
	xp: number,
	coins: number,
	patients: number,
	cured: number,
	shifts: number,
	codex: { [string]: number }, -- best percentage for each condition treated correctly
	owned: { [string]: boolean }, -- decorations
	room: { [string]: string }, -- the decoration in each place, "" for none
	settings: { [string]: number }, -- 0 to 1, see Shared.UI.Settings
}

type Choices = { room: { [string]: string }, settings: { [string]: number } }

local FIELDS = { "xp", "coins", "patients", "cured", "shifts" }
local SCHEMA_VERSION = 2 -- version 1 had only FIELDS, and is read as it is
local SAVE_AFTER = 4 -- seconds, so that clicking through choices is one save

local ProfileService = {}

local store: Store.Store = { store = nil, waiting = {} }
local profiles: { [number]: Profile } = {} -- only the ones that have loaded
local early: { [number]: Profile } = {} -- what happened before that, not saved yet
local loading: { [number]: {} } = {} -- a new table for every visit
local unsaved: { [number]: Choices } = {}

local function empty(): Profile
	return {
		xp = 0,
		coins = 0,
		patients = 0,
		cured = 0,
		shifts = 0,
		codex = {},
		owned = {},
		room = {},
		settings = {},
	}
end

-- Not NaN, not infinite, not negative.
local function isAmount(value: any): boolean
	return type(value) == "number" and value >= 0 and value < math.huge
end

local function each(value: any, kind: string, use: (string, any) -> ())
	for key, item in if type(value) == "table" then value else {} do
		if type(key) == "string" and type(item) == kind then
			use(key, item)
		end
	end
end

-- Puts everything from `source` into `target`: amounts add up, the case book keeps the
-- best result, and choices are replaced.
local function merge(target: any, source: any)
	if type(source) ~= "table" then
		return
	end
	for _, field in FIELDS do
		if isAmount(source[field]) then
			target[field] += source[field]
		end
	end
	each(source.codex, "number", function(id, percent)
		if isAmount(percent) then
			target.codex[id] = math.max(target.codex[id] or 0, percent)
		end
	end)
	each(source.owned, "boolean", function(id)
		target.owned[id] = true
	end)
	each(source.room, "string", function(slot, item)
		target.room[slot] = item
	end)
	each(source.settings, "number", function(name, value)
		target.settings[name] = value
	end)
end

local function save(userId: number, change: (any) -> (), onSaved: ((saved: any) -> ())?)
	Store.update(store, userId, function(old: any)
		local total: any = empty()
		merge(total, old)
		change(total)
		total.version = SCHEMA_VERSION
		return total
	end, onSaved)
end

local function profileOf(userId: number): Profile
	local profile = profiles[userId] or early[userId]
	if not profile then
		profile = empty()
		early[userId] = profile
	end
	return profile
end

local function saveEarly(userId: number)
	local gains = early[userId]
	if gains then
		early[userId] = nil
		save(userId, function(total)
			merge(total, gains)
		end)
	end
end

local function flush(userId: number)
	local choices = unsaved[userId]
	if choices then
		unsaved[userId] = nil
		save(userId, function(total)
			merge(total, choices)
		end)
	end
end

function ProfileService.start()
	store = Store.open(ClinicConfig.dataStore)
end

-- Waits for the saved progress. False when the player left before it came.
function ProfileService.load(userId: number, onFailure: () -> ()): boolean
	local visit = {}
	loading[userId] = visit
	local ok, saved = Store.load(store, userId, function()
		return loading[userId] == visit
	end, onFailure)
	if not ok then
		return false
	end
	local total = empty()
	merge(total, saved)
	-- What happened while the saved progress was loading comes on top of it.
	merge(total, early[userId])
	for slot, item in total.room do
		if item ~= "" and not total.owned[item] then
			total.room[slot] = nil -- a purchase that did not go through
		end
	end
	profiles[userId] = total
	saveEarly(userId)
	return true
end

function ProfileService.isLoaded(userId: number): boolean
	return profiles[userId] ~= nil
end

function ProfileService.get(userId: number): Profile
	return profiles[userId] or early[userId] or empty()
end

-- `gains` holds amounts, and maybe `codex` with percentages.
function ProfileService.earn(userId: number, gains: { [string]: any })
	merge(profileOf(userId), gains)
	if profiles[userId] then
		save(userId, function(total)
			merge(total, gains)
		end)
	end
end

-- Buys a decoration once. False when there are not enough coins. The stored coins have the
-- last word: `onRefused` runs when another server has spent them in the meantime.
function ProfileService.buy(userId: number, item: string, price: number, onRefused: () -> ()): boolean
	local profile = profiles[userId]
	if not profile then
		return false
	elseif profile.owned[item] then
		return true
	elseif profile.coins < price then
		return false
	end
	profile.coins -= price
	profile.owned[item] = true
	save(userId, function(total)
		if not total.owned[item] and total.coins >= price then
			total.coins -= price
			total.owned[item] = true
		end
	end, function(saved)
		if type(saved) == "table" and not saved.owned[item] and profiles[userId] == profile then
			profile.coins = saved.coins
			profile.owned[item] = nil
			onRefused()
		end
	end)
	return true
end

-- Remembers a choice, and saves it a few seconds later together with other choices.
function ProfileService.choose(userId: number, group: "room" | "settings", key: string, value: any)
	(profileOf(userId) :: any)[group][key] = value
	local choices = unsaved[userId]
	if not choices then
		choices = { room = {}, settings = {} }
		unsaved[userId] = choices
		task.delay(SAVE_AFTER, flush, userId)
	end
	(choices :: any)[group][key] = value
end

-- When the player leaves.
function ProfileService.forget(userId: number)
	flush(userId)
	saveEarly(userId)
	profiles[userId] = nil
	loading[userId] = nil
end

-- When the server closes.
function ProfileService.flushAll()
	for userId in table.clone(unsaved) do
		flush(userId)
	end
	for userId in table.clone(early) do
		saveEarly(userId)
	end
end

return ProfileService
