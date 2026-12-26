--!strict
-- Builds the hospital shell. An atrium stands in the middle, and three wings lead off it:
-- the exam rooms (poli) to the west, diagnostics to the north and the OSCE rooms to the
-- east. Layout says where everything is. The rooms are empty here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Architecture = require(script.Parent.Architecture)
local Atrium = require(script.Parent.Atrium)
local Build = require(Shared.Body.Build)
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Emergency = require(script.Parent.Emergency)
local Exterior = require(script.Parent.Exterior)
local Layout = require(Shared.Body.Layout)
local Types = require(Shared.Types)

local WALL = Architecture.wallThickness
local HEIGHT = Layout.room.Y
local ROOM_WIDTH = Layout.room.X
local ROOM_DEPTH = Layout.room.Z
local HALL = Layout.hall
local QUARTER = CFrame.Angles(0, math.rad(90), 0)
local HALF_TURN = CFrame.Angles(0, math.pi, 0)

local colors = Build.colors
local DECOR: Build.PartOptions = { collide = false }
local WINDOW = Architecture.window

local v = Vector3.new
local at = CFrame.new

-- The colour of each wing, and of the rooms that differ from their wing.
local WINGS: { [string]: Color3 } = { Osce = colors.teal, Poli = colors.sky, Diagnostics = colors.blue }
local ACCENTS: { [string]: Color3 } = { Decon = colors.mint }

-- Posters in the corridor.
local INFO: { { color: Color3, lines: { string } } } = {
	{ color = colors.blue, lines = { "Cuci tangan", "Handrub 20-30 detik", "Sabun 40-60 detik" } },
	{ color = colors.teal, lines = { "Etika batuk", "Tutup dengan siku", "Pakai masker" } },
	{ color = colors.amber, lines = { "Cegah DBD", "Menguras, menutup,", "mendaur ulang" } },
	{ color = colors.blue, lines = { "Identitas pasien", "Nama lengkap dan", "tanggal lahir" } },
}

export type Room = { id: string, name: Types.Text }

local Hospital = {}

Hospital.spawn = CFrame.lookAt(v(-32, 0.1, 10), v(-39, 0.1, -8))

-- The middle of the atrium and half its size.
Hospital.hall = {
	frame = at(HALL.middle),
	half = v(HALL.half.X, HEIGHT, HALL.half.Y),
}

type RoomStyle = { accent: Color3, window: boolean, glazed: boolean, status: boolean, info: number }

-- The glass between a room and the corridor.
local CORRIDOR_GLASS: Architecture.Hole = { x = -7.7, width = 8.4, bottom = 3.4, top = 9.2 }
local FROSTED_TOP = 5.2

