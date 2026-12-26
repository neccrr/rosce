--!strict
-- Plays every sound, through one SoundGroup for each volume switch in the settings.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Sounds = require(ReplicatedStorage.Shared.UI.Sounds)

local AudioController = {}

local groups: { [string]: SoundGroup } = {}
local ready: { [string]: Sound } = {} -- one for each short sound, made when first needed

for _, entry in Sounds.groups do
	local group = Instance.new("SoundGroup")
	group.Name = entry.id
	group.Volume = entry.volume
	group.Parent = SoundService
	groups[entry.id] = group
end

local function make(name: string, parent: Instance): Sound?
	local entry = Sounds.sounds[name]
	assert(entry, `Unknown sound "{name}"`)
	if entry.id == "" then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = entry.id
	sound.Volume = entry.volume
	sound.PlaybackSpeed = entry.speed or 1
	sound.SoundGroup = groups[entry.group]
	sound.Parent = parent
	return sound
end

function AudioController.play(name: string)
	local sound = ready[name] or make(name, SoundService)
	if sound then
		ready[name] = sound
		sound:Play()
	end
end

-- A sound that goes on until it is destroyed. In a part it is heard from there.
function AudioController.loop(name: string, parent: Instance?): Sound?
	local sound = make(name, parent or SoundService)
	if sound then
		sound.Looped = true
		sound.RollOffMinDistance = 6
		sound.RollOffMaxDistance = 45
		sound:Play()
	end
	return sound
end

function AudioController.volume(group: string): number
	return groups[group].Volume
end

function AudioController.setVolume(group: string, volume: number)
	groups[group].Volume = volume
end

function AudioController.start()
	AudioController.loop("music")
	AudioController.loop("hall")
end

return AudioController
