--!strict
-- The pieces the building is made of: walls with real openings, windows, door frames,
-- lamps, floor borders, wall pictures, seats and plants. Frames look along -Z into the
-- room they belong to.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Layout = require(Shared.Body.Layout)
local AssetLoader = require(script.Parent.AssetLoader)
local LightingRig = require(script.Parent.LightingRig)

-- An opening in a wall: a door when `bottom` is 0, otherwise a window.
export type Hole = { x: number, width: number, bottom: number, top: number }

local HEIGHT = Layout.room.Y
local WALL = 0.6
local RAIL = 3.2

local colors = Build.colors
local Material = Enum.Material
local DECOR: Build.PartOptions = { collide = false }

local v = Vector3.new
local at = CFrame.new

local Architecture = {}

Architecture.wallThickness = WALL
Architecture.doorHeight = 8.4
Architecture.window = { x = -6, width = 7, bottom = 5, top = 9 } :: Hole

local function glow(parent: Instance, name: string, size: Vector3, frame: CFrame, color: Color3): Part
	return Build.part(parent, name, size, frame, color, { collide = false, material = Material.Neon })
end
Architecture.glow = glow

-- A piece of wall. Where it stands on the floor it gets a bumper rail and a skirting board.
local function block(parent: Instance, frame: CFrame, x: number, width: number, bottom: number, top: number)
	if width < 0.05 or top - bottom < 0.05 then
		return
	end
	local middle = frame * at(x, (bottom + top) / 2, 0)
	Build.part(
		parent,
		"Wall",
		v(width, top - bottom, WALL),
		middle,
		colors.wall,
		{ material = Material.Plaster }
	)
	if bottom == 0 and top > RAIL then
		Build.part(parent, "Rail", v(width, 0.35, WALL + 0.16), frame * at(x, RAIL, 0), colors.trim, DECOR)
		local skirting = frame * at(x, 0.25, 0)
		Build.part(parent, "Skirting", v(width, 0.5, WALL + 0.12), skirting, colors.steel, DECOR)
	end
end

-- A wall along the frame's X axis, with openings from left to right and a cornice on top.
-- `bottom` and `top` are for the upper walls of the atrium.
function Architecture.wall(
	parent: Instance,
	frame: CFrame,
	length: number,
	holes: { Hole }?,
	bottom: number?,
	top: number?
)
	local low, high = bottom or 0, top or HEIGHT
	local from = -length / 2
	for _, hole in holes or {} do
		local left, right = hole.x - hole.width / 2, hole.x + hole.width / 2
		block(parent, frame, (from + left) / 2, left - from, low, high)
		block(parent, frame, hole.x, hole.width, low, hole.bottom)
		block(parent, frame, hole.x, hole.width, hole.top, high)
		from = right
	end
	block(parent, frame, (from + length / 2) / 2, length / 2 - from, low, high)
	local cornice = frame * at(0, high - 0.16, 0)
	Build.part(parent, "Cornice", v(length, 0.32, WALL + 0.24), cornice, colors.paper, DECOR)
end

-- A flat column against a wall, with a metal foot. The frame's -Z is its front.
function Architecture.pilaster(parent: Instance, frame: CFrame, height: number)
	local function piece(name: string, size: Vector3, y: number, color: Color3)
		Build.part(parent, name, size, frame * at(0, y, 0), color, DECOR)
	end
	piece("Pilaster", v(1.1, height, WALL + 0.5), height / 2, colors.paper)
	piece("PilasterFoot", v(1.3, 0.7, WALL + 0.66), 0.35, colors.steel)
end

-- Fills a wide opening with panes between thin metal bars. With `frostedTop`, a frosted band at the height of
-- a patient on the couch keeps them private, and the clear glass above it shows who is
-- in the room.
function Architecture.glazing(parent: Instance, wall: CFrame, hole: Hole, frostedTop: number?)
	local function pane(name: string, bottom: number, top: number, transparency: number)
		local place = wall * at(hole.x, (bottom + top) / 2, 0)
		local glass = Build.part(parent, name, v(hole.width, top - bottom, 0.12), place, colors.glass)
		glass.Transparency = transparency
		glass.CastShadow = false
	end
	local bars = { hole.bottom, hole.top }
	if frostedTop then
		pane("FrostedGlass", hole.bottom, frostedTop, 0.25)
		table.insert(bars, frostedTop)
	end
	pane("ClearGlass", frostedTop or hole.bottom, hole.top, 0.8)
	local high = hole.top - hole.bottom
	local count = math.max(1, math.round(hole.width / 4))
	for index = 0, count do
		local bar = wall * at(hole.x + (index / count - 0.5) * hole.width, hole.bottom + high / 2, 0)
		Build.part(parent, "Mullion", v(0.16, high, 0.3), bar, colors.steel, DECOR)
	end
	for _, y in bars do
		local bar = wall * at(hole.x, y, 0)
		Build.part(parent, "Mullion", v(hole.width + 0.16, 0.16, 0.34), bar, colors.steel, DECOR)
	end