local function room(parent: Instance, frame: CFrame, lines: { string }, style: RoomStyle)
	local depth = ROOM_DEPTH / 2
	local back = frame * at(0, 0, depth)
	Architecture.wall(parent, back, ROOM_WIDTH, if style.window then { WINDOW } else nil)
	if style.window then
		Architecture.window3d(parent, back, WINDOW)
	end
	local front = frame * at(0, 0, -depth)
	local high = Architecture.doorHeight
	local holes: { Architecture.Hole } = { { x = 0, width = Layout.doorWidth, bottom = 0, top = high } }
	if style.glazed then
		table.insert(holes, 1, CORRIDOR_GLASS)
		Architecture.glazing(parent, front, CORRIDOR_GLASS, FROSTED_TOP)
	end
	Architecture.wall(parent, front, ROOM_WIDTH, holes)
	-- Where this room's front meets the next one.
	Architecture.pilaster(parent, front * at(-ROOM_WIDTH / 2, 0, 0), HEIGHT)
	Architecture.doorway(parent, front, Layout.doorWidth, style.accent)
	local sign =
		Build.part(parent, "RoomSign", v(6.6, 1.7, 0.2), front * at(0, 10.1, -0.45), style.accent, DECOR)
	Build.sign(sign, lines, Build.ink(style.accent))
	if style.status then
		-- LobbyService keeps its colour right.
		local bar = front * at(0, 9.02, -0.5)
		Architecture.glow(parent, "StatusLight", v(6.6, 0.24, 0.16), bar, colors.free)
	end
	local info = INFO[(style.info - 1) % #INFO + 1]
	local picture = front * at(10.3, 6.4, -WALL / 2 - 0.08)
	Architecture.picture(parent, picture, Vector2.new(3.4, 2.6), info.color, info.lines)
	Architecture.floorBorder(parent, frame, Vector2.new(ROOM_WIDTH, ROOM_DEPTH), style.accent)
	Architecture.ceilingLight(parent, frame * at(-5, 0, 1), "Clinical")
	Architecture.ceilingLight(parent, frame * at(6, 0, 1), "Clinical")
end

-- A floor with a ceiling above it, and a roof that reaches a little over the walls.
local function slab(root: Instance, name: string, middle: Vector3, size: Vector2, height: number)
	Build.part(root, name .. "Floor", v(size.X, 1, size.Y), at(middle - v(0, 0.5, 0)), colors.floor)
	local ceiling = at(middle + v(0, height + 0.25, 0))
	Build.part(root, name .. "Ceiling", v(size.X, 0.5, size.Y), ceiling, colors.ceiling)
	Build.part(
		root,
		name .. "Roof",
		v(size.X + 1.6, 0.6, size.Y + 1.6),
		at(middle + v(0, height + 0.8, 0)),
		colors.paper,
		{ collide = false }
	)
end

-- A lane along the middle of the floor, with a line of colour on both sides.
local function lane(root: Instance, frame: CFrame, length: number, color: Color3)
	Build.part(root, "Walkway", v(length, 0.04, 5), frame * at(length / 2, 0.02, 0), colors.aisle, DECOR)
	for _, side in { 1, -1 } do
		local edge = frame * at(length / 2, 0.03, side * 2.6)
		Build.part(root, "WalkwayEdge", v(length, 0.04, 0.16), edge, color, DECOR)
	end
end

-- Everything of a wing except its rooms: floor, ceiling, side walls and corridor.
local function wingShell(root: Instance, name: string, wing: Layout.Wing, color: Color3)
	local frame, length = wing.frame, Layout.wingLength(wing)
	local depth = (wing.half + ROOM_DEPTH) * 2
	local middle = frame * v(length / 2, 0, 0)
	-- Diagnostics runs north, so its length lies along Z.
	local isTurned = math.abs(frame.RightVector.Z) > 0.5
	slab(
		root,
		name,
		middle,
		if isTurned then Vector2.new(depth, length) else Vector2.new(length, depth),
		HEIGHT
	)
	lane(root, frame, length, color)

	for _, side in { 1, -1 } do
		-- The walls next to the atrium are among the walls of the atrium.
		for column = 1, wing.columns do
			local place = frame * at(column * ROOM_WIDTH, 0, side * (wing.half + ROOM_DEPTH / 2))
			Architecture.wall(root, place * QUARTER, ROOM_DEPTH)
		end
		local strip = frame * at(length / 2, HEIGHT - 0.3, side * (wing.half - WALL / 2 - 0.1))
		Architecture.glow(root, "CorridorGlow", v(length, 0.12, 0.12), strip, color)
	end
	for column = 1, wing.columns do
		local x = (column - 0.5) * ROOM_WIDTH
		Architecture.ceilingLight(root, frame * at(x, 0, 0), "Corridor")
		if wing.half > 6 then
			-- Under the glass of the room, clear of its door.
			Architecture.bench(root, frame * at(x - 7.7, 0, wing.half - 1.3), 6)
		end
	end
	-- Daylight at the far end.
	local view: Architecture.Hole = { x = 0, width = 6, bottom = 4.4, top = 9.4 }
	local finish = frame * at(length, 0, 0) * QUARTER
	Architecture.wall(root, finish, wing.half * 2, { view })
	Architecture.window3d(root, finish, view)
	Architecture.clock(root, finish * at(0, 10.6, -0.5))
	local corner = frame * v(length - 2, 0, wing.half - 2)
	Architecture.plant(root, corner.X, corner.Z)
end

-- The walls around the atrium, each built once although rooms lie behind some of them.
local function hallWalls(root: Instance)
	local x, z = HALL.half.X, HALL.half.Y
	local middle = at(HALL.middle)
	local tall = HALL.height
	local east, west =
		middle * at(x, 0, 0) * QUARTER, middle * at(-x, 0, 0) * CFrame.Angles(0, math.rad(-90), 0)
	local north, south = middle * at(0, 0, -z) * HALF_TURN, middle * at(0, 0, z)

	local wide: Architecture.Hole = { x = 0, width = 12, bottom = 0, top = 9.4 }
	local narrow: Architecture.Hole = { x = 0, width = 10, bottom = 0, top = 9.4 }
	Architecture.wall(root, east, z * 2, { wide })
	Architecture.wall(root, west, z * 2, { wide })
	Architecture.wall(root, north, x * 2, { narrow })
	Architecture.portal(root, east, wide, WINGS.Osce, { "Pusat Pelatihan OSCE", "OSCE training centre" })
	Architecture.portal(root, west, wide, WINGS.Poli, { "Poli & Ruang Periksa", "Exam rooms" })
	Architecture.portal(
		root,
		north,
		narrow,
		WINGS.Diagnostics,
		{ "Radiologi, Lab, TTV & APD", "Diagnostics & PPE" }
	)
	-- The south wall: the pharmacy window, the entrance and the emergency bay.
	local pharmacy: Architecture.Hole = Atrium.pharmacyWindow
	local entrance: Architecture.Hole = {
		x = Layout.entranceDoor.X - HALL.middle.X,
		width = Atrium.entranceWidth,
		bottom = 0,
		top = Atrium.entranceHeight,
	}
	local emergency: Architecture.Hole = {
		x = Layout.emergencyDoor.X - HALL.middle.X,
		width = 9,
		bottom = 0,
		top = 9.4,
	}
	Architecture.wall(root, south, x * 2, { pharmacy, entrance, emergency })
	Architecture.portal(root, south, emergency, colors.coral, { "IGD", "Emergency" })

	-- Daylight falls in above the roofs of the wings.
	for _, side in
		{
			{ frame = north, length = x * 2, windows = { -24, -8, 8, 24 } },
			{ frame = south, length = x * 2, windows = { -24, -8, 8, 24 } },
			{ frame = east, length = z * 2, windows = { -10, 10 } },
			{ frame = west, length = z * 2, windows = { -10, 10 } },
		}
	do
		local holes: { Architecture.Hole } = {}
		for _, place in side.windows do
			table.insert(holes, { x = place, width = 12, bottom = 14, top = 17.6 })
		end
		Architecture.wall(root, side.frame, side.length, holes, HEIGHT, tall)
		for _, hole in holes do
			Architecture.glazing(root, side.frame, hole)
		end
	end

	-- The rest of these lines, beside the first rooms, the pharmacy and the emergency bay.
	local reach = Layout.wings.Osce.half + ROOM_DEPTH -- of both long wings, from the middle
	local bay = Layout.emergency.half.Y * 2
	Architecture.wall(root, at(0, 0, -(z + reach) / 2) * QUARTER, reach - z)
	Architecture.wall(root, at(-x * 2, 0, -(z + reach) / 2) * QUARTER, reach - z)
	Architecture.wall(root, at(0, 0, z + bay / 2) * QUARTER, bay)
	Architecture.wall(root, at(-x * 2, 0, z + Atrium.pharmacyDepth / 2) * QUARTER, Atrium.pharmacyDepth)
	Architecture.wall(
		root,
		at(-x * 2 + ROOM_WIDTH, 0, z + Atrium.pharmacyDepth / 2) * QUARTER,
		Atrium.pharmacyDepth
	)
	Architecture.wall(root, at(-x * 2 + ROOM_WIDTH / 2, 0, z + Atrium.pharmacyDepth), ROOM_WIDTH)
end

-- Returns the OSCE rooms in the order of the titles, and the rooms for shifts.
function Hospital.build(
	parent: Instance,
	titles: { Types.Text },
	clinicRooms: { Room }
): ({ Model }, { Model })
	local root = Instance.new("Model")
	root.Name = "Building"

	slab(root, "Atrium", HALL.middle, HALL.half * 2, HALL.height)
	for name, wing in Layout.wings do
		wingShell(root, name, wing, WINGS[name])
	end
	local pharmacy = v(-HALL.half.X * 2 + ROOM_WIDTH / 2, 0, HALL.half.Y + Atrium.pharmacyDepth / 2)
	slab(root, "Pharmacy", pharmacy, Vector2.new(ROOM_WIDTH, Atrium.pharmacyDepth), HEIGHT)
	slab(root, "Emergency", Layout.emergency.middle, Layout.emergency.half * 2, HEIGHT)
	-- The lanes cross in the middle of the atrium.
	lane(root, at(-HALL.half.X * 2, 0, 0), HALL.half.X * 2, colors.teal)
	for _, z in { -HALL.half.Y, 2.7 } do
		local start = at(HALL.middle.X, 0, z) * CFrame.Angles(0, math.rad(-90), 0)
		lane(root, start, HALL.half.Y - 2.7, colors.teal)
	end
	hallWalls(root)
	Atrium.build(root, titles)
	Emergency.build(root)
	Exterior.build(root)

	local function add(name: string, frame: CFrame, lines: { string }, style: RoomStyle): Model
		local model = Instance.new("Model")
		model.Name = name
		room(model, frame, lines, style)
		model.Parent = root
		return model
	end
	local stationModels, clinicModels = {}, {}
	for index, title in titles do
		local lines = { `{index}. {title.ID}`, title.EN }
		local style: RoomStyle =
			{ accent = WINGS.Osce, window = true, glazed = true, status = false, info = index }
		stationModels[index] = add(`Room{index}`, Layout.stationRoom(index), lines, style)
	end
	for index, entry in clinicRooms do
		local wing = ClinicLayout.place(index).wing
		local style: RoomStyle = {
			accent = ACCENTS[entry.id] or WINGS[wing],
			-- X-rays stay inside, and Vitals has the wall of an OSCE room in front of it.
			window = entry.id ~= "Radiology" and entry.id ~= "Vitals",
			glazed = entry.id ~= "Radiology",
			status = wing == "Poli",
			info = index + 2,
		}
		local lines = { entry.name.ID, entry.name.EN }
		clinicModels[index] = add(`Clinic{index}`, ClinicLayout.room(index), lines, style)
	end
	root.Parent = parent
	return stationModels, clinicModels
end

return Hospital
