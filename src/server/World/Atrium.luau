--!strict
-- What stands in the atrium: the reception desk, the seats, the pharmacy window with the
-- room shop, the wall of top doctors, the signs and the sliding entrance.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Architecture = require(script.Parent.Architecture)
local AssetLoader = require(script.Parent.AssetLoader)
local Build = require(Shared.Body.Build)
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Figure = require(Shared.Body.Figure)
local Icons = require(Shared.UI.Icons)
local Layout = require(Shared.Body.Layout)
local Skeleton = require(Shared.Body.Skeleton)
local Types = require(Shared.Types)

local WALL = Architecture.wallThickness
local HALL = Layout.hall
local TALL = HALL.height
local QUARTER = CFrame.Angles(0, math.rad(90), 0)
local HALF_TURN = CFrame.Angles(0, math.pi, 0)

local colors = Build.colors
local DECOR: Build.PartOptions = { collide = false }

local v = Vector3.new
local at = CFrame.new

local DESK_X = -50.5
local FAME_X = -13.5
local NORTH = -HALL.half.Y + WALL / 2 -- the face of the north wall
local SOUTH = HALL.half.Y - WALL / 2

local Atrium = {}

Atrium.entranceWidth = 12
Atrium.entranceHeight = 10
Atrium.pharmacyDepth = 12
-- Seen from the middle of the south wall.
Atrium.pharmacyWindow = { x = -19, width = 14, bottom = 3.6, top = 9 } :: Architecture.Hole

local function builtDesk(parent: Model, frame: CFrame)
	Build.part(parent, "DeskFront", v(9, 3.2, 0.5), frame * at(0, 1.6, -1.6), colors.wood)
	Build.part(parent, "DeskSlats", v(8.8, 2.6, 0.14), frame * at(0, 1.75, -1.9), colors.slats, DECOR)
	Build.part(parent, "DeskPlinth", v(9, 0.4, 0.8), frame * at(0, 0.2, -1.7), colors.frame, DECOR)
	Build.part(parent, "DeskTop", v(9.4, 0.3, 1.5), frame * at(0, 3.35, -1.5), colors.stone)
	Architecture.glow(parent, "DeskGlow", v(8.8, 0.08, 0.08), frame * at(0, 3.12, -1.98), colors.light)
	Build.part(parent, "DeskWork", v(12, 0.2, 1.8), frame * at(0, 2.7, -0.2), colors.wood)
	-- The ends bend back. The left one is low, for patients in a wheelchair.
	for _, side in { 1, -1 } do
		local high = if side == 1 then 3.2 else 2.5
		local wing = frame
			* at(side * 4.4, 0, -1.6)
			* CFrame.Angles(0, math.rad(-side * 32), 0)
			* at(side * 1.9, 0, 0)
		Build.part(parent, "DeskEnd", v(3.9, high, 0.5), wing * at(0, high / 2, 0), colors.wood)
		Build.part(
			parent,
			"DeskSlats",
			v(3.6, high - 0.6, 0.14),
			wing * at(0, high / 2 + 0.15, -0.3),
			colors.slats,
			DECOR
		)
		Build.part(parent, "DeskTop", v(4.1, 0.3, 1.4), wing * at(0, high + 0.15, 0.1), colors.stone)
	end
end