end

-- A lowered edge along a ceiling, with a thin line of light on its inner side.
function Architecture.soffit(parent: Instance, frame: CFrame, length: number, light: Color3, height: number)
	local drop, wide = 0.7, 1.6
	local place = frame * at(0, height - drop / 2, -wide / 2)
	Build.part(parent, "Soffit", v(length, drop, wide), place, colors.paper, DECOR)
	glow(parent, "Cove", v(length, 0.1, 0.08), frame * at(0, height - 0.2, -wide - 0.05), light)
end

-- Oak slats over a wall: one panel, because the slats are in its picture.
function Architecture.slatPanel(parent: Instance, frame: CFrame, size: Vector2)
	local panel = frame * at(0, size.Y / 2, -0.08)
	Build.part(parent, "SlatPanel", v(size.X, size.Y, 0.16), panel, colors.slats, DECOR)
	for _, y in { 0.15, size.Y } do
		local edge = frame * at(0, y, -0.1)
		Build.part(parent, "SlatEdge", v(size.X + 0.2, 0.3, 0.24), edge, colors.wood, DECOR)
	end
end

-- Glass, frame, sill and a half-open blind for a window opening.
function Architecture.window3d(parent: Instance, wall: CFrame, hole: Hole)
	local width, high = hole.width, hole.top - hole.bottom
	local frame = wall * at(hole.x, (hole.bottom + hole.top) / 2, 0)
	local pane = Build.part(parent, "Window", v(width, high, 0.12), frame, colors.glass)
	pane.Transparency = 0.72
	pane.CastShadow = false
	for _, side in { -1, 1 } do
		local x, y = side * width / 2, side * high / 2
		Build.part(
			parent,
			"WindowFrame",
			v(0.24, high + 0.24, WALL + 0.2),
			frame * at(x, 0, 0),
			colors.paper,
			DECOR
		)
		Build.part(
			parent,
			"WindowFrame",
			v(width, 0.24, WALL + 0.2),
			frame * at(0, y, 0),
			colors.paper,
			DECOR
		)
	end
	Build.part(parent, "WindowBar", v(0.14, high, 0.2), frame, colors.paper, DECOR)
	local sill = frame * at(0, -high / 2 - 0.05, -0.5)
	Build.part(parent, "WindowSill", v(width + 0.7, 0.16, 0.8), sill, colors.stone, DECOR)
	local blind = frame * at(0, high / 2 - 0.45, -0.24)
	Build.part(parent, "Blind", v(width - 0.3, 0.9, 0.08), blind, colors.linen, DECOR)
end

-- Posts, a header with a line of light and a glass panel over the door of a room.
function Architecture.doorway(parent: Instance, frame: CFrame, width: number, accent: Color3)
	local high = Architecture.doorHeight
	for _, side in { 1, -1 } do
		Build.part(
			parent,
			"DoorPost",
			v(0.32, high, WALL + 0.36),
			frame * at(side * width / 2, high / 2, 0),
			colors.frame,
			DECOR
		)
	end
	Build.part(
		parent,
		"DoorHeader",
		v(width + 0.32, 0.3, WALL + 0.36),
		frame * at(0, high, 0),
		colors.frame,
		DECOR
	)
	Build.part(parent, "DoorBeam", v(width, 0.14, WALL), frame * at(0, 7.3, 0), colors.frame, DECOR)
	local transom =
		Build.part(parent, "Transom", v(width - 0.3, 0.9, 0.1), frame * at(0, 7.8, 0), colors.glass, DECOR)
	transom.Transparency = 0.6
	glow(parent, "DoorGlow", v(width, 0.1, 0.08), frame * at(0, high + 0.24, -WALL / 2 - 0.1), accent)
	Build.part(parent, "Doorway", v(width, 0.06, 2.4), frame * at(0, 0.03, 0), accent, DECOR)
