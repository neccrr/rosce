--!strict
-- Every sound in the game. Put your own asset ids here, as "rbxassetid://123". An empty
-- id is silent. A sound must be shared with the experience, or Roblox will not play it.

export type Sound = { id: string, volume: number, group: string, speed: number? }

local sounds: { [string]: Sound } = {
	-- Short sounds that come with Roblox itself.
	click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.35, group = "effects" },
	open = { id = "rbxasset://sounds/switch.wav", volume = 0.3, group = "effects" },
	good = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.45, group = "effects" },
	coins = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.4, group = "effects", speed = 1.5 },
	bad = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.4, group = "effects", speed = 0.6 },
	flash = { id = "rbxasset://sounds/flashbulb.wav", volume = 0.5, group = "effects" },
	steps = {
		id = "rbxasset://sounds/action_footsteps_plastic.mp3",
		volume = 0.25,
		group = "ambience",
		speed = 1.4,
	},

	-- "Relaxed Scene" from the Creator Store.
	music = { id = "rbxassetid://1848354536", volume = 0.25, group = "music" },
	-- A quiet hospital hum. Empty until you choose one.
	hall = { id = "", volume = 0.2, group = "ambience" },
}

return {
	sounds = sounds,
	-- The volume switches in the settings, with the volume for new players.
	groups = {
		{ id = "music", volume = 0.5 },
		{ id = "effects", volume = 0.75 },
		{ id = "ambience", volume = 0.5 },
	},
}