-- The counter with the clerk, in front of a wooden wall with the hospital's name.
local function desk(root: Instance)
	-- It faces the middle of the hall.
	local frame = at(DESK_X, 0, -12) * HALF_TURN
	AssetLoader.place(root, "ReceptionDesk", frame * at(0, 0, 0), builtDesk)
	for _, x in { -2.4, 1 } do
		Build.part(root, "ScreenFoot", v(0.8, 0.08, 0.6), frame * at(x, 2.84, -0.1), colors.steel, DECOR)
		Build.part(root, "Screen", v(1.9, 1.2, 0.12), frame * at(x, 3.7, -0.2), colors.dark, DECOR)
		Architecture.glow(root, "ScreenFace", v(1.7, 1, 0.04), frame * at(x, 3.7, -0.11), colors.night)
	end
	local screen =
		Build.part(root, "DeskGlass", v(3.6, 2.2, 0.1), frame * at(-0.7, 4.6, -1.5), colors.glass, DECOR)
	screen.Transparency = 0.7
	Build.column(root, "Bell", 0.5, 0.24, frame * at(2.6, 3.6, -1.6), colors.amber)
	Build.part(root, "HandRubBottle", v(0.36, 0.8, 0.36), frame * at(-3.9, 3.9, -1.6), colors.teal, DECOR)
	Build.part(root, "Leaflets", v(1.2, 0.5, 0.7), frame * at(3.8, 3.72, -1.6), colors.linen, DECOR)

	local clerk = Figure.new(root, "Receptionist", {
		top = colors.trim,
		bottom = colors.dark,
		longSleeves = true,
		female = true,
	})
	clerk:pose(frame * at(0, 0, 3), Skeleton.shape("Stand"))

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

	local wall = at(DESK_X, 0, NORTH) * HALF_TURN
	Architecture.slatPanel(root, wall, Vector2.new(22, 11.4))
	local banner = Build.part(root, "Banner", v(15, 2.8, 0.3), wall * at(1.6, 8.6, -0.4), colors.trim, DECOR)
	Build.sign(banner, { "RS Simulasi Medis", "Simulasi rumah sakit untuk belajar" }, colors.paper)
	Architecture.glow(root, "BannerGlow", v(15, 0.1, 0.1), wall * at(1.6, 7.1, -0.44), colors.teal)
	Architecture.cross(root, wall * at(-8, 8.6, -0.36), 2.8)
end

-- LobbyService writes on the two boards.
local function board(root: Instance, name: string, frame: CFrame, size: Vector2)
	Build.part(root, name .. "Frame", v(size.X + 0.5, size.Y + 0.5, 0.2), frame, colors.dark, DECOR)
	Build.part(root, name, v(size.X, size.Y, 0.06), frame * at(0, 0, -0.13), colors.night, DECOR)
end

local function lounge(root: Instance)
	for _, bench in ClinicLayout.benches do
		Architecture.bench(root, bench, ClinicLayout.benchLength)
		Build.part(root, "Rug", v(10.4, 0.05, 5), bench * at(0, 0.03, -1.4), colors.rug, DECOR)
	end
	-- What the queue is waiting for, over the desk and facing the seats.
	local queue = at(DESK_X, 13.6, -8) * HALF_TURN
	board(root, "QueueBoard", queue, Vector2.new(11, 4.6))
	for _, x in { -4, 4 } do
		local rod = queue * at(x, 2.5 + (TALL - 16.1) / 2, 0)
		Build.part(root, "SignRod", v(0.12, TALL - 16.1, 0.12), rod, colors.steel, DECOR)
	end
	local west = at(-HALL.half.X * 2 + WALL / 2, 0, 15) * CFrame.Angles(0, math.rad(-90), 0)
	Architecture.waterCooler(root, west * at(0, 0, -0.8))

	-- A quiet group in front of the wall of top doctors.
	Architecture.bench(root, at(FAME_X, 0, -7), 9)
	local table2 = at(FAME_X, 0, -11)
	Build.part(root, "Rug", v(11, 0.05, 7), table2 * at(0, 0.03, 1.4), colors.rug, DECOR)
	Build.part(root, "LowTable", v(4, 0.25, 2), table2 * at(0, 1.3, 0), colors.wood)
	Build.part(root, "LowTableFoot", v(3, 1.2, 1.2), table2 * at(0, 0.6, 0), colors.frame)
	Build.part(root, "Magazine", v(0.8, 0.08, 1.1), table2 * at(-0.9, 1.47, 0), colors.teal, DECOR)
	Build.part(root, "Magazine", v(0.8, 0.08, 1.1), table2 * at(0.7, 1.47, 0.1), colors.amber, DECOR)

	for _, place in
		{ { -62, -17.6 }, { -39, -17.6 }, { -25, -17.6 }, { -2.2, -17.6 }, { -40.4, 17.8 }, { -23.4, 17.8 } }
	do
		Architecture.plant(root, place[1], place[2])
	end
	-- Hand rub on both sides of the entrance.
	for _, x in { -38.9, -25.1 } do
		Build.part(root, "RubStand", v(0.24, 3.6, 0.24), at(x, 1.8, 15.4), colors.steel, DECOR)
		Build.part(root, "RubBox", v(0.8, 1.2, 0.6), at(x, 3.9, 15.4), colors.teal, DECOR)
	end
end