end

function Architecture.ceilingLight(
	parent: Instance,
	frame: CFrame,
	zone: string,
	shadows: boolean?,
	height: number?
)
	local ceiling = height or HEIGHT
	local tray = frame * at(0, ceiling - 0.08, 0)
	Build.part(parent, "LightTray", v(4.5, 0.16, 2.5), tray, colors.steel, DECOR)
	local settings = LightingRig.zones[zone]
	local panel = glow(parent, "CeilingLight", v(4, 0.1, 2), frame * at(0, ceiling - 0.2, 0), settings.color)
	LightingRig.lamp(panel, settings, shadows)
end

-- A coloured line on the floor along the walls of a room.
function Architecture.floorBorder(parent: Instance, frame: CFrame, size: Vector2, color: Color3)
	local x, z = size.X / 2 - 0.9, size.Y / 2 - 0.9
	for _, side in { 1, -1 } do
		Build.part(
			parent,
			"FloorBorder",
			v(x * 2 + 0.3, 0.03, 0.3),
			frame * at(0, 0.015, side * z),
			color,
			DECOR
		)
		Build.part(
			parent,
			"FloorBorder",
			v(0.3, 0.03, z * 2 - 0.3),
			frame * at(side * x, 0.015, 0),
			color,
			DECOR
		)
	end
end

local function builtPlant(parent: Model, frame: CFrame)
	Build.column(parent, "Pot", 1.6, 1.4, frame * at(0, 0.7, 0), colors.stone)
	Build.column(parent, "PotRim", 1.8, 0.2, frame * at(0, 1.42, 0), colors.stone)
	Build.column(parent, "Stem", 0.22, 1.4, frame * at(0, 2, 0), colors.bark)
	for index, offset in { v(0, 3.3, 0), v(0.55, 2.6, 0.3), v(-0.55, 2.7, -0.2), v(0.1, 2.5, -0.6) } do
		Build.part(
			parent,
			"Leaves",
			Vector3.one * (1.9 - index * 0.17),
			frame * at(offset),
			colors.leaf,
			{ shape = Enum.PartType.Ball, collide = false }
		)
	end
end

function Architecture.plant(parent: Instance, x: number, z: number)
	AssetLoader.place(parent, "Plant", at(x, 0, z), builtPlant)
end

-- A trunk that leans a little, and a crown of long leaves that bend down.
local function builtPalm(parent: Model, frame: CFrame)
	local top = frame
	for index = 0, 2 do
		top = frame * at(index * index * 0.25, 2 + index * 3.9, 0) * CFrame.Angles(0, 0, math.rad(-index * 5))
		Build.column(parent, "Trunk", 1 - index * 0.15, 4.2, top, colors.bark)
	end
	for index = 1, 6 do
		local turn = top * at(0, 2, 0) * CFrame.Angles(0, math.rad(index * 60), 0)
		local inner = turn * CFrame.Angles(math.rad(18), 0, 0) * at(0, 0, -1.6)
		local outer = inner * at(0, 0, -1.6) * CFrame.Angles(math.rad(-46), 0, 0) * at(0, 0, -1.6)
		Build.part(parent, "Leaf", v(1.4, 0.12, 3.4), inner, colors.leaf, DECOR)
		Build.part(parent, "Leaf", v(1, 0.12, 3.4), outer, colors.leaf, DECOR)
	end
end

function Architecture.palm(parent: Instance, x: number, z: number, turn: number)
	AssetLoader.place(parent, "PalmTree", at(x, -0.45, z) * CFrame.Angles(0, math.rad(turn), 0), builtPalm)
end

-- Seats side by side on a metal beam, with arm rests at the ends.
local function builtBench(parent: Model, frame: CFrame, length: number)
	local count = math.max(2, math.round(length / 2.2))
	local width = length / count
	for index = 1, count do
		local x = (index - (count + 1) / 2) * width
		Build.part(parent, "Seat", v(width - 0.12, 0.3, 1.8), frame * at(x, 1.3, 0), colors.mattress)
		local back = frame * at(x, 2.45, 0.85) * CFrame.Angles(math.rad(6), 0, 0)
		Build.part(parent, "Back", v(width - 0.12, 1.6, 0.25), back, colors.mattress)
	end
	Build.part(parent, "BenchBeam", v(length, 0.16, 0.4), frame * at(0, 1.06, 0), colors.steel, DECOR)
	for _, side in { 1, -1 } do
		local x = side * (length / 2 - 0.6)
		Build.part(parent, "Leg", v(0.2, 1, 1.4), frame * at(x, 0.5, 0), colors.steel)
		local arm = frame * at(side * (length / 2 + 0.06), 2, 0)
		Build.part(parent, "ArmRest", v(0.16, 0.14, 1.5), arm, colors.dark, DECOR)
		Build.part(parent, "ArmPost", v(0.12, 0.8, 0.12), arm * at(0, -0.4, -0.5), colors.steel, DECOR)
	end
