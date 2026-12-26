--!strict
-- The emergency bay (IGD): two places for a stretcher, a triage desk, and wide doors to
-- the ambulance outside.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Architecture = require(script.Parent.Architecture)
local AssetLoader = require(script.Parent.AssetLoader)
local Build = require(Shared.Body.Build)
local Layout = require(Shared.Body.Layout)

local WALL = Architecture.wallThickness
local HEIGHT = Layout.room.Y
local colors = Build.colors
local DECOR: Build.PartOptions = { collide = false }
local CRASH_DOOR: Architecture.Hole = { x = 0, width = 10, bottom = 0, top = 9 }

local v = Vector3.new
local at = CFrame.new

local Emergency = {}

-- The head of the stretcher is at the frame's +Z.
local function builtStretcher(parent: Model, frame: CFrame)
	Build.part(parent, "Mattress", v(3, 0.5, 7.2), frame * at(0, 2.6, 0), colors.mattress)
	Build.part(parent, "Sheet", v(3.04, 0.1, 4.6), frame * at(0, 2.88, -1), colors.sheet)
	Build.part(parent, "Pillow", v(2, 0.4, 1.2), frame * at(0, 3, 2.8), colors.paper)
	Build.part(parent, "Frame", v(2.6, 0.3, 6.8), frame * at(0, 2.2, 0), colors.steel)
	for _, x in { -1.6, 1.6 } do
		Build.part(parent, "SideRail", v(0.12, 0.8, 4), frame * at(x, 3.2, 0.6), colors.steel)
		for _, z in { -2.8, 2.8 } do
			Build.part(parent, "Leg", v(0.2, 1.7, 0.2), frame * at(x * 0.7, 1.2, z), colors.steel)
			Build.column(parent, "Wheel", 0.5, 0.2, frame * at(x * 0.7, 0.25, z), colors.dark)
		end
	end
end

-- One place: stretcher, wall panel with oxygen and suction, screen, drip and curtain.
local function place(root: Instance, frame: CFrame, number: number)
	AssetLoader.place(root, "Stretcher", frame * at(0, 0, -4.6), builtStretcher)
	local wall = frame * at(0, 0, -0.1)
	Build.part(root, "Headwall", v(6, 1.6, 0.24), wall * at(0, 5.2, 0), colors.wood, DECOR)
	for index, outlet in { { colors.paper, "O2" }, { colors.amber, "VAC" }, { colors.sky, "AIR" } } do
		local x = -2.1 + (index - 1) * 1.2
		local label = Build.part(
			root,
			"Outlet",
			v(0.9, 0.9, 0.14),
			wall * at(x, 5.2, -0.16),
			outlet[1] :: Color3,
			DECOR
		)
		Build.sign(label, { outlet[2] :: string }, Build.ink(outlet[1] :: Color3))
	end
	local screen = wall * at(2, 7.2, -0.4) * CFrame.Angles(math.rad(-10), 0, 0)
	Build.part(root, "VitalsCase", v(2.4, 1.8, 0.3), screen, colors.dark, DECOR)
	local face =
		Build.part(root, "VitalsFace", v(2.1, 1.5, 0.06), screen * at(0, 0, -0.17), colors.night, DECOR)
	Build.sign(face, { "HR 82", "SpO2 98%", "120/80" }, colors.screen)
	Build.part(root, "DripPole", v(0.12, 6.4, 0.12), frame * at(-2.8, 3.2, -1.4), colors.steel, DECOR)
	Build.part(root, "DripBag", v(0.6, 1, 0.2), frame * at(-2.8, 5.8, -1.65), colors.sheet, DECOR)
	local sign = Build.part(root, "BayNumber", v(1.4, 1.4, 0.12), wall * at(0, 8.8, 0), colors.coral, DECOR)
	Build.sign(sign, { `{number}` }, Build.ink(colors.coral))
end

function Emergency.build(root: Instance)
	local bay = Layout.emergency
	local x, z = bay.half.X, bay.half.Y
	local middle = at(bay.middle)
	local west = middle * at(-x, 0, 0) * CFrame.Angles(0, math.rad(-90), 0)
	local south = middle * at(0, 0, z)
	Architecture.wall(root, west, z * 2)
	Architecture.wall(root, south, x * 2, { CRASH_DOOR })
	-- The doors stay closed: the ambulance crew comes in here, and players stay inside.
	for _, side in { 1, -1 } do
		local door = south * at(side * 2.52, 0, 0)
		Build.part(root, "CrashDoor", v(5, 3.6, 0.3), door * at(0, 1.8, 0), colors.paper)
		Build.part(root, "CrashDoor", v(5, 0.8, 0.3), door * at(0, 8.6, 0), colors.paper)
		local glass = Build.part(root, "CrashDoorGlass", v(5, 4.6, 0.16), door * at(0, 5.9, 0), colors.glass)
		glass.Transparency = 0.7
		Build.part(root, "CrashBand", v(5, 0.5, 0.36), door * at(0, 3.2, 0), colors.coral, DECOR)
		Build.part(root, "CrashHandle", v(0.16, 1.6, 0.5), door * at(-side * 2, 4.4, 0), colors.steel, DECOR)
	end
	Architecture.floorBorder(root, middle, bay.half * 2, colors.coral)
	-- A red line under the ceiling and the clear way between the doors.
	for _, side in { -1, 1 } do
		local band = middle * at(side * (x - WALL / 2 - 0.08), 10.4, 0)
		Build.part(root, "RedBand", v(0.1, 0.8, z * 2 - WALL), band, colors.coral, DECOR)
		Build.part(
			root,
			"WayLine",
			v(0.24, 0.03, z * 2 - 2),
			middle * at(side * 3.6, 0.03, 0),
			colors.coral,
			DECOR
		)
	end

	local left = west * at(0, 0, -WALL / 2)
	place(root, left * at(5.4, 0, 0), 1)
	place(root, left * at(-5.4, 0, 0), 2)
	-- The curtain between them hangs from a rail.
	local curtain = left * at(0, 0, -4.6)
	Build.part(root, "CurtainRail", v(0.14, 0.14, 9), curtain * at(0, 9, 0), colors.steel, DECOR)
	for fold = 0, 5 do
		local shift = if fold % 2 == 0 then 0.12 else -0.12
		Build.part(
			root,
			"Curtain",
			v(0.16, 7.6, 0.9),
			curtain * at(shift, 5.1, 3.9 - fold * 0.84),
			colors.mint,
			DECOR
		)
	end

	local desk = middle * at(x - 3, 0, -3.4) * CFrame.Angles(0, math.rad(90), 0)
	Build.part(root, "TriageDesk", v(7, 3, 1.8), desk * at(0, 1.5, 0), colors.coral)
	Build.part(root, "TriageTop", v(7.4, 0.24, 2.2), desk * at(0, 3.12, 0), colors.paper)
	Build.part(root, "Screen", v(1.9, 1.2, 0.12), desk * at(1.4, 4.1, 0.3), colors.dark, DECOR)
	local sign = Build.part(root, "TriageSign", v(7, 1.6, 0.14), desk * at(0, 8, 2.6), colors.coral, DECOR)
	Build.sign(sign, { "Triase", "Triage" }, Build.ink(colors.coral))
	for _, side in { -1, 1 } do
		Architecture.ceilingLight(root, middle * at(side * 6, 0, 0), "Clinical")
	end
	assert(HEIGHT > CRASH_DOOR.top, "the doors fit under the ceiling")
end

return Emergency
