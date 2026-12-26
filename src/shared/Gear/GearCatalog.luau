--!strict
-- What the hospital adds to a player's own avatar: a lab coat, a name badge and
-- protective equipment. Every piece is measured from the body part it sits on, so it
-- fits tall, small, wide, R15 and R6 avatars. Nothing on the avatar itself is changed.
--
-- A modelled version can replace any of these: put an Accessory with the same name, such
-- as "N95" or "Coat", in ReplicatedStorage/Assets/Gear. See GearService.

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
	round: boolean?, -- an egg shape that fills the piece's size
	clear: number?,
	-- R6 has one long part where R15 has two or three, so some pieces differ there.
	r6Scale: Vector3?,
	r6At: Vector3?,
	badge: boolean?, -- shows the player's name and rank
}

local WHITE = Color3.fromRGB(250, 251, 252)
local SEAM = Color3.fromRGB(222, 229, 238)
local TEAL = Color3.fromRGB(13, 148, 136)
local BLUE = Color3.fromRGB(120, 180, 215)
local NITRILE = Color3.fromRGB(96, 150, 220)
local CUFF = Color3.fromRGB(124, 172, 232)
local FILTER = Color3.fromRGB(244, 246, 248)
local METAL = Color3.fromRGB(176, 186, 198)
local STRAP = Color3.fromRGB(236, 206, 120)
local GLASS = Color3.fromRGB(205, 232, 244)

local v = Vector3.new

-- A band around the head made of narrow flat panels, so it follows the curve of the
-- face. Angles are in degrees from the front, positive towards the wearer's right.
type Band = {
	radius: number,
	from: number,
	to: number,
	count: number,
	y: number, -- share of half the head
	height: number, -- studs
	thick: number,
	tilt: number?,
	color: Color3,
	clear: number?,
}

local function band(shape: Band): { Piece }
	local pieces: { Piece } = {}
	local step = (shape.to - shape.from) / shape.count
	local width = 2 * shape.radius * math.tan(math.rad(step / 2))
	for index = 1, shape.count do
		local angle = shape.from + step * (index - 0.5)
		local across, forward = math.sin(math.rad(angle)), -math.cos(math.rad(angle))
		table.insert(pieces, {
			limb = "Head",
			r6 = "Head",
			scale = Vector3.zero,
			add = v(width + 0.01, shape.height, shape.thick),
			at = v(0, shape.y, 0),
			shift = v(across * shape.radius, 0, forward * shape.radius),
			turn = v(shape.tilt or 0, -angle, 0),
			color = shape.color,
			clear = shape.clear,
		})
	end
	return pieces
end

