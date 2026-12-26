--!strict
-- Builds the hospital shell: reception in the middle, the OSCE rooms on one side of it
-- and the rooms for hospital shifts on the other. Rooms are empty here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Architecture = require(script.Parent.Architecture)
local Build = require(Shared.Body.Build)
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Figure = require(Shared.Body.Figure)
local Layout = require(Shared.Body.Layout)
local Skeleton = require(Shared.Body.Skeleton)
local Types = require(Shared.Types)

local HALF_CORRIDOR = Layout.corridor
local WALL = Architecture.wallThickness
local RECEPTION_LENGTH = Layout.reception.X
local RECEPTION_HALF = Layout.reception.Y

local HEIGHT = Layout.room.Y
local ROOM_WIDTH = Layout.room.X
local ROOM_DEPTH = Layout.room.Z
local QUARTER = CFrame.Angles(0, math.rad(90), 0)
local HALF_TURN = CFrame.Angles(0, math.pi, 0)

local colors = Build.colors
local DECOR: Build.PartOptions = { collide = false }
local WINDOW = Architecture.window

local v = Vector3.new
local at = CFrame.new

-- The colour of each room for shifts. The exam rooms serve every department.
local ACCENTS: { [string]: Color3 } = {
	Radiology = colors.blue,
	Lab = colors.blue,
	Vitals = colors.blue,
	Decon = colors.mint,
}

-- Posters in the corridor.
local INFO: { { color: Color3, lines: { string } } } = {
	{ color = colors.blue, lines = { "Cuci tangan", "Handrub 20-30 detik", "Sabun 40-60 detik" } },
	{ color = colors.teal, lines = { "Etika batuk", "Tutup dengan siku", "Pakai masker" } },
	{ color = colors.amber, lines = { "Cegah DBD", "Menguras, menutup,", "mendaur ulang" } },
	{ color = colors.blue, lines = { "Identitas pasien", "Nama lengkap dan", "tanggal lahir" } },
}

export type Room = { id: string, name: Types.Text }

local Hospital = {}

Hospital.spawn = CFrame.lookAt(v(-30, 0.1, 4), v(-20, 0.1, 0))

-- Odd rooms are on one side of the corridor and even rooms on the other. The
-- frame's -Z points to the corridor.
function Hospital.roomFrame(index: number): CFrame
	return Layout.roomFrame(index, false)
end

-- The middle of the reception hall and half its size.
Hospital.hall = {
	frame = at(-RECEPTION_LENGTH / 2, 0, 0),
	half = v(RECEPTION_LENGTH / 2, HEIGHT, RECEPTION_HALF),
}

type RoomStyle = { accent: Color3, window: boolean, glazed: boolean, info: number }

-- The glass between a room and the corridor.
local CORRIDOR_GLASS: Architecture.Hole = { x = -7.7, width = 8.4, bottom = 3.4, top = 9.2 }
local FROSTED_TOP = 5.2

