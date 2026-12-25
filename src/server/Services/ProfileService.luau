--!strict
-- Clinic progress: experience points, coins and how many patients were treated.
-- Amounts are only ever added to what is stored, so saves from two servers add up.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClinicConfig = require(ReplicatedStorage.Shared.Clinic.ClinicConfig)
local Store = require(script.Parent.Store)

export type Profile = { xp: number, coins: number, patients: number, cured: number, shifts: number }

local FIELDS = { "xp", "coins", "patients", "cured", "shifts" }
local SCHEMA_VERSION = 1

local ProfileService = {}

local store: Store.Store = { store = nil }
local profiles: { [number]: Profile } = {}

local function empty(): Profile
	return { xp = 0, coins = 0, patients = 0, cured = 0, shifts = 0 }
end

local function add(target: any, source: any)
	if type(source) ~= "table" then
		return
	end
	for _, field in FIELDS do
		local amount = source[field]
		-- Not NaN, not infinite, not negative.
		if type(amount) == "number" and amount >= 0 and amount < math.huge then
			target[field] += amount
		end
	end
end

function ProfileService.start()
	store = Store.open(ClinicConfig.dataStore)
end

function ProfileService.load(userId: number)
	local profile = profiles[userId] or empty()
	profiles[userId] = profile
	-- Adding keeps anything earned while the saved progress was still loading.
	add(profile, Store.load(store, userId))
end

function ProfileService.get(userId: number): Profile
	return profiles[userId] or empty()
end

function ProfileService.earn(userId: number, gains: { [string]: number })
	local profile = profiles[userId] or empty()
	profiles[userId] = profile
	add(profile, gains)
	Store.update(store, userId, function(old: any)
		local total: any = empty()
		add(total, old)
		add(total, gains)
		total.version = SCHEMA_VERSION
		return total
	end)
end

function ProfileService.forget(userId: number)
	profiles[userId] = nil
end

return ProfileService
