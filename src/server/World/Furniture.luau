--!strict
-- Furniture and equipment inside the exam rooms, in room coordinates. Parts with a
-- "Target", "Tool", "Item" or "Wash" attribute can be clicked, and "Place" marks a
-- spot where the client adds a "press E" prompt.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Config = require(Shared.Config)
local Figure = require(Shared.Body.Figure)
local Layout = require(Shared.Body.Layout)
local Skeleton = require(Shared.Body.Skeleton)

local colors = Build.colors
local YELLOW = Color3.fromRGB(240, 190, 60)

local Furniture = {}

-- Everything goes here while one room is being furnished.
local model: Model

local function solid(name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	return Build.part(model, name, size, cframe, color)
end

local function decor(name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	return Build.part(model, name, size, cframe, color, { collide = false })
end

local function ball(name: string, size: number, cframe: CFrame, color: Color3): Part
	local options: Build.PartOptions = { shape = Enum.PartType.Ball, collide = false }
	return Build.part(model, name, Vector3.one * size, cframe, color, options)
end

local function column(name: string, wide: number, high: number, cframe: CFrame, color: Color3): Part
	return Build.column(model, name, wide, high, cframe, color)
end

local function clickable(part: Part, attribute: string, value: string)
	part:SetAttribute(attribute, value)
	local detector = Instance.new("ClickDetector")
	detector.MaxActivationDistance = Config.reach
	detector.Parent = part
end

local function spot(name: string, cframe: CFrame)
	local part = decor(name .. "Spot", Vector3.one * 0.5, cframe, colors.marker)
	part.Transparency = 1
	part:SetAttribute("Place", name)
end

local function table4(frame: CFrame, size: Vector3, color: Color3)
	solid("TableTop", Vector3.new(size.X, 0.25, size.Z), frame * CFrame.new(0, size.Y - 0.125, 0), color)
	for _, x in { size.X / 2 - 0.25, 0.25 - size.X / 2 } do
		for _, z in { size.Z / 2 - 0.25, 0.25 - size.Z / 2 } do
			local leg = Vector3.new(0.2, size.Y - 0.25, 0.2)
			solid("TableLeg", leg, frame * CFrame.new(x, leg.Y / 2, z), colors.steel)
		end
	end
end

local function chair(frame: CFrame, color: Color3)
	local seat = Layout.seat
	solid("ChairSeat", Vector3.new(1.9, 0.25, 1.8), frame * CFrame.new(0, seat - 0.125, 0), color)
	local back = frame * CFrame.new(0, seat + 1.15, 0.88) * CFrame.Angles(math.rad(5), 0, 0)
	solid("ChairBack", Vector3.new(1.9, 1.8, 0.2), back, color)
	for _, x in { 0.8, -0.8 } do
		for _, z in { 0.75, -0.75 } do
			local leg = Vector3.new(0.15, seat - 0.2, 0.15)
			solid("ChairLeg", leg, frame * CFrame.new(x, leg.Y / 2, z), colors.steel)
		end
	end
end

local function bed()
	local frame, top = Layout.bed, Layout.bedTop
	solid("BedFrame", Vector3.new(3.4, 0.4, 7.8), frame * CFrame.new(0, top - 0.75, 0), colors.steel)
	solid("Mattress", Vector3.new(3.3, 0.5, 7.6), frame * CFrame.new(0, top - 0.3, 0), colors.mattress)
	solid("Sheet", Vector3.new(3.34, 0.05, 7.2), frame * CFrame.new(0, top - 0.03, 0), colors.sheet)
	decor("Pillow", Vector3.new(2.2, 0.3, 1.2), frame * CFrame.new(0, top + 0.05, 3.05), colors.paper)
	solid("Headboard", Vector3.new(3.4, 1.6, 0.2), frame * CFrame.new(0, top + 0.3, 3.9), colors.wood)
	for _, x in { 1.4, -1.4 } do
		for _, z in { 3.5, -3.5 } do
			local high = top - 0.9
			column("BedLeg", 0.25, high, frame * CFrame.new(x, high / 2, z), colors.steel)
		end
	end
	-- An open curtain in the corner.
	for index = 0, 5 do
		local x = if index % 2 == 0 then -12.3 else -12.05
		decor("Curtain", Vector3.new(0.25, 8, 0.45), CFrame.new(x, 5, 9.2 + index * 0.42), colors.linen)
	end
	decor("CurtainRail", Vector3.new(0.12, 0.12, 9), CFrame.new(-12.2, 9.1, 7), colors.steel)
end

local function handWashing()
	local frame = Layout.sink
	solid("SinkCabinet", Vector3.new(3.2, 2.6, 1.9), frame * CFrame.new(0, 1.3, 0), colors.wood)
	decor("SinkCounter", Vector3.new(3.5, 0.2, 2.1), frame * CFrame.new(0, 2.7, 0), colors.stone)
	local mirror = decor("Mirror", Vector3.new(2.4, 2.6, 0.08), frame * CFrame.new(0, 6, 0.95), colors.glass)
	mirror.Reflectance = 0.3
	decor("SplashBack", Vector3.new(3.4, 1.6, 0.06), frame * CFrame.new(0, 3.7, 0.96), colors.floor)
	local basin = solid("Sink", Vector3.new(2.6, 0.25, 1.5), frame * CFrame.new(0, 2.9, -0.1), colors.steel)
	clickable(basin, "Wash", "Sink")
	decor("Water", Vector3.new(2, 0.06, 1), frame * CFrame.new(0, 3.05, -0.1), colors.glass)
	column("Tap", 0.18, 1, frame * CFrame.new(0, 3.5, 0.6), colors.steel)
	decor("TapSpout", Vector3.new(0.18, 0.18, 0.8), frame * CFrame.new(0, 3.95, 0.25), colors.steel)
	column("Soap", 0.35, 0.7, frame * CFrame.new(1.1, 3.35, 0.4), colors.trim)
	spot("Sink", frame * CFrame.new(0, 3.4, -0.6))

	local pump = Layout.handRub
	clickable(decor("HandRub", Vector3.new(0.8, 1.3, 0.5), pump, colors.trim), "Wash", "HandRub")
	local label = decor("Label", Vector3.new(1.5, 0.5, 0.1), pump * CFrame.new(0, 1.1, 0.1), colors.paper)
	Build.sign(label, { "HANDRUB" }, colors.trim)
	spot("HandRub", pump * CFrame.new(0, 0, -0.4))
end

-- One simple model per tool, lying on the trolley.
local TOOLS: { [string]: (CFrame) -> Part } = {
	Stethoscope = function(frame)
		decor("Tube", Vector3.new(0.12, 0.12, 0.9), frame * CFrame.new(0, 0.1, 0.3), colors.dark)
		return column("Stethoscope", 0.5, 0.2, frame * CFrame.new(0, 0.12, -0.3), colors.steel)
	end,
	Cuff = function(frame)
		ball("Gauge", 0.45, frame * CFrame.new(0.45, 0.25, 0), colors.paper)
		return decor("Cuff", Vector3.new(0.7, 0.4, 0.8), frame * CFrame.new(-0.1, 0.2, 0), colors.dark)
	end,
	Thermometer = function(frame)
		return decor("Thermometer", Vector3.new(0.24, 0.2, 1.1), frame * CFrame.new(0, 0.1, 0), colors.red)
	end,
	Oximeter = function(frame)
		return decor("Oximeter", Vector3.new(0.45, 0.35, 0.65), frame * CFrame.new(0, 0.18, 0), colors.trim)
	end,
	TapeMeasure = function(frame)
		return column("TapeMeasure", 0.75, 0.3, frame * CFrame.new(0, 0.16, 0), YELLOW)
	end,
}

local function trolley(tools: { string })
	if #tools == 0 then
		return
	end
	local frame = Layout.trolley
	local width = math.max(3.2, #tools * 1.25 + 0.6)
	for _, y in { 0.8, 2.9 } do
		solid("TrolleyShelf", Vector3.new(width, 0.16, 1.9), frame * CFrame.new(0, y, 0), colors.steel)
	end
	for _, x in { width / 2 - 0.1, 0.1 - width / 2 } do
		for _, z in { 0.85, -0.85 } do
			column("TrolleyPost", 0.14, 3, frame * CFrame.new(x, 1.5, z), colors.steel)
		end
	end
	for index, name in tools do
		local make = TOOLS[name]
		assert(make, `No model for the tool "{name}" in Furniture.luau`)
		local x = ((#tools + 1) / 2 - index) * 1.25
		clickable(make(frame * CFrame.new(x, 2.98, 0)), "Tool", name)
	end
end

local function target(part: Part)
	clickable(part, "Target", part.Name)
end

local function measuringEquipment()
	-- The display stands beside the patient.
	local scale = Layout.scale
	solid("ScalePlatform", Vector3.new(1.8, 0.35, 1.8), scale * CFrame.new(0, 0.175, 0), colors.dark)
	target(ball("ZeroKnob", 0.5, scale * CFrame.new(0, 0.3, -1.05), colors.red))
	column("ScaleColumn", 0.2, 3.7, scale * CFrame.new(1.35, 1.85, 0.4), colors.steel)
	target(solid("ScaleDisplay", Vector3.new(1.3, 0.8, 0.25), scale * CFrame.new(1.35, 4, 0.3), colors.dark))

	local stadiometer = Layout.stadiometer
	solid("StadiometerBase", Vector3.new(1.8, 0.2, 1.8), stadiometer * CFrame.new(0, 0.1, 0), colors.steel)
	solid("StadiometerPole", Vector3.new(0.6, 7.6, 0.15), stadiometer * CFrame.new(0, 3.9, 0.8), colors.paper)
	for index = 1, 14 do
		local mark = Vector3.new(if index % 2 == 0 then 0.45 else 0.25, 0.05, 0.02)
		decor("Mark", mark, stadiometer * CFrame.new(0, index * 0.5 + 0.2, 0.71), colors.dark)
	end
	target(decor("HeadBar", Vector3.new(1, 0.2, 1.5), stadiometer * CFrame.new(0, 7, 0.05), colors.trim))

	-- The baby scale and the length board share a table.
	local baby = Layout.babyTable
	table4(baby, Vector3.new(2.8, 2.6, 8.6), colors.wood)
	decor("BabyTray", Vector3.new(2, 0.35, 3.2), baby * CFrame.new(0, 2.82, -2.2), colors.paper)
	target(decor("Cloth", Vector3.new(1.7, 0.08, 2.6), baby * CFrame.new(0, 3.02, -2.2), colors.mattress))
	target(
		decor(
			"BabyScaleDisplay",
			Vector3.new(0.3, 0.45, 1.1),
			baby * CFrame.new(-1.2, 2.86, -2.6),
			colors.dark
		)
	)
	target(ball("BabyZero", 0.36, baby * CFrame.new(-1.25, 2.86, -1.5), colors.red))
	decor("Infantometer", Vector3.new(1.7, 0.2, 3.8), baby * CFrame.new(0, 2.75, 1.9), colors.sheet)
	decor("HeadPiece", Vector3.new(1.7, 1, 0.15), baby * CFrame.new(0, 3.2, 3.75), colors.trim)
	target(decor("FootBoard", Vector3.new(1.7, 0.9, 0.2), baby * CFrame.new(0, 3.2, 0.3), colors.trim))
	chair(Layout.guestChair, colors.mattress)
end

local ITEMS: { { name: string, size: Vector3, color: Color3 } } = {
	{ name = "Headcap", size = Vector3.new(1.1, 0.5, 1), color = Color3.fromRGB(120, 180, 215) },
	{ name = "Mask", size = Vector3.new(1, 0.15, 0.7), color = Color3.fromRGB(140, 200, 225) },
	{ name = "Goggles", size = Vector3.new(1.1, 0.4, 0.5), color = Color3.fromRGB(80, 110, 130) },
	{ name = "FaceShield", size = Vector3.new(1.2, 0.12, 1.2), color = Color3.fromRGB(170, 212, 232) },
	{ name = "Apron", size = Vector3.new(1.5, 0.3, 1.3), color = Color3.fromRGB(86, 150, 190) },
	{ name = "Gloves", size = Vector3.new(0.9, 0.14, 0.9), color = Color3.fromRGB(235, 225, 200) },
}

local function protectiveEquipment()
	local frame = Layout.ppeTable
	table4(frame, Vector3.new(12.4, 3, 2.8), colors.aisle)
	for index, item in ITEMS do
		local x = (3.5 - index) * 1.95
		local place = frame * CFrame.new(x, 3.02 + item.size.Y / 2, 0.3)
		clickable(decor(item.name, item.size, place, item.color), "Item", item.name)
	end
	-- The pack lies in front of the gloves and must be opened first.
	target(
		decor("GlovePack", Vector3.new(1.3, 0.1, 0.7), frame * CFrame.new(-4.875, 3.05, -0.85), colors.trim)
	)
	column("WasteBin", 1.6, 2.2, frame * CFrame.new(8, 1.1, 5), YELLOW)
end

local function consultationDesk()
	local desk = Layout.chair * CFrame.new(0, 0, -3)
	table4(desk, Vector3.new(5.4, 2.6, 2.4), colors.wood)
	decor("Notes", Vector3.new(0.9, 0.05, 1.2), desk * CFrame.new(0.6, 2.62, -0.3), colors.paper)
	chair(Layout.chair, colors.mattress)
	chair(desk * CFrame.new(0, 0, -2.6) * CFrame.Angles(0, math.pi, 0), colors.dark)
end

local function examiner()
	local frame = Layout.examiner
	local figure =
		Figure.new(model, "Examiner", { top = colors.coat, bottom = colors.dark, longSleeves = true })
	-- Both hands hold the clipboard.
	local shape = Skeleton.shape("Stand")
	local pose = table.clone(shape.pose)
	pose.RightUpperArm = Vector3.new(20, 0, 8)
	pose.LeftUpperArm = Vector3.new(20, 0, -8)
	pose.RightForearm = Vector3.new(80, 0, -20)
	pose.LeftForearm = Vector3.new(80, 0, 20)
	figure:pose(frame, { root = shape.root, pose = pose })
	local board = frame * CFrame.new(0, 3.95, -1.35) * CFrame.Angles(math.rad(25), 0, 0)
	decor("Clipboard", Vector3.new(1, 0.08, 1.3), board, colors.wood)
	decor("ClipboardPaper", Vector3.new(0.85, 0.04, 1.1), board * CFrame.new(0, 0.06, 0), colors.paper)
	spot("Examiner", frame * CFrame.new(0, 3.6, -0.8))
end

-- An examination couch: metal frame, padded top, pillow and a roll of paper.
local function couch(frame: CFrame)
	solid("CouchBase", Vector3.new(2.6, 0.5, 6.6), frame * CFrame.new(0, 1.35, 0), colors.steel)
	for _, x in { 1.1, -1.1 } do
		for _, z in { 3, -3 } do
			column("CouchLeg", 0.24, 1.1, frame * CFrame.new(x, 0.55, z), colors.steel)
		end
	end
	decor("CouchShelf", Vector3.new(2.2, 0.12, 5.6), frame * CFrame.new(0, 0.5, 0), colors.frame)
	solid("Couch", Vector3.new(3.2, 0.5, 7.4), frame * CFrame.new(0, 1.85, 0), colors.mattress)
	decor("CouchPaper", Vector3.new(2, 0.03, 7.3), frame * CFrame.new(0, 2.11, 0), colors.paper)
	decor("Pillow", Vector3.new(2.2, 0.3, 1.2), frame * CFrame.new(0, 2.2, 2.8), colors.sheet)
end

-- A cabinet with glass doors, open towards the frame's -Z. `size` is its outside.
local function cabinet(frame: CFrame, size: Vector3, color: Color3)
	local x, y, z = size.X, size.Y, size.Z
	solid("CabinetBack", Vector3.new(x, y, 0.15), frame * CFrame.new(0, y / 2, z / 2 - 0.08), color)
	for _, side in { 1, -1 } do
		solid(
			"CabinetSide",
			Vector3.new(0.15, y, z),
			frame * CFrame.new(side * (x / 2 - 0.08), y / 2, 0),
			color
		)
		local door = Vector3.new(x / 2 - 0.12, y - 0.4, 0.08)
		local glass =
			decor("CabinetDoor", door, frame * CFrame.new(side * x / 4, y / 2, -z / 2 + 0.06), colors.glass)
		glass.Transparency = 0.55
		local handle = frame * CFrame.new(side * 0.22, y / 2, -z / 2 - 0.02)
		decor("CabinetHandle", Vector3.new(0.08, 0.9, 0.1), handle, colors.steel)
	end
	for shelf = 0, 3 do
		local high = 0.1 + shelf * (y - 0.2) / 3
		decor("CabinetShelf", Vector3.new(x - 0.2, 0.12, z - 0.1), frame * CFrame.new(0, high, 0), color)
		if shelf < 3 then
			for index, tint in { colors.teal, colors.paper, colors.blue } do
				local box = Vector3.new(x / 5, 0.7, z / 2)
				local place = frame * CFrame.new((index - 2) * x / 3.6, high + 0.42, 0.1)
				decor("Supplies", box, place, if shelf % 2 == 0 then tint else colors.linen)
			end
		end
	end
end

-- Runs `place`, which puts things around the origin, and moves them all to `frame`.
function Furniture.furnish(parent: Instance, frame: CFrame, place: () -> ())
	model = Instance.new("Model")
	model.Name = "Furniture"
	place()
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CFrame = frame * part.CFrame
		end
	end
	model.Parent = parent
end

-- `tools` are the ones to pick up in this room.
function Furniture.build(
	parent: Instance,
	station: string,
	frame: CFrame,
	tools: { string },
	noPatient: boolean
)
	Furniture.furnish(parent, frame, function()
		if station == "PPE" then
			protectiveEquipment()
		elseif Layout.hasChair(station) then
			consultationDesk()
		elseif not noPatient then
			bed()
		end
		if station == "Anthropometry" then
			measuringEquipment()
		end
		handWashing()
		trolley(tools)
		examiner()
	end)
end

-- For other rooms. Only inside `furnish`.
Furniture.kit = {
	solid = solid,
	decor = decor,
	ball = ball,
	column = column,
	clickable = clickable,
	spot = spot,
	table4 = table4,
	chair = chair,
	handWashing = handWashing,
	couch = couch,
	cabinet = cabinet,
}

return Furniture
