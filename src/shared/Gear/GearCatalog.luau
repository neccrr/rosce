--!strict
-- What the clinic adds to a player's own avatar: a lab coat, a name badge and
-- protective equipment. Every piece is measured from the body part it sits on, so it
-- fits tall, small, wide, R15 and R6 avatars. Nothing on the avatar itself is changed.

export type Piece = {
	limb: string, -- the R15 name
	r6: string?, -- the R6 name; nil leaves the piece out on R6
	-- Size and position as shares of the body part, plus a fixed amount in studs.
	scale: Vector3,
	add: Vector3?,
	at: Vector3?, -- share of half the body part, from its middle: (0, 0, -1) is its front
	shift: Vector3?, -- studs
	turn: Vector3?, -- degrees
	color: Color3,
	shape: Enum.PartType?,
	clear: number?,
	-- R6 has one long part where R15 has two or three, so some pieces differ there.
	r6Scale: Vector3?,
	r6At: Vector3?,
	badge: boolean?, -- shows the player's name and rank
}

local WHITE = Color3.fromRGB(250, 251, 252)
local SEAM = Color3.fromRGB(220, 228, 238)
local TEAL = Color3.fromRGB(13, 148, 136)
local BLUE = Color3.fromRGB(120, 180, 215)
local NITRILE = Color3.fromRGB(96, 150, 220)
local STRAP = Color3.fromRGB(235, 200, 90)
local GLASS = Color3.fromRGB(190, 225, 240)
local ROUND = Enum.PartType.Ball

local v = Vector3.new

local function sleeve(side: string): { Piece }
	local arm = side .. "UpperArm"
	return {
		{
			limb = arm,
			r6 = `{side} Arm`,
			scale = v(1, 1, 1),
			add = v(0.14, 0.08, 0.14),
			shift = v(0, 0.02, 0),
			color = WHITE,
			r6Scale = v(1, 0.78, 1),
			r6At = v(0, 0.22, 0),
		},
		{
			limb = side .. "LowerArm",
			scale = v(1, 0.8, 1),
			add = v(0.12, 0, 0.12),
			at = v(0, 0.2, 0),
			color = WHITE,
		},
	}
end

-- One front half, worn open. `sign` is 1 for the right side.
local function front(sign: number): { Piece }
	return {
		-- Over the shoulder, from front to back.
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.34, 0, 1),
			add = v(0.04, 0.08, 0.2),
			at = v(sign * 0.68, 1, 0),
			color = WHITE,
		},
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.34, 1, 0),
			add = v(0.04, 0.04, 0.1),
			at = v(sign * 0.68, 0, -1),
			shift = v(0, 0, -0.05),
			color = WHITE,
		},
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.1, 0.55, 0),
			add = v(0, 0, 0.08),
			at = v(sign * 0.4, 0.4, -1),
			shift = v(0, 0, -0.12),
			turn = v(0, 0, sign * -8),
			color = SEAM,
		},
		{
			limb = "LowerTorso",
			r6 = "Torso",
			scale = v(0.34, 0, 0),
			add = v(0.06, 1.3, 0.1),
			at = v(sign * 0.7, 0, -1),
			shift = v(0, -0.4, -0.08),
			color = WHITE,
			r6At = v(sign * 0.7, -1, -1),
		},
	}
end

local coat: { Piece } = {
	{
		limb = "UpperTorso",
		r6 = "Torso",
		scale = v(1, 1, 0),
		add = v(0.1, 0.04, 0.1),
		at = v(0, 0, 1),
		shift = v(0, 0, 0.05),
		color = WHITE,
	},
	{
		limb = "LowerTorso",
		r6 = "Torso",
		scale = v(1, 0, 0),
		add = v(0.12, 1.3, 0.1),
		at = v(0, 0, 1),
		shift = v(0, -0.4, 0.08),
		color = WHITE,
		r6At = v(0, -1, 1),
	},
	{
		limb = "UpperTorso",
		r6 = "Torso",
		scale = v(0, 0, 0),
		add = v(0.72, 0.34, 0.05),
		at = v(-0.66, 0.42, -1),
		shift = v(0, 0, -0.14),
		color = TEAL,
		badge = true,
	},
}
for _, group in { sleeve("Left"), sleeve("Right"), front(1), front(-1) } do
	table.move(group, 1, #group, #coat + 1, coat)
end

local function gloves(color: Color3): { Piece }
	local pieces: { Piece } = {}
	for _, side in { "Left", "Right" } do
		table.insert(pieces, {
			limb = side .. "Hand",
			r6 = `{side} Arm`,
			scale = v(1, 1, 1),
			add = v(0.1, 0.12, 0.1),
			color = color,
			r6Scale = v(1, 0.24, 1),
			r6At = v(0, -0.8, 0),
		})
	end
	return pieces
end

local items: { [string]: { Piece } } = {
	-- The clinic's own equipment.
	N95 = {
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 0, 0),
			add = v(0.66, 0.66, 0.66),
			at = v(0, -0.38, -1),
			shift = v(0, 0, 0.16),
			color = WHITE,
			shape = ROUND,
		},
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 0, 1),
			add = v(1.26, 0.06, 0.08),
			at = v(0, 0.1, 0),
			color = STRAP,
		},
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 0, 1),
			add = v(1.26, 0.06, 0.08),
			at = v(0, -0.4, 0),
			color = STRAP,
		},
	},
	FaceShield = {
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 1, 0),
			add = v(1.3, 0.2, 0.05),
			at = v(0, -0.05, -1),
			shift = v(0, 0, -0.32),
			color = GLASS,
			clear = 0.6,
		},
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 0, 0),
			add = v(1.34, 0.18, 0.36),
			at = v(0, 0.72, -1),
			shift = v(0, 0, -0.16),
			color = BLUE,
		},
	},
	Gloves = gloves(NITRILE),

	-- Extra equipment of the OSCE stations.
	Mask = {
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 0.42, 0),
			add = v(0.95, 0, 0.16),
			at = v(0, -0.38, -1),
			color = BLUE,
		},
	},
	Goggles = {
		{
			limb = "Head",
			r6 = "Head",
			scale = v(0, 0.3, 0),
			add = v(1.1, 0, 0.22),
			at = v(0, 0.2, -1),
			color = Color3.fromRGB(80, 110, 130),
			clear = 0.3,
		},
	},
	Headcap = {
		{
			limb = "Head",
			r6 = "Head",
			scale = v(1, 1, 1),
			r6Scale = v(0.6, 1, 1),
			add = v(0.35, 0.2, 0.35),
			at = v(0, 0.55, 0.1),
			color = BLUE,
			shape = ROUND,
		},
	},
	Apron = {
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(1, 1, 0),
			add = v(0.1, 0.9, 0.08),
			at = v(0, 0, -1),
			shift = v(0, -0.45, -0.2),
			color = Color3.fromRGB(86, 150, 190),
		},
	},
}

return { coat = coat, items = items }
