--!strict
-- Plays every sound, through the groups UI, SFX and Ambience inside one Master group.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Sounds = require(ReplicatedStorage.Shared.UI.Sounds)

export type Options = {
	at: Instance?, -- heard from this part
	pitch: number?, -- 1 as written
}

local VARIATION = 0.05 -- so that a repeated sound never feels robotic
local STREAK_STEPS = 10
local LOAD_SECONDS = 4
local NEAR, FAR = 8, 55 -- studs
-- Roblox has renamed its built-in files before, so each one is tried in every format.
local ENDINGS = { ".mp3", ".wav", ".ogg" }

local AudioController = {}

local random = Random.new()
local volumes: { [string]: number } = {}
local endings: { [string]: number } = {} -- the format that is being used for a built-in file
local ready: { [string]: { Sound } } = {} -- the notes of each sound, made when first needed

local master = Instance.new("SoundGroup")
master.Name = "Master"
master.Parent = SoundService
local buses: { [string]: SoundGroup } = {}
for name in Sounds.buses do
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Parent = master
	buses[name] = group
end

local function pathOf(id: string): string
	if string.find(id, "://", 1, true) then
		return id
	end
	return `rbxasset://sounds/{id}{ENDINGS[endings[id] or 1]}`
end

-- A built-in sound that has not loaded after a while is tried in the next format.
local function keepTrying(sound: Sound, id: string)
	if string.find(id, "://", 1, true) then
		return
	end
	task.delay(LOAD_SECONDS, function()
		local index = endings[id] or 1
		if sound.Parent == nil or sound.IsLoaded then
			return
		elseif sound.SoundId ~= pathOf(id) then
			sound.SoundId = pathOf(id) -- another sound has already found out
		elseif index < #ENDINGS then
			endings[id] = index + 1
			sound.SoundId = pathOf(id)
			keepTrying(sound, id)
		end
	end)
end

local function make(name: string, parent: Instance): { Sound }
	local entry = Sounds.sounds[name]
	assert(entry, `Unknown sound "{name}"`)
	local notes = {}
	for index, note in entry.notes do
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = pathOf(note.id)
		sound.Volume = note.volume
		sound.PlaybackSpeed = note.speed or 1
		sound.Looped = entry.looped == true
		sound.RollOffMinDistance = NEAR
		sound.RollOffMaxDistance = FAR
		sound.SoundGroup = buses[entry.bus]
		sound.Parent = parent
		keepTrying(sound, note.id)
		notes[index] = sound
	end
	return notes
end

function AudioController.play(name: string, options: Options?)
	local settings: Options = options or {}
	local place = settings.at
	local key = if place then `{name}@{place.Name}` else name
	local known = ready[key]
	local notes: { Sound } = if known and known[1].Parent then known else make(name, place or SoundService)
	ready[key] = notes
	-- One pitch for all notes, so that they stay in tune with each other.
	local pitch = (settings.pitch or 1) * random:NextNumber(1 - VARIATION, 1 + VARIATION)
	for index, note in Sounds.sounds[name].notes do
		local sound = notes[index]
		sound.PlaybackSpeed = (note.speed or 1) * pitch
		if note.after then
			task.delay(note.after, function()
				if sound.Parent then
					sound:Play()
				end
			end)
		else
			sound:Play()
		end
	end
end

-- Each patient in a row that went well sounds half a tone higher.
function AudioController.streak(count: number)
	AudioController.play("streak", { pitch = 2 ^ (math.clamp(count - 1, 0, STREAK_STEPS) / 12) })
end

-- A sound that goes on until it is destroyed. In a part it is heard from there.
function AudioController.loop(name: string, parent: Instance?): Sound
	local sound = make(name, parent or SoundService)[1]
	sound:Play()
	return sound
end

function AudioController.volume(group: string): number
	return volumes[group]
end

function AudioController.setVolume(group: string, volume: number)
	volumes[group] = volume
	if group == "master" then
		master.Volume = volume
	end
	for bus, switch in Sounds.buses do
		if switch == group then
			buses[bus].Volume = volume
		end
	end
end

function AudioController.start()
	AudioController.loop("music")
end

for _, group in Sounds.groups do
	AudioController.setVolume(group.id, group.volume)
end

return AudioController