local function wallOfFame(root: Instance)
	local wall = at(FAME_X, 0, NORTH) * HALF_TURN
	Architecture.slatPanel(root, wall, Vector2.new(17, 11.4))
	board(root, "FameBoard", wall * at(0, 6, -0.36), Vector2.new(12, 6.4))
	local title =
		Build.part(root, "FameTitle", v(12.5, 1.4, 0.2), wall * at(0, 10.2, -0.36), colors.amber, DECOR)
	Build.sign(title, { "Dokter Teratas", "Top doctors on this server" }, Build.ink(colors.amber))
	Architecture.glow(root, "FameGlow", v(12.5, 0.1, 0.1), wall * at(0, 9.4, -0.4), colors.light)
end

-- A glass window with shelves behind it. Players buy decorations for their room here.
local function pharmacy(root: Instance)
	local hole = Atrium.pharmacyWindow
	local x = HALL.middle.X + hole.x
	local wall = at(HALL.middle.X, 0, HALL.half.Y)
	Architecture.glazing(root, wall, { x = hole.x, width = hole.width, bottom = 5.2, top = hole.top })
	Build.part(
		root,
		"PharmacyCounter",
		v(hole.width + 1, 0.3, 2.4),
		at(x, 3.6, HALL.half.Y),
		colors.stone,
		DECOR
	)
	-- Players cannot climb through the gap over the counter.
	Build.part(
		root,
		"PharmacyStop",
		v(hole.width, 2, 0.4),
		at(x, 4.5, HALL.half.Y),
		colors.glass,
		{ transparency = 1 }
	)
	local shelves = at(x, 0, HALL.half.Y + 7)
	Build.part(root, "ShelfBack", v(16, 8.6, 0.3), shelves * at(0, 4.3, 0.6), colors.wood, DECOR)
	local boxes =
		{ colors.teal, colors.paper, colors.amber, colors.sky, colors.paper, colors.coral, colors.mint }
	for row = 0, 2 do
		local y = 3.4 + row * 1.9
		Build.part(root, "Shelf", v(16, 0.16, 1.4), shelves * at(0, y, 0), colors.wood, DECOR)
		for column = 1, 7 do
			local high = 0.8 + ((column + row * 2) % 3) * 0.3
			local color = boxes[(column + row * 3) % #boxes + 1]
			local place = shelves * at(-8 + column * 2, y + 0.08 + high / 2, 0)
			Build.part(root, "ShelfBox", v(1.3, high, 0.9), place, color, DECOR)
		end
	end
	Architecture.ceilingLight(root, at(x, 0, HALL.half.Y + 5), "Clinical")
	local sign =
		Build.part(root, "PharmacySign", v(14, 1.8, 0.2), at(x, 10.4, SOUTH - 0.12), colors.mint, DECOR)
	Build.sign(sign, { "Apotek & Toko Ruangan", "Pharmacy & room shop" }, Build.ink(colors.mint))
	local spot = Build.part(
		root,
		"ShopSpot",
		Vector3.one,
		at(x, 4.2, SOUTH - 1),
		colors.marker,
		{ transparency = 1, collide = false }
	)
	spot:SetAttribute("Place", "Shop")
end

local function entrance(root: Instance)
	local door = Layout.entranceDoor
	local wide, high = Atrium.entranceWidth, Atrium.entranceHeight
	-- The clients slide these doors open for whoever comes near.
	for _, side in { 1, -1 } do
		local place = at(door + v(side * (wide / 4 + 0.05), high / 2, -0.55))
		local name = if side == 1 then "EntranceRight" else "EntranceLeft"
		local pane = Build.part(root, name, v(wide / 2 + 0.1, high, 0.2), place, colors.glass, DECOR)
		pane.Transparency = 0.6
		local post = at(door + v(side * (wide / 2 + 0.1), high / 2, 0))
		Build.part(root, "EntrancePost", v(0.3, high, WALL + 0.4), post, colors.frame, DECOR)
	end
	-- Patients come and go here, and players stay inside.
	Build.part(
		root,
		"EntranceStop",
		v(wide, 12, 0.4),
		at(door + v(0, 6, 0.6)),
		colors.glass,
		{ transparency = 1 }
	)
	local header = at(door + v(0, high + 0.2, -0.2))
	Build.part(root, "EntranceHeader", v(wide + 0.6, 0.4, WALL + 0.8), header, colors.frame, DECOR)
	Build.part(root, "EntranceMat", v(11, 0.05, 3), at(door + v(0, 0.05, -2.6)), colors.frame, DECOR)
	Architecture.clock(root, at(door + v(0, 11.3, -0.5)))
end

type Row = { text: string, color: Color3, turn: number }

-- One face of the sign in the middle: a line for each wing, with an arrow.
-- `turn` turns the arrow from pointing right, in degrees.
local function directory(root: Instance, frame: CFrame, rows: { Row })
	for index, row in rows do
		local y = ((#rows + 1) / 2 - index) * 1.5
		local plate =
			Build.part(root, "Directory", v(11, 1.4, 0.14), frame * at(0, y, -0.1), row.color, DECOR)
		local ink = Build.ink(row.color)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.Parent = plate
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.16, 0.12)
		label.Size = UDim2.fromScale(0.8, 0.76)
		label.Font = Enum.Font.BuilderSansBold
		label.Text = row.text
		label.TextColor3 = ink
		label.TextScaled = true
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = gui
		Icons.new("next", 40, ink, {
			Position = UDim2.fromOffset(12, 8),
			Rotation = row.turn,
			Parent = gui,
		})
	end
end

local function signs(root: Instance, titles: { Types.Text })
	local middle = at(HALL.middle.X, 13.4, 3)
	local poli = "Poli & Ruang Periksa"
	local tests = "Radiologi, Lab, TTV & APD"
	-- For whoever comes in, and for whoever comes back from diagnostics.
	directory(root, middle * HALF_TURN, {
		{ text = poli, color = colors.sky, turn = 180 },
		{ text = tests, color = colors.blue, turn = -90 },
		{ text = "Sayap Pelatihan OSCE", color = colors.teal, turn = 0 },
		{ text = "IGD", color = colors.coral, turn = 90 },
	})
	directory(root, middle, {
		{ text = "Sayap Pelatihan OSCE", color = colors.teal, turn = 180 },
		{ text = "IGD", color = colors.coral, turn = 180 },
		{ text = "Pintu Keluar", color = colors.dark, turn = -90 },
		{ text = poli, color = colors.sky, turn = 0 },
	})
	for _, x in { -4.6, 4.6 } do
		local rod = middle * at(x, 3 + (TALL - 16.4) / 2, 0)
		Build.part(root, "SignRod", v(0.12, TALL - 16.4, 0.12), rod, colors.steel, DECOR)
	end

	-- The list of stations beside the way to the OSCE rooms.
	local lines = { "Ruang OSCE" }
	for index, title in titles do
		table.insert(lines, `{index}. {title.ID}`)
	end
	local list = at(-WALL / 2 - 0.12, 6, 13) * QUARTER
	Build.part(root, "StationListFrame", v(8, 7.4, 0.14), list, colors.wood, DECOR)
	local sheet = Build.part(root, "StationList", v(7.5, 7, 0.1), list * at(0, 0, -0.1), colors.paper, DECOR)
	Build.sign(sheet, lines, colors.dark)
end

function Atrium.build(root: Instance, titles: { Types.Text })
	desk(root)
	lounge(root)
	wallOfFame(root)
	pharmacy(root)
	entrance(root)
	signs(root, titles)
	for _, x in { -52, HALL.middle.X, -12 } do
		for _, z in { -10, 10 } do
			Architecture.ceilingLight(root, at(x, 0, z), "Atrium", false, TALL)
		end
	end
	-- The only lamp in the hospital that throws shadows.
	Architecture.ceilingLight(root, at(HALL.middle.X, 0, 0), "Atrium", true, TALL)
	for _, side in { { z = SOUTH, turn = 0 }, { z = NORTH, turn = math.pi } } do
		local edge = at(HALL.middle.X, 0, side.z) * CFrame.Angles(0, side.turn, 0)
		Architecture.soffit(root, edge, HALL.half.X * 2, colors.light, TALL)
	end
	for _, x in { -HALL.half.X * 2, -HALL.half.X * 2 + 26, 0 } do
		-- Columns where the wings begin.
		for _, z in { NORTH, SOUTH } do
			local turn = if z < 0 then HALF_TURN else CFrame.new()
			local place = if x == 0 then x - 0.8 elseif x < -60 then x + 0.8 else x
			Architecture.pilaster(root, at(place, 0, z) * turn, TALL)
		end
	end
	Architecture.floorBorder(root, at(HALL.middle), HALL.half * 2, colors.teal)
end

return Atrium
