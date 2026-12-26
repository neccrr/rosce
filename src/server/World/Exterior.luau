--!strict
-- The world outside, as seen through the windows: the canopy over the entrance, the
-- courtyard, the road with the ambulance, palms, flower beds and low walls. Players do
-- not come here, so nothing needs to be solid.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Architecture = require(script.Parent.Architecture)
local AssetLoader = require(script.Parent.AssetLoader)
local Build = require(Shared.Body.Build)
local Layout = require(Shared.Body.Layout)

local colors = Build.colors
local DECOR: Build.PartOptions = { collide = false }

local v = Vector3.new
local at = CFrame.new

local WEST, EAST, NORTH, SOUTH = -176, 138, -108, 92
local GROUND = -0.45
local ROAD_FROM, ROAD_TO = 47, 63

local PALMS = {
	-- The courtyard and the road
	{ -44, 38 },
	{ -57, 40 },
	{ -30, 72 },
	{ -52, 71 },
	{ -4, 71 },
	{ 22, 70 },
	-- Behind the exam rooms and the OSCE rooms
	{ -76, 42 },
	{ -103, 41 },
	{ -130, 43 },
	{ 20, 41 },
	{ 50, 42 },
	{ 84, 41 },
	{ -78, -45 },
	{ -108, -44 },
	{ -134, -46 },
	{ 22, -45 },
	{ 54, -44 },
	{ 88, -46 },
	-- At the end of each wing
	{ -154, 6 },
	{ 116, -6 },
	{ -40, -86 },
	{ -22, -85 },
}

local Exterior = {}

local function ground(
	root: Instance,
	name: string,
	x: number,
	z: number,
	size: Vector2,
	y: number,
	color: Color3
)
	Build.part(root, name, v(size.X, 1, size.Y), at(x, y - 0.5, z), color, DECOR)
end

local function builtAmbulance(parent: Model, frame: CFrame)
	local function piece(name: string, size: Vector3, place: CFrame, color: Color3): Part
		return Build.part(parent, name, size, frame * place, color, DECOR)
	end
	piece("Box", v(7, 6, 12), at(0, 4.6, 3), colors.paper)
	piece("Cab", v(6.8, 3.4, 5.6), at(0, 3.3, -5.4), colors.paper)
	piece("CabTop", v(6.4, 2.2, 3.4), at(0, 5.9, -4.4), colors.paper)
	piece("Windscreen", v(5.8, 2.2, 0.2), at(0, 5.7, -6.3) * CFrame.Angles(math.rad(20), 0, 0), colors.night)
	piece("Bumper", v(7, 0.8, 0.6), at(0, 1.4, -8.4), colors.dark)
	for _, x in { -1, 1 } do
		piece("Lamp", v(1.2, 0.6, 0.12), at(x * 2.5, 2.9, -8.24), colors.light)
		piece("CabWindow", v(0.1, 1.6, 2.2), at(x * 3.24, 5.8, -4.2), colors.night)
		piece("Stripe", v(0.1, 0.9, 12), at(x * 3.54, 3.6, 3), colors.coral)
		piece("CabStripe", v(0.1, 0.9, 5.6), at(x * 3.44, 3.6, -5.4), colors.coral)
		local side = at(x * 3.56, 0, 0) * CFrame.Angles(0, math.rad(-x * 90), 0)
		local name = piece("Name", v(7, 1.5, 0.08), side * at(x * 4.6, 5.6, 0), colors.paper)
		Build.sign(name, { "AMBULANS" }, colors.coral)
		Architecture.cross(parent, frame * side * at(x * -1.4, 5.8, 0.06), 1.8)
		piece("Beacon", v(1.6, 0.5, 0.8), at(x * 1.6, 7.3, -4), if x == 1 then colors.coral else colors.blue)
		for _, z in { -5.2, 5.4 } do
			local wheel = at(x * 3.2, 1.1, z)
			Build.part(
				parent,
				"Wheel",
				v(0.8, 2.2, 2.2),
				frame * wheel,
				colors.night,
				{ shape = Enum.PartType.Cylinder, collide = false }
			)
		end
	end
end

-- The roof over the path, between the pharmacy and the emergency bay, with the
-- hospital's name over the road.
local function canopy(root: Instance)
	local door = Layout.entranceDoor
	local depth = 24.6
	local middle = door + v(0, 11, depth / 2 + 0.4)
	Build.part(root, "Canopy", v(11.4, 0.9, depth), at(middle), colors.paper, DECOR)
	local under = at(middle - v(0, 0.5, 0))
	Build.part(root, "CanopyCeiling", v(11, 0.1, depth - 0.6), under, colors.slats, DECOR)
	for _, x in { -5, 5 } do
		Build.column(root, "CanopyColumn", 0.8, 11, at(door + v(x, 5.5, depth - 1)), colors.steel)
		local light = at(middle + v(x * 0.8, -0.58, 0))
		Architecture.glow(root, "CanopyLight", v(0.2, 0.06, depth - 2), light, colors.light)
	end
	-- Read from outside, so its front points away from the building.
	local front = at(door + v(0, 13, depth + 0.7)) * CFrame.Angles(0, math.pi, 0)
	local sign = Build.part(root, "CanopySign", v(15, 2.6, 0.4), front, colors.trim, DECOR)
	Build.sign(sign, { "RS SIMULASI MEDIS" }, colors.paper)
	Architecture.cross(root, front * at(9.3, 0, 0), 2.8)