local function room(parent: Instance, frame: CFrame, lines: { string }, style: RoomStyle)
	local depth, width = ROOM_DEPTH / 2, ROOM_WIDTH / 2
	local back = frame * at(0, 0, depth)
	Architecture.wall(parent, back, ROOM_WIDTH, if style.window then { WINDOW } else nil)
	if style.window then
		Architecture.window3d(parent, back, WINDOW)
	end
	-- One side wall; the next room, or the end of the building, brings the other.
	Architecture.wall(parent, at(frame.Position - v(width, 0, 0)) * QUARTER, ROOM_DEPTH)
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
		Build.part(parent, "RoomSign", v(6.6, 1.7, 0.2), front * at(0, 10, -0.45), style.accent, DECOR)
	Build.sign(sign, lines, Build.ink(style.accent))
	local info = INFO[(style.info - 1) % #INFO + 1]
	local picture = front * at(10.3, 6.4, -WALL / 2 - 0.08)
	Architecture.picture(parent, picture, Vector2.new(3.4, 2.6), info.color, info.lines)
	Architecture.floorBorder(parent, frame, Vector2.new(ROOM_WIDTH, ROOM_DEPTH), style.accent)
	Architecture.ceilingLight(parent, frame * at(-5, 0, 1), "Clinical")
	Architecture.ceilingLight(parent, frame * at(6, 0, 1), "Clinical")
end

-- The counter with the clerk, in front of a wooden wall with the hospital's name.
local function desk(root: Instance)
	-- It faces the middle of the hall.
	local frame = at(-17, 0, -10) * HALF_TURN
	Build.part(root, "DeskFront", v(13, 3.2, 0.5), frame * at(0, 1.6, -1.4), colors.wood)
	Build.part(root, "DeskSlats", v(12.6, 2.6, 0.14), frame * at(0, 1.75, -1.7), colors.slats, DECOR)
	Build.part(root, "DeskPlinth", v(13.2, 0.4, 0.8), frame * at(0, 0.2, -1.5), colors.frame, DECOR)
	Architecture.glow(root, "DeskGlow", v(12.8, 0.08, 0.08), frame * at(0, 3.06, -1.78), colors.teal)
	Build.part(root, "DeskTop", v(13.6, 0.3, 1.5), frame * at(0, 3.35, -1.3), colors.stone)
	Build.part(root, "DeskWork", v(13, 0.2, 2), frame * at(0, 2.7, 0.2), colors.wood)
	for _, side in { 1, -1 } do
		Build.part(root, "DeskSide", v(0.5, 3.2, 3), frame * at(side * 6.4, 1.6, -0.1), colors.wood)
	end
	for _, x in { -3, 1.2 } do
		Build.part(root, "ScreenFoot", v(0.8, 0.08, 0.6), frame * at(x, 2.84, 0.3), colors.steel, DECOR)
		Build.part(root, "Screen", v(1.9, 1.2, 0.12), frame * at(x, 3.7, 0.2), colors.dark, DECOR)
		Architecture.glow(root, "ScreenFace", v(1.7, 1, 0.04), frame * at(x, 3.7, 0.29), colors.night)
	end
	Build.column(root, "Bell", 0.5, 0.24, frame * at(2.6, 3.6, -1.4), colors.amber)
	Build.part(root, "HandRubBottle", v(0.36, 0.8, 0.36), frame * at(-5.4, 3.9, -1.4), colors.teal, DECOR)
	Build.part(root, "Leaflets", v(1.2, 0.5, 0.7), frame * at(5.2, 3.72, -1.4), colors.linen, DECOR)

	local clerk = Figure.new(root, "Receptionist", {
		top = colors.trim,
		bottom = colors.dark,
		longSleeves = true,
		female = true,
	})
	clerk:pose(frame * at(0, 0, 2), Skeleton.shape("Stand"))

	local spot = Build.part(
		root,
		"ReceptionSpot",
		Vector3.one,
		frame * at(0, 3.6, -1),
		colors.marker,
		{ transparency = 1, collide = false }
	)
	spot:SetAttribute("Place", "Reception")
	local clinicSpot = spot:Clone()
	clinicSpot.Name = "ClinicReceptionSpot"
	clinicSpot.CFrame = frame * at(4.4, 3.6, -1)
	clinicSpot:SetAttribute("Place", nil)
	clinicSpot:SetAttribute("ClinicPlace", "Reception")
	clinicSpot.Parent = root

	local wall = at(-17, 0, -RECEPTION_HALF + WALL / 2) * HALF_TURN
	Architecture.slatPanel(root, wall, Vector2.new(22, HEIGHT - 0.6))
	local banner = Build.part(root, "Banner", v(16, 3.2, 0.3), wall * at(0, 8.4, -0.4), colors.trim, DECOR)
	Build.sign(banner, { "RS OSCE Sim", "Simulasi rumah sakit untuk belajar" }, colors.paper)
	Architecture.glow(root, "BannerGlow", v(16, 0.1, 0.1), wall * at(0, 6.7, -0.44), colors.teal)
	-- Frosted glass on both sides of the counter.
	for _, x in { -27, -7 } do
		local screen = Build.part(root, "Partition", v(0.14, 7, 5), at(x, 3.7, -14.2), colors.glass)
		screen.Transparency = 0.45
		Build.part(root, "PartitionFrame", v(0.24, 0.2, 5.2), at(x, 7.3, -14.2), colors.frame, DECOR)
		Build.part(root, "PartitionPost", v(0.24, 7.3, 0.24), at(x, 3.65, -11.6), colors.frame, DECOR)
	end
end

local function waitingArea(root: Instance)
	Architecture.bench(root, at(-26, 0, 14), 9)
	Architecture.bench(root, at(-13, 0, 14), 9)
	for _, x in { -26, -13 } do
		Build.part(root, "Rug", v(10.4, 0.05, 5), at(x, 0.03, 12.6), colors.rug, DECOR)
	end
	-- Along the short wall: water, magazines and a screen for the queue.
	local side = at(WALL / 2 - RECEPTION_LENGTH, 0, 12) * CFrame.Angles(0, math.rad(-90), 0)
	Architecture.waterCooler(root, side * at(3, 0, -0.8))
	local rack = side * at(-2.4, 0, -0.5)
	Build.part(root, "MagazineRack", v(3, 4, 0.5), rack * at(0, 2, 0), colors.wood)
	for index, color in { colors.teal, colors.amber, colors.blue, colors.red, colors.blue, colors.teal } do
		local x = ((index - 1) % 3 - 1) * 0.92
		local y = if index > 3 then 3.1 else 1.7
		local cover = rack * at(x, y, -0.32) * CFrame.Angles(math.rad(-10), 0, 0)
		Build.part(root, "Magazine", v(0.76, 1.1, 0.08), cover, color, DECOR)
	end
	local screen = side * at(0, 8, -0.2)
	Build.part(root, "QueueFrame", v(6.4, 3.4, 0.2), screen, colors.dark, DECOR)
	local face = Build.part(root, "QueueScreen", v(6, 3, 0.06), screen * at(0, 0, -0.12), colors.night, DECOR)
	Build.sign(face, { "Selamat datang", "Silakan tunggu dipanggil" }, colors.screen)
end

local function reception(root: Instance, titles: { Types.Text })
	local middle = at(-RECEPTION_LENGTH / 2, 0, RECEPTION_HALF)
	local entrance = ClinicLayout.entranceDoor
	local doorX = entrance.X + RECEPTION_LENGTH / 2
	local front: { Architecture.Hole } = {
		{ x = -12, width = 8, bottom = 4.4, top = 9.6 },
		{ x = doorX, width = 10, bottom = 0, top = 9 },
		{ x = 11, width = 9, bottom = 4.4, top = 9.6 },
	}
	Architecture.wall(root, middle, RECEPTION_LENGTH, front)
	Architecture.window3d(root, middle, front[1])
	Architecture.window3d(root, middle, front[3])
	local back = at(-RECEPTION_LENGTH / 2, 0, -RECEPTION_HALF) * HALF_TURN
	local rear: { Architecture.Hole } = {
		{ x = -16, width = 4, bottom = 4.4, top = 9.6 },
		{ x = 16, width = 4, bottom = 4.4, top = 9.6 },
	}
	Architecture.wall(root, back, RECEPTION_LENGTH, rear)
	for _, hole in rear do
		Architecture.window3d(root, back, hole)
	end

	-- The clients slide these doors open for whoever comes near.
	for _, side in { 1, -1 } do
		local place = at(entrance + v(side * 2.55, 4.5, -0.55))
		local name = if side == 1 then "EntranceRight" else "EntranceLeft"
		local door = Build.part(root, name, v(5.1, 9, 0.2), place, colors.glass, DECOR)
		door.Transparency = 0.6
		Build.part(
			root,
			"EntrancePost",
			v(0.3, 9, WALL + 0.4),
			at(entrance + v(side * 5.1, 4.5, 0)),
			colors.frame,
			DECOR
		)
	end
	-- Patients come and go here, and players stay inside.
	local stop = v(10, HEIGHT, 0.4)
	Build.part(
		root,
		"EntranceStop",
		stop,
		at(entrance + v(0, HEIGHT / 2, 0.6)),
		colors.glass,
		{ transparency = 1 }
	)
	Build.part(
		root,
		"EntranceHeader",
		v(10.6, 0.4, WALL + 0.8),
		at(entrance + v(0, 9.2, -0.2)),
		colors.frame,
		DECOR
	)
	Build.part(root, "EntranceMat", v(9, 0.05, 3), at(entrance + v(0, 0.03, -2.6)), colors.frame, DECOR)
	Architecture.clock(root, at(entrance + v(0, 10.5, -0.5)))

	desk(root)
	waitingArea(root)

	for _, wing in
		{
			{ x = -0.5, turn = 90, lines = { "Ruang OSCE", "OSCE rooms" } },
			{
				x = 0.5 - RECEPTION_LENGTH,
				turn = -90,
				lines = { "Shift Rumah Sakit", "Hospital shifts" },
			},
		}
	do
		local frame = at(wing.x, 10.6, 0) * CFrame.Angles(0, math.rad(wing.turn), 0)
		local sign = Build.part(root, "WingSign", v(11, 1.9, 0.2), frame, colors.trim, DECOR)
		Build.sign(sign, wing.lines, colors.paper)
		Architecture.glow(root, "WingGlow", v(11, 0.1, 0.1), frame * at(0, -1.1, 0), colors.teal)
	end

	-- List of rooms beside the corridor.
	local lines = { "Ruang / Rooms" }
	for index, title in titles do
		table.insert(lines, `{index}. {title.ID}`)
	end
	local board =
		Build.part(root, "Directory", v(7.5, 7, 0.25), at(-0.55, 6, 12) * QUARTER, colors.paper, DECOR)
	Build.sign(board, lines, colors.dark)

	Architecture.plant(root, -34.5, -13)
	Architecture.plant(root, -3, -13)
	Architecture.plant(root, -6.5, 14.5)
	for index, x in { -30, -19, -8 } do
		Architecture.ceilingLight(root, at(x, 0, 0), "Reception", index == 2)
	end
	for _, x in { -30, -8 } do
		Architecture.ceilingLight(root, at(x, 0, 11), "Reception")
	end
	-- A lowered ceiling edge along the long walls, with a line of warm light.
	for _, side in { { z = RECEPTION_HALF, turn = 0 }, { z = -RECEPTION_HALF, turn = math.pi } } do
		local edge = at(-RECEPTION_LENGTH / 2, 0, side.z) * CFrame.Angles(0, side.turn, 0)
		Architecture.soffit(root, edge * at(0, 0, -WALL / 2), RECEPTION_LENGTH, colors.light)
	end
	-- A line of the hospital's colour around the hall.
	local hall = Vector2.new(RECEPTION_LENGTH, RECEPTION_HALF * 2)
	Architecture.floorBorder(root, at(-RECEPTION_LENGTH / 2, 0, 0), hall, colors.teal)
end

-- Returns the rooms of both wings, in the order of the titles.
function Hospital.build(
	parent: Instance,
	titles: { Types.Text },
	clinicRooms: { Room }
): ({ Model }, { Model })
	local root = Instance.new("Model")
	root.Name = "Building"
	local columns = math.ceil(#titles / 2)
	local clinicColumns = math.ceil(#clinicRooms / 2)
	local length = columns * ROOM_WIDTH
	local clinicLength = clinicColumns * ROOM_WIDTH
	local wardDepth = (HALF_CORRIDOR + ROOM_DEPTH) * 2

	local function slab(name: string, x: number, sizeX: number, sizeZ: number)
		Build.part(root, name .. "Floor", v(sizeX, 1, sizeZ), at(x, -0.5, 0), colors.floor)
		Build.part(root, name .. "Ceiling", v(sizeX, 0.5, sizeZ), at(x, HEIGHT + 0.25, 0), colors.ceiling)
	end
	slab("Reception", -RECEPTION_LENGTH / 2, RECEPTION_LENGTH, RECEPTION_HALF * 2)
	slab("Ward", length / 2, length, wardDepth)
	slab("Clinic", -RECEPTION_LENGTH - clinicLength / 2, clinicLength, wardDepth)
	local total = length + clinicLength + RECEPTION_LENGTH
	local middle = (length - clinicLength - RECEPTION_LENGTH) / 2
	Build.part(root, "Walkway", v(total, 0.04, 5), at(middle, 0.02, 0), colors.aisle, DECOR)
	for _, side in { 1, -1 } do
		local edge = at(middle, 0.03, side * 2.6)
		Build.part(root, "WalkwayEdge", v(total, 0.04, 0.16), edge, colors.teal, DECOR)
		-- A line of light under the ceiling of each corridor.
		for _, wing in
			{
				{ x = length / 2, size = length },
				{ x = -RECEPTION_LENGTH - clinicLength / 2, size = clinicLength },
			}
		do
			local strip = at(wing.x, HEIGHT - 0.3, side * (HALF_CORRIDOR - WALL / 2 - 0.1))
			Architecture.glow(root, "CorridorGlow", v(wing.size, 0.12, 0.12), strip, colors.teal)
		end
	end
	local garden = Vector2.new(total + 80, 124)
	Architecture.garden(root, at(middle, 0, 0), garden, ClinicLayout.entranceDoor)

	-- The far end of each wing. The clinic's last rooms bring their own side walls.
	local view: Architecture.Hole = { x = 0, width = 8, bottom = 4.4, top = 9.4 }
	for _, finish in
		{
			{ frame = at(length, 0, 0) * QUARTER, size = wardDepth, plant = length - 2 },
			{
				frame = at(-RECEPTION_LENGTH - clinicLength, 0, 0) * CFrame.Angles(0, math.rad(-90), 0),
				size = HALF_CORRIDOR * 2,
				plant = 2 - RECEPTION_LENGTH - clinicLength,
			},
		}
	do
		Architecture.wall(root, finish.frame, finish.size, { view })
		Architecture.window3d(root, finish.frame, view)
		Architecture.clock(root, finish.frame * at(0, 10.6, -0.5))
		Architecture.plant(root, finish.plant, 0)
	end
	-- Between reception and the first clinic rooms.
	for _, sign in { 1, -1 } do
		Architecture.wall(
			root,
			at(-RECEPTION_LENGTH, 0, sign * (HALF_CORRIDOR + ROOM_DEPTH / 2)) * QUARTER,
			ROOM_DEPTH
		)
	end

	for column = 1, columns do
		Architecture.ceilingLight(root, at((column - 0.5) * ROOM_WIDTH, 0, 0), "Corridor")
		Architecture.bench(root, at((column - 1) * ROOM_WIDTH + 5, 0, HALF_CORRIDOR - 1.3), 6)
	end
	for column = 1, clinicColumns do
		local x = -RECEPTION_LENGTH - (column - 0.5) * ROOM_WIDTH
		Architecture.ceilingLight(root, at(x, 0, 0), "Corridor")
		Architecture.bench(root, at(x + 8, 0, HALF_CORRIDOR - 1.3), 6)
	end
	reception(root, titles)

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
		local style: RoomStyle = { accent = colors.teal, window = true, glazed = true, info = index }
		stationModels[index] = add(`Room{index}`, Hospital.roomFrame(index), lines, style)
	end
	for index, entry in clinicRooms do
		local style: RoomStyle = {
			accent = ACCENTS[entry.id] or colors.sky,
			window = entry.id ~= "Radiology", -- X-rays stay inside
			glazed = entry.id ~= "Radiology",
			info = index + 2,
		}
		local lines = { entry.name.ID, entry.name.EN }
		clinicModels[index] = add(`Clinic{index}`, ClinicLayout.room(index), lines, style)
	end
	root.Parent = parent
	return stationModels, clinicModels
end

return Hospital
