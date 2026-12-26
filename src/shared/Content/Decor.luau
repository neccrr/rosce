--!strict
-- Decorations for a player's own exam room. Each one is a list of plain parts, placed
-- from the frame of its slot. Add an item here and it is in the shop.

local ClinicLayout = require(script.Parent.Parent.Clinic.ClinicLayout)
local Types = require(script.Parent.Parent.Types)

export type Piece = {
	shape: "box" | "ball" | "column" | "disc", -- a disc faces the front, like a clock
	size: Vector3, -- for a column (diameter, height), and for a disc (diameter, thickness)
	at: Vector3,
	color: Color3,
	turn: number?, -- degrees around the vertical axis
	glow: boolean?,
	glass: boolean?,
	lines: { string }?, -- text on the front
	ink: Color3?,
}
export type Item = { id: string, name: Types.Text, price: number, pieces: { Piece } }
export type Slot = {
	id: string,
	icon: string,
	name: Types.Text,
	frame: CFrame, -- in the room
	eye: Vector3, -- where the picture in the shop is taken from
	look: Vector3,
	items: { Item },
}

local v = Vector3.new
local hex = Color3.fromHex

local TEAL, MINT, WHITE = hex("0F766E"), hex("CDEBE5"), hex("FFFFFF")
local WOOD, DARKWOOD = hex("BE966E"), hex("8A6544")
local LEAF, DARK, STEEL = hex("4A8C5C"), hex("283644"), hex("B0BAC2")
local SKY, SUN, CORAL = hex("38BDF8"), hex("FBBF24"), hex("F28B75")

local function box(size: Vector3, at: Vector3, color: Color3, turn: number?): Piece
	return { shape = "box", size = size, at = at, color = color, turn = turn }
end
local function ball(size: number, at: Vector3, color: Color3): Piece
	return { shape = "ball", size = Vector3.one * size, at = at, color = color }
end
local function column(diameter: number, height: number, at: Vector3, color: Color3): Piece
	return { shape = "column", size = v(diameter, height), at = at, color = color }
end
local function disc(diameter: number, at: Vector3, color: Color3): Piece
	return { shape = "disc", size = v(diameter, 0.04), at = at, color = color }
end
local function sign(size: Vector3, at: Vector3, color: Color3, lines: { string }, ink: Color3): Piece
	return { shape = "box", size = size, at = at, color = color, lines = lines, ink = ink }
end

-- The back wall above the rail, around the window.
local WALL = v(24.8, 8.2, 0.04)
local WALL_MIDDLE = v(0, 7.7, 0)

-- A strip of that wall, `width` wide, with a gap where the window is.
local GAP = { left = -9.8, right = -2.2, bottom = 4.6, top = 9.2 }
local function strip(x: number, width: number, z: number, color: Color3): { Piece }
	local pieces = {}
	local low, high = WALL_MIDDLE.Y - WALL.Y / 2, WALL_MIDDLE.Y + WALL.Y / 2
	local function add(from: number, to: number, bottom: number, top: number)
		if to - from > 0.02 then
			local size = v(to - from, top - bottom, 0.04)
			table.insert(pieces, box(size, v((from + to) / 2, (bottom + top) / 2, z), color))
		end
	end
	local from, to = x - width / 2, x + width / 2
	local left, right = math.clamp(GAP.left, from, to), math.clamp(GAP.right, from, to)
	add(from, left, low, high)
	add(right, to, low, high)
	add(left, right, low, GAP.bottom)
	add(left, right, GAP.top, high)
	return pieces
end

