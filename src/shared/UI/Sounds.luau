--!strict
-- Every sound in the game. A sound is one or more notes, played together or one after
-- the other. Each note is a short sound that comes with Roblox itself, by its file name,
-- or your own asset as "rbxassetid://123". Your own sounds must be shared with the
-- experience, or Roblox will not play them.

export type Note = {
	id: string,
	volume: number,
	speed: number?, -- also the pitch
	after: number?, -- seconds after the sound starts
}
export type Sound = { bus: string, notes: { Note }, looped: boolean? }

local PING = "electronicpingshort"

local sounds: { [string]: Sound } = {
	-- Interface
	hover = { bus = "UI", notes = { { id = "clickfast", volume = 0.07, speed = 1.7 } } },
	click = { bus = "UI", notes = { { id = "clickfast", volume = 0.3 } } },
	tab = {
		bus = "UI",
		notes = {
			{ id = "switch", volume = 0.16, speed = 1.5 },
			{ id = "snap", volume = 0.1, speed = 1.8, after = 0.05 },
		},
	},
	open = {
		bus = "UI",
		notes = {
			{ id = "switch", volume = 0.22, speed = 1.1 },
			{ id = PING, volume = 0.07, speed = 0.8, after = 0.04 },
		},
	},
	close = { bus = "UI", notes = { { id = "switch", volume = 0.2, speed = 0.8 } } },
	bad = {
		bus = "UI",
		notes = { { id = "collide", volume = 0.25, speed = 0.7 }, { id = PING, volume = 0.16, speed = 0.5 } },
	},
	good = {
		bus = "UI",
		notes = { { id = PING, volume = 0.24 }, { id = PING, volume = 0.24, speed = 1.5, after = 0.1 } },
	},

	-- Rewards. The streak rises in pitch, see AudioController.streak.
	streak = {
		bus = "UI",
		notes = { { id = PING, volume = 0.26 }, { id = PING, volume = 0.26, speed = 1.26, after = 0.08 } },
	},
	coins = {
		bus = "UI",
		notes = {
			{ id = PING, volume = 0.16, speed = 2 },
			{ id = PING, volume = 0.14, speed = 2.5, after = 0.07 },
			{ id = PING, volume = 0.12, speed = 3, after = 0.14 },
		},
	},
	stamp = {
		bus = "UI",
		notes = {
			{ id = "collide", volume = 0.4, speed = 0.9 },
			{ id = "snap", volume = 0.2, speed = 0.7, after = 0.03 },
		},
	},
	fanfare = {
		bus = "UI",
		notes = {
			{ id = PING, volume = 0.26 },
			{ id = PING, volume = 0.26, speed = 1.26, after = 0.12 },
			{ id = PING, volume = 0.26, speed = 1.5, after = 0.24 },
			{ id = PING, volume = 0.34, speed = 2, after = 0.38 },
			{ id = "victory", volume = 0.3, after = 0.3 },
		},
	},

	-- The hospital
	paper = {
		bus = "SFX",
		notes = {
			{ id = "action_get_up", volume = 0.16, speed = 1.8 },
			{ id = "snap", volume = 0.06, speed = 2, after = 0.12 },
		},
	},
	gear = {
		bus = "SFX",
		notes = {
			{ id = "snap", volume = 0.35, speed = 1.1 },
			{ id = "clickfast", volume = 0.2, speed = 0.7, after = 0.07 },
		},
	},
	wash = {
		bus = "SFX",
		notes = {
			{ id = "impact_water", volume = 0.2, speed = 1.3 },
			{ id = "action_swim", volume = 0.2, speed = 1.4, after = 0.35 },
			{ id = "action_swim", volume = 0.16, speed = 1.6, after = 1 },
		},
	},
	xray = {
		bus = "SFX",
		notes = {
			{ id = "bass", volume = 0.25, speed = 0.7 },
			{ id = PING, volume = 0.22, speed = 1.9, after = 0.45 },
		},
	},
	flash = { bus = "SFX", notes = { { id = "flashbulb", volume = 0.45 } } },
	ecg = {
		bus = "SFX",
		notes = {
			{ id = PING, volume = 0.14, speed = 1.7 },
			{ id = PING, volume = 0.14, speed = 1.7, after = 0.75 },
			{ id = PING, volume = 0.14, speed = 1.7, after = 1.5 },
		},
	},
	door = {
		bus = "SFX",
		notes = {
			{ id = "SWITCH3", volume = 0.3, speed = 0.6 },
			{ id = "action_get_up", volume = 0.14, speed = 0.7, after = 0.05 },
			{ id = "collide", volume = 0.14, speed = 1.2, after = 0.5 },
		},
	},
	steps = {
		bus = "SFX",
		looped = true,
		notes = { { id = "action_footsteps_plastic", volume = 0.22, speed = 1.4 } },
	},

	-- Atmosphere
	announcement = {
		bus = "Ambience",
		notes = {
			{ id = PING, volume = 0.12, speed = 0.8 },
			{ id = PING, volume = 0.12, speed = 0.67, after = 0.45 },
			{ id = PING, volume = 0.12, speed = 0.53, after = 0.9 },
		},
	},
	-- "Relaxed Scene" from the Creator Store.
	music = { bus = "Ambience", looped = true, notes = { { id = "rbxassetid://1848354536", volume = 0.2 } } },
}

return {
	sounds = sounds,
	-- The volume sliders in the settings, with the volume for new players.
	groups = {
		{ id = "master", volume = 0.75 },
		{ id = "effects", volume = 0.75 },
		{ id = "ambience", volume = 0.5 },
	},
	-- Which slider each sound group listens to. All of them are inside "Master".
	buses = { UI = "effects", SFX = "effects", Ambience = "ambience" } :: { [string]: string },
}
