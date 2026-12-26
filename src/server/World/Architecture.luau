--!strict
-- The pieces the building is made of: walls with real openings, windows, door frames,
-- lamps, floor borders, wall pictures, seats and plants. Frames look along -Z into the
-- room they belong to.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Layout = require(Shared.Body.Layout)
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

-- A piece of wall. Where it stands on the floor it gets a rail and a skirting board.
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

-- A wall along the frame's X axis, with openings from left to right.
function Architecture.wall(parent: Instance, frame: CFrame, length: number, holes: { Hole }?)
	local from = -length / 2
	for _, hole in holes or {} do
		local left, right = hole.x - hole.width / 2, hole.x + hole.width / 2
		block(parent, frame, (from + left) / 2, left - from, 0, HEIGHT)
		block(parent, frame, hole.x, hole.width, 0, hole.bottom)
		block(parent, frame, hole.x, hole.width, hole.top, HEIGHT)
		from = right
	end
	block(parent, frame, (from + length / 2) / 2, length / 2 - from, 0, HEIGHT)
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

function Architecture.ceilingLight(parent: Instance, frame: CFrame, zone: string, shadows: boolean?)
	local tray = frame * at(0, HEIGHT - 0.08, 0)
	Build.part(parent, "LightTray", v(4.5, 0.16, 2.5), tray, colors.steel, DECOR)
	local settings = LightingRig.zones[zone]
	local panel = glow(parent, "CeilingLight", v(4, 0.1, 2), frame * at(0, HEIGHT - 0.2, 0), settings.color)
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

function Architecture.plant(parent: Instance, x: number, z: number)
	local frame = at(x, 0, z)
	Build.column(parent, "Pot", 1.6, 1.4, frame * at(0, 0.7, 0), colors.stone)
	Build.column(parent, "PotRim", 1.8, 0.2, frame * at(0, 1.42, 0), colors.stone)
	Build.column(parent, "Stem", 0.22, 1.4, frame * at(0, 2, 0), colors.wood)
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

-- Seats side by side on a metal beam, with arm rests at the ends.
function Architecture.bench(parent: Instance, frame: CFrame, length: number)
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
	Build.sign(sheet, lines, colors.paper)
end

-- The clients keep the time on it right.
function Architecture.clock(parent: Instance, frame: CFrame)
	Build.part(parent, "ClockCase", v(3, 1.4, 0.24), frame, colors.dark, DECOR)
	local face =
		Build.part(parent, "WallClock", v(2.7, 1.1, 0.06), frame * at(0, 0, -0.13), colors.night, DECOR)
	Build.sign(face, { "10:45" }, colors.screen)
end

-- Grass, a path to the entrance, hedges and trees, seen through the windows.
function Architecture.garden(parent: Instance, frame: CFrame, size: Vector2, door: Vector3)
	Build.part(parent, "Lawn", v(size.X, 1, size.Y), frame * at(0, -0.95, 0), colors.lawn)
	local path = at(door.X, -0.5, door.Z + 21)
	Build.part(parent, "Path", v(11, 1, 42), path, colors.stone)
	local function tree(x: number, z: number, scale: number)
		local foot = frame * at(x, -0.45, z)
		Build.column(parent, "Trunk", 0.9 * scale, 6 * scale, foot * at(0, 3 * scale, 0), colors.bark)
		for _, offset in { v(0, 7.4, 0), v(1.7, 6.2, 0.6), v(-1.5, 6.4, -0.7) } do
			Build.part(
				parent,
				"Crown",
				Vector3.one * 4.6 * scale,
				foot * at(offset * scale),
				colors.leaf,
				{ shape = Enum.PartType.Ball, collide = false }
			)
		end
	end
	local half = size / 2
	for index = 0, math.floor(size.X / 26) - 1 do
		local x = -half.X + 13 + index * 26
		local scale = 1 + (index % 3) * 0.18
		for _, side in { 1, -1 } do
			-- None stands in the way to the entrance.
			if side == -1 or math.abs(frame.X + x - door.X) > 9 then
				tree(x + side * 4, side * (half.Y - 9), scale)
			end
		end
	end
	for _, side in { 1, -1 } do
		local edge = frame * at(0, 1, side * (half.Y - 2))
		Build.part(parent, "Hedge", v(size.X, 3.4, 2), edge, colors.leaf, DECOR)
	end
end

return Architecture
