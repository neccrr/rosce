--!strict
-- Builds the hospital shell: reception in the middle, the OSCE rooms on one side of it
-- and the lung clinic on the other. Rooms are empty here.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Figure = require(Shared.Body.Figure)
local Layout = require(Shared.Body.Layout)
local Skeleton = require(Shared.Body.Skeleton)
local Types = require(Shared.Types)

local HALF_CORRIDOR = 7
local WALL = 0.6
local DOOR_HEIGHT = 8.4
local RECEPTION_LENGTH = 38
local RECEPTION_HALF = 17

local HEIGHT = Layout.room.Y
local ROOM_WIDTH = Layout.room.X
local ROOM_DEPTH = Layout.room.Z
local QUARTER = CFrame.Angles(0, math.rad(90), 0)

local colors = Build.colors
local DECOR: Build.PartOptions = { collide = false }

local Hospital = {}

Hospital.spawn = CFrame.lookAt(Vector3.new(-30, 0.1, 4), Vector3.new(-20, 0.1, 0))

-- Odd rooms are on one side of the corridor and even rooms on the other. The
-- frame's -Z points to the corridor.
function Hospital.roomFrame(index: number): CFrame
	local x = ((index - 1) // 2) * ROOM_WIDTH + ROOM_WIDTH / 2
	local z = HALF_CORRIDOR + ROOM_DEPTH / 2
	if index % 2 == 1 then
		return CFrame.new(x, 0, -z) * CFrame.Angles(0, math.pi, 0)
	end
	return CFrame.new(x, 0, z)
end

-- The lung clinic lies on the other side of reception.
function Hospital.clinicFrame(index: number): CFrame
	local frame = Hospital.roomFrame(index)
	local column = (index - 1) // 2
	local x = -RECEPTION_LENGTH - column * ROOM_WIDTH - ROOM_WIDTH / 2
	return CFrame.new(x, 0, frame.Position.Z) * frame.Rotation
end

-- The middle of the reception hall and half its size.
Hospital.hall = {
	frame = CFrame.new(-RECEPTION_LENGTH / 2, 0, 0),
	half = Vector3.new(RECEPTION_LENGTH / 2, HEIGHT, RECEPTION_HALF),
}

-- A wall along the frame's X axis with a coloured rail, like in a clinic.
local function wall(parent: Instance, frame: CFrame, length: number, bottom: number?)
	local base = bottom or 0
	local size = Vector3.new(length, HEIGHT - base, WALL)
	Build.part(parent, "Wall", size, frame * CFrame.new(0, (HEIGHT + base) / 2, 0), colors.wall)
	if base > 0 then
		return
	end
	local rail = Vector3.new(length, 0.35, WALL + 0.08)
	Build.part(parent, "Rail", rail, frame * CFrame.new(0, 3.2, 0), colors.trim, DECOR)
	local skirting = Vector3.new(length, 0.5, WALL + 0.1)
	Build.part(parent, "Skirting", skirting, frame * CFrame.new(0, 0.25, 0), colors.steel, DECOR)
end

local function ceilingLight(parent: Instance, frame: CFrame, range: number)
	local panel = Build.part(
		parent,
		"CeilingLight",
		Vector3.new(4, 0.15, 2),
		frame * CFrame.new(0, HEIGHT - 0.1, 0),
		colors.light,
		{ collide = false, material = Enum.Material.Neon }
	)
	local lamp = Instance.new("PointLight")
	lamp.Range = range
	lamp.Brightness = 0.6
	lamp.Shadows = false
	lamp.Parent = panel
end

local function plant(parent: Instance, x: number, z: number)
	local frame = CFrame.new(x, 0, z)
	Build.column(parent, "Pot", 1.5, 1.4, frame * CFrame.new(0, 0.7, 0), colors.paper)
	for index, offset in { Vector3.new(0, 2.6, 0), Vector3.new(0.5, 2, 0.3), Vector3.new(-0.5, 2.1, -0.2) } do
		Build.part(
			parent,
			"Leaves",
			Vector3.one * (2 - index * 0.2),
			frame * CFrame.new(offset),
			colors.leaf,
			{ shape = Enum.PartType.Ball, collide = false }
		)
	end
end

local function bench(parent: Instance, frame: CFrame, length: number)
	local seat = Vector3.new(length, 0.3, 1.8)
	Build.part(parent, "Seat", seat, frame * CFrame.new(0, 1.3, 0), colors.mattress)
	local back = Vector3.new(length, 1.6, 0.25)
	Build.part(parent, "Back", back, frame * CFrame.new(0, 2.4, 0.85), colors.mattress)
	for _, x in { length / 2 - 0.6, 0.6 - length / 2 } do
		Build.part(parent, "Leg", Vector3.new(0.25, 1.2, 1.4), frame * CFrame.new(x, 0.6, 0), colors.steel)
	end
end

local function window(parent: Instance, frame: CFrame, width: number)
	local function pane(name: string, size: Vector3, color: Color3, material: Enum.Material?)
		Build.part(
			parent,
			name,
			size,
			frame * CFrame.new(0, 7, 0),
			color,
			{ collide = false, material = material }
		)
	end
	pane("WindowFrame", Vector3.new(width + 0.4, 4.4, 0.2), colors.paper)
	pane("Window", Vector3.new(width, 4, 0.26), colors.glass, Enum.Material.Glass)
	pane("WindowBar", Vector3.new(0.15, 4, 0.32), colors.paper)
end

local function room(parent: Instance, frame: CFrame, lines: { string })
	local depth, width = ROOM_DEPTH / 2, ROOM_WIDTH / 2
	wall(parent, frame * CFrame.new(0, 0, depth), ROOM_WIDTH)
	window(parent, frame * CFrame.new(-6, 0, depth - 0.35), 7)
	-- One side wall; the next room, or the end of the building, brings the other.
	wall(parent, CFrame.new(frame.Position - Vector3.new(width, 0, 0)) * QUARTER, ROOM_DEPTH)
	local pier = (ROOM_WIDTH - Layout.doorWidth) / 2
	for _, sign in { 1, -1 } do
		wall(parent, frame * CFrame.new(sign * (width - pier / 2), 0, -depth), pier)
		Build.part(
			parent,
			"DoorPost",
			Vector3.new(0.3, DOOR_HEIGHT, WALL + 0.3),
			frame * CFrame.new(sign * Layout.doorWidth / 2, DOOR_HEIGHT / 2, -depth),
			colors.trim,
			DECOR
		)
	end
	wall(parent, frame * CFrame.new(0, 0, -depth), Layout.doorWidth, DOOR_HEIGHT)
	local sign = Build.part(
		parent,
		"RoomSign",
		Vector3.new(6.6, 1.7, 0.2),
		frame * CFrame.new(0, 10, -depth - 0.45),
		colors.trim,
		DECOR
	)
	Build.sign(sign, lines, colors.paper)
	local sill = Vector3.new(Layout.doorWidth, 0.06, 2.4)
	Build.part(parent, "Doorway", sill, frame * CFrame.new(0, 0.03, -depth), colors.trim, DECOR)
	ceilingLight(parent, frame * CFrame.new(-5, 0, 1), 22)
	ceilingLight(parent, frame * CFrame.new(6, 0, 1), 22)
end

local function reception(root: Instance, titles: { Types.Text })
	for _, sign in { 1, -1 } do
		wall(root, CFrame.new(-RECEPTION_LENGTH / 2, 0, sign * RECEPTION_HALF), RECEPTION_LENGTH)
	end
	for _, x in { -2.6, 2.6 } do
		Build.part(
			root,
			"EntranceDoor",
			Vector3.new(5, 9, 0.4),
			CFrame.new(-19.5 + x, 4.5, RECEPTION_HALF - 0.4),
			colors.glass,
			{ material = Enum.Material.Glass }
		)
	end

	-- The desk faces the middle of the hall.
	local desk = CFrame.new(-17, 0, -10) * CFrame.Angles(0, math.pi, 0)
	Build.part(root, "DeskFront", Vector3.new(13, 3.2, 0.6), desk * CFrame.new(0, 1.6, -1.4), colors.trim)
	Build.part(root, "DeskTop", Vector3.new(13.4, 0.3, 3), desk * CFrame.new(0, 3.3, -0.4), colors.wood)
	Build.part(root, "Screen", Vector3.new(1.8, 1.2, 0.12), desk * CFrame.new(-3, 4.2, 0), colors.dark)
	local clerk = Figure.new(root, "Receptionist", {
		top = colors.trim,
		bottom = colors.dark,
		longSleeves = true,
		female = true,
	})
	clerk:pose(desk * CFrame.new(0, 0, 2), Skeleton.shape("Stand"))
	local spot = Build.part(
		root,
		"ReceptionSpot",
		Vector3.one,
		desk * CFrame.new(0, 3.6, -1),
		colors.marker,
		{ transparency = 1, collide = false }
	)
	spot:SetAttribute("Place", "Reception")
	local clinicSpot = spot:Clone()
	clinicSpot.Name = "ClinicReceptionSpot"
	clinicSpot.CFrame = desk * CFrame.new(4.4, 3.6, -1)
	clinicSpot:SetAttribute("Place", nil)
	clinicSpot:SetAttribute("ClinicPlace", "Reception")
	clinicSpot.Parent = root
	local banner = Build.part(
		root,
		"Banner",
		Vector3.new(16, 3.4, 0.3),
		CFrame.new(-17, 8.6, -RECEPTION_HALF + 0.6) * CFrame.Angles(0, math.pi, 0),
		colors.trim,
		DECOR
	)
	Build.sign(banner, { "RS OSCE Sim", "Latihan ujian keterampilan klinis" }, colors.paper)

	for _, wing in
		{
			{ x = -0.5, turn = 90, lines = { "Ruang OSCE ›", "OSCE rooms" } },
			{
				x = 0.5 - RECEPTION_LENGTH,
				turn = -90,
				lines = { "‹ Shift Rumah Sakit", "Hospital shifts" },
			},
		}
	do
		local frame = CFrame.new(wing.x, 10.6, 0) * CFrame.Angles(0, math.rad(wing.turn), 0)
		local sign = Build.part(root, "WingSign", Vector3.new(11, 1.9, 0.2), frame, colors.trim, DECOR)
		Build.sign(sign, wing.lines, colors.paper)
	end

	-- List of rooms beside the corridor.
	local lines = { "Ruang / Rooms" }
	for index, title in titles do
		table.insert(lines, `{index}. {title.ID}`)
	end
	local board = Build.part(
		root,
		"Directory",
		Vector3.new(7.5, 7, 0.25),
		CFrame.new(-0.55, 6, 12) * QUARTER,
		colors.paper,
		DECOR
	)
	Build.sign(board, lines, colors.dark)

	bench(root, CFrame.new(-26, 0, 14), 9)
	bench(root, CFrame.new(-13, 0, 14), 9)
	plant(root, -34.5, -13)
	plant(root, -3, -13)
	plant(root, -6.5, 14.5)
	for _, x in { -30, -19, -8 } do
		ceilingLight(root, CFrame.new(x, 0, 0), 30)
	end
end

-- Returns the rooms of both wings, in the order of the titles.
function Hospital.build(
	parent: Instance,
	titles: { Types.Text },
	clinicTitles: { Types.Text }
): ({ Model }, { Model })
	local root = Instance.new("Model")
	root.Name = "Building"
	local columns = math.ceil(#titles / 2)
	local clinicColumns = math.ceil(#clinicTitles / 2)
	local length = columns * ROOM_WIDTH
	local clinicLength = clinicColumns * ROOM_WIDTH
	local wardDepth = (HALF_CORRIDOR + ROOM_DEPTH) * 2

	local function slab(name: string, x: number, sizeX: number, sizeZ: number)
		Build.part(root, name .. "Floor", Vector3.new(sizeX, 1, sizeZ), CFrame.new(x, -0.5, 0), colors.floor)
		local ceiling = Vector3.new(sizeX, 0.5, sizeZ)
		Build.part(root, name .. "Ceiling", ceiling, CFrame.new(x, HEIGHT + 0.25, 0), colors.ceiling)
	end
	slab("Reception", -RECEPTION_LENGTH / 2, RECEPTION_LENGTH, RECEPTION_HALF * 2)
	slab("Ward", length / 2, length, wardDepth)
	slab("Clinic", -RECEPTION_LENGTH - clinicLength / 2, clinicLength, wardDepth)
	local walkway = Vector3.new(length + clinicLength + RECEPTION_LENGTH, 0.04, 5)
	local middle = (length - clinicLength - RECEPTION_LENGTH) / 2
	Build.part(root, "Walkway", walkway, CFrame.new(middle, 0.02, 0), colors.aisle, DECOR)

	-- The far end of each wing. The clinic's last rooms bring their own side walls.
	local finish = CFrame.new(length, 0, 0) * QUARTER
	wall(root, finish, wardDepth)
	window(root, finish * CFrame.new(0, 0, -0.35), 8)
	plant(root, length - 2, 0)
	local clinicFinish = CFrame.new(-RECEPTION_LENGTH - clinicLength, 0, 0) * QUARTER
	wall(root, clinicFinish, HALF_CORRIDOR * 2)
	window(root, clinicFinish * CFrame.new(0, 0, 0.35), 8)
	plant(root, 2 - RECEPTION_LENGTH - clinicLength, 0)
	-- Between reception and the first clinic rooms.
	for _, sign in { 1, -1 } do
		wall(
			root,
			CFrame.new(-RECEPTION_LENGTH, 0, sign * (HALF_CORRIDOR + ROOM_DEPTH / 2)) * QUARTER,
			ROOM_DEPTH
		)
	end

	for column = 1, columns do
		ceilingLight(root, CFrame.new((column - 0.5) * ROOM_WIDTH, 0, 0), 26)
		bench(root, CFrame.new((column - 1) * ROOM_WIDTH + 5, 0, HALF_CORRIDOR - 1.3), 6)
	end
	for column = 1, clinicColumns do
		local x = -RECEPTION_LENGTH - (column - 0.5) * ROOM_WIDTH
		ceilingLight(root, CFrame.new(x, 0, 0), 26)
		bench(root, CFrame.new(x + 8, 0, HALF_CORRIDOR - 1.3), 6)
	end
	reception(root, titles)

	local rooms, clinicRooms = {}, {}
	for index, title in titles do
		local model = Instance.new("Model")
		model.Name = `Room{index}`
		room(model, Hospital.roomFrame(index), { `{index}. {title.ID}`, title.EN })
		model.Parent = root
		rooms[index] = model
	end
	for index, title in clinicTitles do
		local model = Instance.new("Model")
		model.Name = `Clinic{index}`
		room(model, Hospital.clinicFrame(index), { title.ID, title.EN })
		model.Parent = root
		clinicRooms[index] = model
	end
	root.Parent = parent
	return rooms, clinicRooms
end

return Hospital