end

-- A bed of green along a wall, under the windows.
local function bed(root: Instance, x: number, z: number, size: Vector2)
	Build.part(root, "BedEdge", v(size.X, 1, size.Y), at(x, 0, z), colors.stone, DECOR)
	Build.part(root, "BedGreen", v(size.X - 0.5, 1.4, size.Y - 0.5), at(x, 0.7, z), colors.leaf, DECOR)
end

function Exterior.build(root: Instance)
	local width, depth = EAST - WEST, SOUTH - NORTH
	local x, z = (EAST + WEST) / 2, (NORTH + SOUTH) / 2
	ground(root, "Lawn", x, z, Vector2.new(width, depth), GROUND, colors.lawn)
	local road = (ROAD_FROM + ROAD_TO) / 2
	ground(root, "Road", x, road, Vector2.new(width, ROAD_TO - ROAD_FROM), GROUND + 0.1, colors.asphalt)
	for _, edge in { ROAD_FROM, ROAD_TO } do
		ground(root, "Kerb", x, edge, Vector2.new(width, 0.7), GROUND + 0.3, colors.stone)
	end
	for index = 0, 11 do
		local dash = WEST + 14 + index * 26
		if math.abs(dash - Layout.entranceDoor.X) > 10 then
			ground(root, "RoadLine", dash, road + 4, Vector2.new(9, 0.4), GROUND + 0.13, colors.paper)
		end
	end
	-- The path from the road to the entrance, with a crossing.
	local door = Layout.entranceDoor
	ground(
		root,
		"Path",
		door.X,
		(door.Z + ROAD_FROM) / 2,
		Vector2.new(12, ROAD_FROM - door.Z),
		-0.02,
		colors.stone
	)
	for index = -2, 2 do
		ground(
			root,
			"Crossing",
			door.X + index * 2.4,
			road,
			Vector2.new(1.2, 14),
			GROUND + 0.14,
			colors.paper
		)
	end
	canopy(root)

	-- The ambulance waits in front of the emergency doors.
	local bay = Layout.emergency
	local front = bay.middle.Z + bay.half.Y
	ground(
		root,
		"Apron",
		bay.middle.X,
		(front + ROAD_FROM) / 2,
		Vector2.new(14, ROAD_FROM - front + 1),
		-0.02,
		colors.asphalt
	)
	local parked = at(bay.middle.X, GROUND + 0.1, ROAD_FROM + 5) * CFrame.Angles(0, math.rad(90), 0)
	AssetLoader.place(root, "Ambulance", parked, builtAmbulance)
	local over = at(bay.middle.X, 10.6, front + 0.45) * CFrame.Angles(0, math.pi, 0)
	local sign = Build.part(root, "EmergencySign", v(12, 2, 0.3), over, colors.coral, DECOR)
	Build.sign(sign, { "IGD 24 JAM", "EMERGENCY" }, Build.ink(colors.coral))

	-- A low wall around the courtyard, and beds under the windows.
	Build.part(root, "LowWall", v(24, 2.2, 0.8), at(-52, 0.6, 45), colors.wall, DECOR)
	Build.part(root, "LowWallTop", v(24.4, 0.3, 1.2), at(-52, 1.8, 45), colors.stone, DECOR)
	for _, wing in { Layout.wings.Osce, Layout.wings.Poli } do
		local length = Layout.wingLength(wing)
		local middle = wing.frame * v(length / 2, 0, 0)
		local out = wing.half + Layout.room.Z + 2
		for _, side in { 1, -1 } do
			bed(root, middle.X, side * out, Vector2.new(length - 2, 2.4))
		end
	end
	for index, palm in PALMS do
		Architecture.palm(root, palm[1], palm[2], index * 67)
	end

	-- Hedges close the view.
	for _, edge in
		{
			{ v(width, 4, 3), v(x, 1.4, NORTH + 2) },
			{ v(width, 4, 3), v(x, 1.4, SOUTH - 2) },
			{ v(3, 4, depth), v(WEST + 2, 1.4, z) },
			{ v(3, 4, depth), v(EAST - 2, 1.4, z) },
		}
	do
		Build.part(root, "Hedge", edge[1], at(edge[2]), colors.leaf, DECOR)
	end
end

return Exterior
