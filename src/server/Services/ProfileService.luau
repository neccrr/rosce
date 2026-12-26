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
	settings: { [string]: number }, -- volumes from 0 to 1
}

type Choices = { room: { [string]: string }, settings: { [string]: number } }

local FIELDS = { "xp", "coins", "patients", "cured", "shifts" }
local SCHEMA_VERSION = 2 -- version 1 had only FIELDS, and is read as it is
local SAVE_AFTER = 4 -- seconds, so that clicking through choices is one save

local ProfileService = {}

local store: Store.Store = { store = nil }
local profiles: { [number]: Profile } = {}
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

local function save(userId: number, change: (any) -> ())
	Store.update(store, userId, function(old: any)
		local total: any = empty()
		merge(total, old)
		change(total)
		total.version = SCHEMA_VERSION
		return total
	end)
end

local function profileOf(userId: number): Profile
	local profile = profiles[userId] or empty()
	profiles[userId] = profile
	return profile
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

function ProfileService.load(userId: number)
	local saved = Store.load(store, userId)
	-- What happened while the saved progress was loading comes on top of it.
	local total = empty()
	merge(total, saved)
	merge(total, profiles[userId])
	profiles[userId] = total
end

function ProfileService.get(userId: number): Profile
	return profiles[userId] or empty()
end

-- `gains` holds amounts, and maybe `codex` with percentages.
function ProfileService.earn(userId: number, gains: { [string]: any })
	merge(profileOf(userId), gains)
	save(userId, function(total)
		merge(total, gains)
	end)
end

-- Buys a decoration once. False when there are not enough coins.
function ProfileService.buy(userId: number, item: string, price: number): boolean
	local profile = profileOf(userId)
	if profile.owned[item] then
		return true
	elseif profile.coins < price then
		return false
	end
	profile.coins -= price
	profile.owned[item] = true
	save(userId, function(total)
		if not total.owned[item] then
			total.coins = math.max(0, total.coins - price)
			total.owned[item] = true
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
	profiles[userId] = nil
end

return ProfileService