end

function Architecture.bench(parent: Instance, frame: CFrame, length: number)
	AssetLoader.place(parent, "WaitingBench", frame, function(model, place)
		builtBench(model, place, length)
	end, v(length + 0.3, 3.4, 2.4))
end

local function builtCooler(parent: Model, frame: CFrame)
	Build.part(parent, "CoolerBody", v(1.3, 3, 1.2), frame * at(0, 1.5, 0), colors.paper)
	Build.column(parent, "CoolerBottle", 1.1, 1.5, frame * at(0, 3.75, 0), colors.glass).Transparency = 0.35
	Build.part(parent, "CoolerTap", v(0.7, 0.24, 0.2), frame * at(0, 2.3, -0.66), colors.blue)
end

function Architecture.waterCooler(parent: Instance, frame: CFrame)
	AssetLoader.place(parent, "WaterCooler", frame, builtCooler)
end

-- A framed picture with lines of text on a wall. The first line is its heading.
function Architecture.picture(
	parent: Instance,
	frame: CFrame,
	size: Vector2,
	color: Color3,
	lines: { string }
)
	Build.part(parent, "PictureFrame", v(size.X + 0.3, size.Y + 0.3, 0.1), frame, colors.frame, DECOR)
	local sheet =
		Build.part(parent, "Picture", v(size.X, size.Y, 0.08), frame * at(0, 0, -0.06), color, DECOR)
	Build.sign(sheet, lines, Build.ink(color))
end

-- The clients keep the time on it right.
function Architecture.clock(parent: Instance, frame: CFrame)
	Build.part(parent, "ClockCase", v(3, 1.4, 0.24), frame, colors.dark, DECOR)
	local face =
		Build.part(parent, "WallClock", v(2.7, 1.1, 0.06), frame * at(0, 0, -0.13), colors.night, DECOR)
	Build.sign(face, { "10:45" }, colors.screen)
end

-- The frame around a wide opening out of the atrium, in the colour of what lies behind it.
function Architecture.portal(parent: Instance, frame: CFrame, hole: Hole, color: Color3, lines: { string })
	local depth = WALL + 0.5
	for _, side in { 1, -1 } do
		local x = hole.x + side * (hole.width / 2 + 0.3)
		Build.part(
			parent,
			"PortalPost",
			v(0.8, hole.top, depth),
			frame * at(x, hole.top / 2, 0),
			colors.wood,
			DECOR
		)
	end
	local beam = frame * at(hole.x, hole.top + 0.35, 0)
	Build.part(parent, "PortalBeam", v(hole.width + 1.4, 0.8, depth), beam, colors.wood, DECOR)
	glow(parent, "PortalGlow", v(hole.width, 0.1, 0.1), frame * at(hole.x, hole.top - 0.1, -depth / 2), color)
	Build.part(parent, "Threshold", v(hole.width, 0.06, 1.6), frame * at(hole.x, 0.035, 0), color, DECOR)
	local sign = frame * at(hole.x, hole.top + 1.85, -WALL / 2 - 0.14)
	local plate = Build.part(parent, "PortalSign", v(math.max(hole.width, 11), 2, 0.2), sign, color, DECOR)
	Build.sign(plate, lines, Build.ink(color))
end

-- The hospital's own cross, in teal on white. The red one is protected by law.
function Architecture.cross(parent: Instance, frame: CFrame, size: number)
	Build.part(parent, "CrossPlate", v(size, size, 0.2), frame, colors.paper, DECOR)
	local face = frame * at(0, 0, -0.14)
	glow(parent, "Cross", v(size * 0.72, size * 0.24, 0.1), face, colors.teal)
	glow(parent, "Cross", v(size * 0.24, size * 0.72, 0.1), face, colors.teal)
end

return Architecture