local function paint(color: Color3, extra: { Piece }): { Piece }
	local pieces = strip(0, WALL.X, 0, color)
	return table.move(extra, 1, #extra, #pieces + 1, pieces)
end

local function slats(): { Piece }
	local pieces = strip(0, WALL.X, 0, DARKWOOD)
	for index = 0, 15 do
		local slat = strip(-11.6 + index * 1.55, 1.2, -0.03, WOOD)
		table.move(slat, 1, #slat, #pieces + 1, pieces)
	end
	return pieces
end

local function herringbone(): { Piece }
	local pieces = {}
	for row = 0, 4 do
		for column_ = 0, 4 do
			local color = if (row + column_) % 2 == 0 then WOOD else DARKWOOD
			table.insert(pieces, box(v(2, 0.05, 1.2), v(-4 + column_ * 2, 0, -2.4 + row * 1.2), color))
		end
	end
	return pieces
end

local function skyline(): { Piece }
	local pieces =
		{ box(v(5, 3, 0.12), v(0, 0, 0), DARK), box(v(4.7, 2.7, 0.06), v(0, 0, -0.05), hex("FDE3C8")) }
	for index, height in { 0.9, 1.5, 1.1, 1.9, 1.3, 0.8 } do
		local x = -2 + (index - 1) * 0.76
		table.insert(pieces, box(v(0.66, height, 0.04), v(x, -1.35 + height / 2, -0.1), TEAL))
	end
	table.insert(pieces, disc(0.8, v(1.4, 0.8, -0.09), CORAL))
	return pieces
end

local function skeleton(): { Piece }
	local bone = hex("F1ECDD")
	local pieces = {
		column(1.8, 0.2, v(0, 0.1, 0), DARK),
		column(0.14, 5.6, v(0, 2.9, 0.3), STEEL),
		ball(1, v(0, 5.7, 0), bone),
		ball(0.24, v(-0.2, 5.75, -0.42), DARK),
		ball(0.24, v(0.2, 5.75, -0.42), DARK),
		box(v(0.5, 0.24, 0.5), v(0, 5.2, -0.1), bone),
		box(v(0.2, 2, 0.2), v(0, 4.1, 0), bone),
		box(v(1.1, 0.4, 0.5), v(0, 3, 0), bone),
	}
	for index = 0, 3 do
		table.insert(pieces, box(v(1.5 - index * 0.1, 0.14, 0.6), v(0, 4.75 - index * 0.32, -0.05), bone))
	end
	for _, x in { -1, 1 } do
		table.insert(pieces, box(v(0.16, 2.3, 0.16), v(x * 0.9, 3.7, 0), bone))
		table.insert(pieces, box(v(0.2, 2.4, 0.2), v(x * 0.35, 1.6, 0), bone))
	end
	return pieces
end

local slots: { Slot } = {
	{
		id = "wall",
		icon = "paint",
		name = { ID = "Dinding", EN = "Wall" },
		frame = CFrame.new(0, 0, 11.67),
		eye = v(0, 7.4, -46),
		look = WALL_MIDDLE,
		items = {
			{
				id = "wall_mint",
				name = { ID = "Hijau mint", EN = "Mint" },
				price = 60,
				pieces = paint(MINT, { box(v(24.8, 0.5, 0.05), v(0, 3.9, 0), TEAL) }),
			},
			{
				id = "wall_clouds",
				name = { ID = "Langit berawan", EN = "Cloudy sky" },
				price = 160,
				pieces = paint(hex("BFE6FB"), {
					disc(1.6, v(8.4, 9.4, -0.03), WHITE),
					disc(2.2, v(9.6, 9.6, -0.03), WHITE),
					disc(1.6, v(10.8, 9.4, -0.03), WHITE),
					disc(1.4, v(-0.6, 10, -0.03), WHITE),
					disc(2, v(0.6, 10.2, -0.03), WHITE),
					disc(1.4, v(1.7, 10, -0.03), WHITE),
					disc(1.4, v(6.5, 6, -0.03), WHITE),
					disc(1.8, v(7.5, 6.2, -0.03), WHITE),
				}),
			},
			{
				id = "wall_rainbow",
				name = { ID = "Pojok anak", EN = "Children's corner" },
				price = 220,
				pieces = paint(hex("FFF6DF"), {
					disc(7, v(8, 6.4, -0.02), CORAL),
					disc(5.8, v(8, 6.4, -0.04), SUN),
					disc(4.6, v(8, 6.4, -0.06), LEAF),
					disc(3.4, v(8, 6.4, -0.08), SKY),
					disc(2.2, v(8, 6.4, -0.1), hex("FFF6DF")),
				}),
			},
			{
				id = "wall_wood",
				name = { ID = "Panel kayu", EN = "Wood panels" },
				price = 380,
				pieces = slats(),
			},
		},
	},
	{
		id = "floor",
		icon = "grid",
		name = { ID = "Karpet", EN = "Rug" },
		frame = CFrame.new(0, 0.05, -4),
		eye = v(8, 14.5, -14.5),
		look = v(0, 0, 0),
		items = {
			{
				id = "rug_teal",
				name = { ID = "Karpet hijau", EN = "Teal rug" },
				price = 50,
				pieces = {
					box(v(10, 0.04, 6), v(0, 0, 0), TEAL),
					box(v(9.2, 0.06, 5.2), v(0, 0, 0), MINT),
					box(v(8.4, 0.08, 4.4), v(0, 0, 0), TEAL),
				},
			},
			{
				id = "rug_round",
				name = { ID = "Karpet bundar", EN = "Round rug" },
				price = 90,
				pieces = {
					column(7.4, 0.04, v(0, 0, 0), CORAL),
					column(5.6, 0.06, v(0, 0, 0), hex("FDE3C8")),
					column(3.2, 0.08, v(0, 0, 0), CORAL),
				},
			},
			{
				id = "rug_road",
				name = { ID = "Karpet jalan raya", EN = "Road rug" },
				price = 150,
				pieces = {
					box(v(10, 0.04, 6), v(0, 0, 0), LEAF),
					box(v(10, 0.06, 1.6), v(0, 0, -1), DARK),
					box(v(1.6, 0.06, 6), v(-2, 0, 0), DARK),
					box(v(1, 0.08, 0.14), v(0.6, 0, -1), WHITE),
					box(v(1, 0.08, 0.14), v(2.6, 0, -1), WHITE),
					box(v(2, 0.08, 1.4), v(2.4, 0, 1.6), SUN),
				},
			},
			{
				id = "rug_wood",
				name = { ID = "Parket kayu", EN = "Wood parquet" },
				price = 260,
				pieces = herringbone(),
			},
		},
	},
	{
		id = "corner",
		icon = "leaf",
		name = { ID = "Sudut", EN = "Corner" },
		frame = CFrame.new(-10.6, 0, 9.8) * CFrame.Angles(0, math.rad(-30), 0),
		eye = v(3, 5, -10),
		look = v(0, 2.7, 0),
		items = {
			{
				id = "corner_plant",
				name = { ID = "Monstera", EN = "Monstera" },
				price = 70,
				pieces = {
					column(1.7, 1.6, v(0, 0.8, 0), WHITE),
					column(0.3, 2.4, v(0, 2.6, 0), DARKWOOD),
					ball(2, v(0, 4.2, 0), LEAF),
					ball(1.6, v(0.9, 3.4, -0.4), hex("5FA872")),
					ball(1.5, v(-0.9, 3.5, 0), hex("3F7A4F")),
				},
			},
			{
				id = "corner_coffee",
				name = { ID = "Pojok kopi", EN = "Coffee corner" },
				price = 240,
				pieces = {
					box(v(3, 3, 1.6), v(0, 1.5, 0), WOOD),
					box(v(3.2, 0.16, 1.8), v(0, 3.08, 0), WHITE),
					box(v(1.2, 1.5, 1), v(-0.7, 3.9, 0.1), DARK),
					box(v(0.7, 0.5, 0.2), v(-0.7, 3.8, -0.5), STEEL),
					column(0.4, 0.45, v(0.4, 3.38, -0.3), CORAL),
					column(0.4, 0.45, v(1, 3.38, -0.1), TEAL),
				},
			},
			{
				id = "corner_skeleton",
				name = { ID = "Model rangka", EN = "Skeleton model" },
				price = 420,
				pieces = skeleton(),
			},
			{
				id = "corner_fish",
				name = { ID = "Akuarium", EN = "Fish tank" },
				price = 600,
				pieces = {
					box(v(3.4, 2.4, 1.8), v(0, 1.2, 0), DARKWOOD),
					box(v(3.2, 0.3, 1.6), v(0, 2.55, 0), hex("E8D3A8")),
					column(0.2, 1.2, v(-1.1, 3.2, 0.3), LEAF),
					column(0.2, 0.9, v(-0.8, 3.1, 0.4), LEAF),
					ball(0.45, v(0.2, 3.6, -0.2), CORAL),
					ball(0.4, v(1, 3.2, 0.1), SUN),
					{
						shape = "box",
						size = v(3.3, 2.1, 1.7),
						at = v(0, 3.45, 0),
						color = SKY,
						glass = true,
					},
					box(v(3.4, 0.2, 1.8), v(0, 4.6, 0), DARK),
				},
			},
		},
	},
	{
		id = "picture",
		icon = "picture",
		name = { ID = "Gambar", EN = "Picture" },
		frame = CFrame.new(-12.6, 6.8, -3) * CFrame.Angles(0, math.rad(-90), 0),
		eye = v(0, 0, -11.5),
		look = v(0, 0, 0),
		items = {
			{
				id = "picture_clock",
				name = { ID = "Jam dinding", EN = "Wall clock" },
				price = 50,
				pieces = {
					disc(2.8, v(0, 0, -0.02), DARK),
					disc(2.5, v(0, 0, -0.06), WHITE),
					box(v(0.14, 0.9, 0.04), v(0, 0.4, -0.12), DARK),
					box(v(0.7, 0.12, 0.04), v(-0.32, 0, -0.12), CORAL),
				},
			},
			{
				id = "picture_oath",
				name = { ID = "Sumpah Dokter", EN = "Physician's oath" },
				price = 120,
				pieces = {
					box(v(4, 3, 0.12), v(0, 0, 0), DARKWOOD),
					sign(
						v(3.6, 2.6, 0.08),
						v(0, 0, -0.06),
						hex("FFFBEF"),
						{ "Sumpah Dokter", "Kesehatan penderita", "akan saya utamakan" },
						DARK
					),
				},
			},
			{
				id = "picture_city",
				name = { ID = "Kota saat senja", EN = "City at dusk" },
				price = 180,
				pieces = skyline(),
			},
			{
				id = "picture_eyes",
				name = { ID = "Kartu Snellen", EN = "Eye chart" },
				price = 90,
				pieces = {
					box(v(2.6, 3.8, 0.1), v(0, 0, 0), STEEL),
					sign(v(2.4, 3.6, 0.08), v(0, 0, -0.05), WHITE, { "E", "F P", "T O Z", "L P E D" }, DARK),
				},
			},
		},
	},
	{
		id = "desk",
		icon = "lamp",
		name = { ID = "Meja", EN = "Desk" },
		frame = ClinicLayout.desk * CFrame.new(-2.3, 2.6, 0.6),
		eye = v(1.6, 1.9, -4),
		look = v(0, 0.55, 0),
		items = {
			{
				id = "desk_cactus",
				name = { ID = "Kaktus mini", EN = "Little cactus" },
				price = 40,
				pieces = {
					column(0.6, 0.5, v(0, 0.25, 0), CORAL),
					column(0.36, 0.8, v(0, 0.85, 0), LEAF),
					ball(0.36, v(0, 1.25, 0), LEAF),
					ball(0.2, v(0, 1.45, 0), CORAL),
				},
			},
			{
				id = "desk_lamp",
				name = { ID = "Lampu meja", EN = "Desk lamp" },
				price = 80,
				pieces = {
					column(0.7, 0.12, v(0, 0.06, 0), TEAL),
					column(0.1, 1.2, v(0, 0.7, 0), STEEL),
					column(0.8, 0.45, v(0, 1.4, 0), TEAL),
					{ shape = "ball", size = Vector3.one * 0.4, at = v(0, 1.2, 0), color = SUN, glow = true },
				},
			},
			{
				id = "desk_bear",
				name = { ID = "Beruang dokter", EN = "Doctor bear" },
				price = 130,
				pieces = {
					ball(0.8, v(0, 0.4, 0), DARKWOOD),
					ball(0.6, v(0, 1, 0), WOOD),
					ball(0.22, v(-0.25, 1.28, 0), DARKWOOD),
					ball(0.22, v(0.25, 1.28, 0), DARKWOOD),
					ball(0.24, v(0, 0.92, -0.24), hex("F1ECDD")),
					ball(0.09, v(-0.12, 1.08, -0.27), DARK),
					ball(0.09, v(0.12, 1.08, -0.27), DARK),
					box(v(0.34, 0.1, 0.06), v(0, 0.45, -0.4), CORAL),
					box(v(0.1, 0.34, 0.06), v(0, 0.45, -0.4), CORAL),
				},
			},
			{
				id = "desk_heart",
				name = { ID = "Lampu jantung", EN = "Heart light" },
				price = 200,
				pieces = {
					box(v(0.8, 0.2, 0.5), v(0, 0.1, 0), DARK),
					{
						shape = "ball",
						size = Vector3.one * 0.55,
						at = v(-0.2, 0.95, 0),
						color = CORAL,
						glow = true,
					},
					{
						shape = "ball",
						size = Vector3.one * 0.55,
						at = v(0.2, 0.95, 0),
						color = CORAL,
						glow = true,
					},
					{
						shape = "ball",
						size = Vector3.one * 0.6,
						at = v(0, 0.65, 0),
						color = CORAL,
						glow = true,
					},
				},
			},
		},
	},
}

local Decor = { slots = slots }

function Decor.slot(id: any): Slot?
	for _, slot in slots do
		if slot.id == id then
			return slot
		end
	end
	return nil
end

function Decor.item(slot: Slot, id: any): Item?
	for _, item in slot.items do
		if item.id == id then
			return item
		end
	end
	return nil
end

return Decor