local function join(groups: { { Piece } }): { Piece }
	local all: { Piece } = {}
	for _, group in groups do
		table.move(group, 1, #group, #all + 1, all)
	end
	return all
end

local function sleeve(side: string): { Piece }
	return {
		{
			limb = side .. "UpperArm",
			r6 = `{side} Arm`,
			scale = v(1, 1, 1),
			add = v(0.08, 0.05, 0.08),
			shift = v(0, 0.02, 0),
			color = WHITE,
			r6Scale = v(1, 0.76, 1),
			r6At = v(0, 0.23, 0),
		},
		{
			limb = side .. "LowerArm",
			scale = v(1, 0.8, 1),
			add = v(0.07, 0, 0.07),
			at = v(0, 0.2, 0),
			color = WHITE,
		},
		-- The turned cuff.
		{
			limb = side .. "LowerArm",
			r6 = `{side} Arm`,
			scale = v(1, 0.1, 1),
			add = v(0.1, 0, 0.1),
			at = v(0, -0.56, 0),
			color = SEAM,
			r6Scale = v(1, 0.05, 1),
			r6At = v(0, -0.5, 0),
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
			add = v(0.02, 0.05, 0.12),
			at = v(sign * 0.67, 1, 0),
			color = WHITE,
		},
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.34, 1, 0),
			add = v(0.02, 0.03, 0.06),
			at = v(sign * 0.67, 0, -1),
			shift = v(0, 0, -0.03),
			color = WHITE,
		},
		-- The lapel and the collar above it.
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.11, 0.56, 0),
			add = v(0, 0, 0.05),
			at = v(sign * 0.41, 0.38, -1),
			shift = v(0, 0, -0.075),
			turn = v(0, 0, sign * -9),
			color = SEAM,
		},
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.06, 0, 0.7),
			add = v(0, 0.14, 0),
			at = v(sign * 0.36, 1, 0.1),
			shift = v(0, 0.06, 0),
			turn = v(0, 0, sign * -14),
			color = SEAM,
		},
		-- The skirt of the coat, with a pocket.
		{
			limb = "LowerTorso",
			r6 = "Torso",
			scale = v(0.34, 0, 0),
			add = v(0.03, 1.15, 0.06),
			at = v(sign * 0.69, 0, -1),
			shift = v(0, -0.34, -0.05),
			turn = v(4, 0, 0),
			color = WHITE,
			r6At = v(sign * 0.69, -1, -1),
		},
		{
			limb = "LowerTorso",
			r6 = "Torso",
			scale = v(0.2, 0, 0),
			add = v(0, 0.3, 0.03),
			at = v(sign * 0.7, 0, -1),
			shift = v(0, -0.22, -0.095),
			turn = v(4, 0, 0),
			color = SEAM,
			r6At = v(sign * 0.7, -1, -1),
		},
	}
end

local coat: { Piece } = join({
	{
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(1, 1, 0),
			add = v(0.05, 0.03, 0.06),
			at = v(0, 0, 1),
			shift = v(0, 0, 0.03),
			color = WHITE,
		},
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.42, 0, 0),
			add = v(0, 0.16, 0.06),
			at = v(0, 1, 0.8),
			shift = v(0, 0.06, 0),
			color = SEAM,
		},
		{
			limb = "LowerTorso",
			r6 = "Torso",
			scale = v(1, 0, 0),
			add = v(0.06, 1.15, 0.06),
			at = v(0, 0, 1),
			shift = v(0, -0.34, 0.05),
			turn = v(-4, 0, 0),
			color = WHITE,
			r6At = v(0, -1, 1),
		},
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = Vector3.zero,
			add = v(0.66, 0.3, 0.04),
			at = v(-0.66, 0.42, -1),
			shift = v(0, 0, -0.09),
			color = TEAL,
			badge = true,
		},
	},
	sleeve("Left"),
	sleeve("Right"),
	front(1),
	front(-1),
})

local function gloves(): { Piece }
	local pieces: { Piece } = {}
	for _, side in { "Left", "Right" } do
		table.insert(pieces, {
			limb = side .. "Hand",
			r6 = `{side} Arm`,
			scale = v(1, 1, 1),
			add = v(0.05, 0.05, 0.05),
			color = NITRILE,
			r6Scale = v(1, 0.2, 1),
			r6At = v(0, -0.81, 0),
		})
		-- The rolled cuff over the end of the sleeve.
		table.insert(pieces, {
			limb = side .. "LowerArm",
			r6 = `{side} Arm`,
			scale = v(1, 0.16, 1),
			add = v(0.13, 0, 0.13),
			at = v(0, -0.82, 0),
			color = CUFF,
			r6Scale = v(1, 0.05, 1),
			r6At = v(0, -0.57, 0),
		})
	end
	return pieces
end

-- An egg-shaped piece on the front of the face. `y` is a share of half the head.
local function cup(size: Vector3, y: number, back: number, color: Color3): Piece
	return {
		limb = "Head",
		r6 = "Head",
		scale = Vector3.zero,
		add = size,
		at = v(0, y, -1),
		shift = v(0, 0, back),
		color = color,
		round = true,
	}
end

local items: { [string]: { Piece } } = {
	-- The hospital's own equipment.
	N95 = join({
		{
			-- The cup, its chin part and its nose bridge run into one another.
			cup(v(0.62, 0.46, 0.4), -0.4, 0.03, FILTER),
			cup(v(0.5, 0.3, 0.34), -0.62, 0.06, FILTER),
			cup(v(0.34, 0.34, 0.32), -0.16, 0.05, FILTER),
			-- The raised seam and the metal nose clip.
			cup(v(0.6, 0.035, 0.42), -0.42, 0.03, SEAM),
			{
				limb = "Head",
				r6 = "Head",
				scale = Vector3.zero,
				add = v(0.24, 0.035, 0.03),
				at = v(0, -0.02, -1),
				shift = v(0, 0, -0.085),
				turn = v(-32, 0, 0),
				color = METAL,
			},
		},
		-- Two thin straps from the edge of the cup around the back of the head.
		band({
			radius = 0.62,
			from = 34,
			to = 326,
			count = 14,
			y = -0.02,
			height = 0.045,
			thick = 0.025,
			color = STRAP,
		}),
		band({
			radius = 0.61,
			from = 34,
			to = 326,
			count = 14,
			y = -0.5,
			height = 0.045,
			thick = 0.025,
			color = STRAP,
		}),
	}),
	FaceShield = join({
		-- A clear visor that curves around the face, clear of the mask below it.
		band({
			radius = 0.9,
			from = -72,
			to = 72,
			count = 9,
			y = -0.12,
			height = 1.06,
			thick = 0.02,
			color = GLASS,
			clear = 0.72,
		}),
		-- Its rim, the foam band on the forehead and the strap behind.
		band({
			radius = 0.9,
			from = -72,
			to = 72,
			count = 9,
			y = 0.76,
			height = 0.05,
			thick = 0.04,
			color = BLUE,
		}),
		band({
			radius = 0.74,
			from = -78,
			to = 78,
			count = 9,
			y = 0.72,
			height = 0.14,
			thick = 0.24,
			color = BLUE,
		}),
		band({
			radius = 0.65,
			from = 78,
			to = 282,
			count = 9,
			y = 0.62,
			height = 0.09,
			thick = 0.03,
			color = TEAL,
		}),
	}),
	Gloves = gloves(),

	-- Extra equipment of the OSCE stations.
	Mask = join({
		band({
			radius = 0.66,
			from = -48,
			to = 48,
			count = 7,
			y = -0.4,
			height = 0.44,
			thick = 0.03,
			color = BLUE,
		}),
		band({
			radius = 0.62,
			from = 48,
			to = 90,
			count = 3,
			y = -0.2,
			height = 0.035,
			thick = 0.02,
			color = WHITE,
		}),
		band({
			radius = 0.62,
			from = -90,
			to = -48,
			count = 3,
			y = -0.2,
			height = 0.035,
			thick = 0.02,
			color = WHITE,
		}),
	}),
	Goggles = join({
		band({
			radius = 0.7,
			from = -52,
			to = 52,
			count = 7,
			y = 0.18,
			height = 0.32,
			thick = 0.03,
			color = GLASS,
			clear = 0.45,
		}),
		band({
			radius = 0.63,
			from = 52,
			to = 308,
			count = 11,
			y = 0.18,
			height = 0.07,
			thick = 0.03,
			color = Color3.fromRGB(80, 110, 130),
		}),
	}),
	Headcap = {
		{
			limb = "Head",
			r6 = "Head",
			scale = v(1, 0.8, 1),
			r6Scale = v(0.6, 0.8, 1),
			add = v(0.16, 0.1, 0.2),
			at = v(0, 0.62, 0.1),
			color = BLUE,
			round = true,
		},
	},
	Apron = {
		{
			limb = "UpperTorso",
			r6 = "Torso",
			scale = v(0.94, 1, 0),
			add = v(0, 0.9, 0.04),
			at = v(0, 0, -1),
			shift = v(0, -0.45, -0.15),
			color = Color3.fromRGB(86, 150, 190),
		},
	},
}

return { coat = coat, items = items }
