--!strict
-- Small helpers for building the world out of plain parts.

local Build = {}

Build.colors = {
	floor = Color3.fromRGB(246, 250, 255),
	aisle = Color3.fromRGB(203, 220, 228),
	ceiling = Color3.fromRGB(252, 252, 250),
	light = Color3.fromRGB(255, 253, 244),
	glass = Color3.fromRGB(170, 212, 232),
	wood = Color3.fromRGB(237, 206, 164), -- the oak picture darkens it to #B98B63
	slats = Color3.fromRGB(255, 240, 220),
	leaf = Color3.fromRGB(74, 140, 92),
	tile = Color3.fromRGB(250, 253, 254),
	sheet = Color3.fromRGB(236, 243, 247),
	mattress = Color3.fromRGB(104, 164, 182),
	red = Color3.fromRGB(200, 60, 56),
	vest = Color3.fromRGB(244, 244, 240),
	wall = Color3.fromRGB(239, 236, 230),
	trim = Color3.fromRGB(15, 118, 110),
	steel = Color3.fromRGB(203, 213, 225),
	dark = Color3.fromRGB(40, 54, 68),
	paper = Color3.fromRGB(255, 255, 255),
	marker = Color3.fromRGB(20, 160, 150),
	skin = Color3.fromRGB(214, 170, 136),
	hair = Color3.fromRGB(45, 36, 32),
	gown = Color3.fromRGB(150, 190, 214),
	coat = Color3.fromRGB(250, 250, 250),
	trousers = Color3.fromRGB(70, 88, 110),
	frame = Color3.fromRGB(58, 74, 88),
	stone = Color3.fromRGB(214, 210, 202),
	linen = Color3.fromRGB(232, 226, 214),
	rug = Color3.fromRGB(150, 184, 180),
	lawn = Color3.fromRGB(112, 158, 88),
	bark = Color3.fromRGB(112, 84, 62),
	asphalt = Color3.fromRGB(86, 92, 100),
	night = Color3.fromRGB(14, 24, 34),
	screen = Color3.fromRGB(125, 211, 252),
	-- The colour of a part of the hospital: on its floor, door and signs.
	teal = Color3.fromRGB(13, 148, 136),
	sky = Color3.fromRGB(14, 165, 233), -- exam rooms
	blue = Color3.fromRGB(37, 99, 235), -- X-ray, laboratory and vital signs
	mint = Color3.fromRGB(20, 184, 166), -- protective equipment
	amber = Color3.fromRGB(245, 158, 11), -- take care
	coral = Color3.fromRGB(239, 68, 68), -- emergencies
	-- The lights over the exam rooms: free, in use, and a patient is waiting.
	free = Color3.fromRGB(16, 185, 129),
	used = Color3.fromRGB(56, 189, 248),
	waiting = Color3.fromRGB(251, 191, 36),
}

-- What each colour is made of. Everything else is smooth plastic.
local MATERIALS: { [string]: Enum.Material } = {}
local madeOf: { [string]: Enum.Material } = {
	floor = Enum.Material.CeramicTiles,
	aisle = Enum.Material.Marble,
	ceiling = Enum.Material.Plaster,
	glass = Enum.Material.Glass,
	wood = Enum.Material.Wood,
	leaf = Enum.Material.Grass,
	sheet = Enum.Material.Fabric,
	mattress = Enum.Material.Leather,
	steel = Enum.Material.Metal,
	stone = Enum.Material.Marble, -- Roblox draws granite nearly black
	rug = Enum.Material.Carpet,
	lawn = Enum.Material.Grass,
	bark = Enum.Material.Wood,
	slats = Enum.Material.WoodPlanks,
	asphalt = Enum.Material.Asphalt,
	tile = Enum.Material.CeramicTiles,
}
-- The pictures on top of them, from src/materials. Each goes with exactly one material.
local VARIANTS: { [string]: string } = {}
local pictured: { [string]: string } = {
	floor = "HospitalTerrazzo",
	ceiling = "HospitalCeiling",
	wood = "HospitalOak",
	slats = "HospitalOakSlats",
	tile = "HospitalWallTile",
}
for name, material in madeOf do
	local key = (Build.colors :: any)[name]:ToHex()
	MATERIALS[key] = material
	VARIANTS[key] = pictured[name]
end

export type PartOptions = {
	shape: Enum.PartType?,
	transparency: number?,
	collide: boolean?,
	material: Enum.Material?,
}

function Build.part(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	options: PartOptions?
): Part
	local settings: PartOptions = options or {}
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	local key = color:ToHex()
	part.Material = settings.material or MATERIALS[key] or Enum.Material.SmoothPlastic
	if not settings.material then
		part.MaterialVariant = VARIANTS[key] or ""
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Shape = settings.shape or Enum.PartType.Block
	part.Transparency = settings.transparency or 0
	part.CanCollide = settings.collide ~= false
	part.CanTouch = false -- nothing in the hospital reacts to being touched
	-- Small things cast no shadow, which keeps phones fast.
	part.CastShadow = part.CanCollide and part.Transparency < 1
	part.Parent = parent
	return part
end

-- An upright cylinder. Roblox cylinders lie along X, so this one is turned.
function Build.column(
	parent: Instance,
	name: string,
	diameter: number,
	height: number,
	cframe: CFrame,
	color: Color3
): Part
	return Build.part(
		parent,
		name,
		Vector3.new(height, diameter, diameter),
		cframe * CFrame.Angles(0, 0, math.rad(90)),
		color,
		{ shape = Enum.PartType.Cylinder, collide = false }
	)
end

-- Black or white, whichever can be read on `color`.
function Build.ink(color: Color3): Color3
	local light = color.R * 0.3 + color.G * 0.59 + color.B * 0.11
	return if light > 0.6 then Build.colors.night else Build.colors.paper
end

-- A picture on the front (-Z) face of a part.
function Build.picture(part: Part, id: string)
	local decal = Instance.new("Decal")
	decal.Face = Enum.NormalId.Front
	decal.Texture = id
	decal.Parent = part
end

-- Text on the front (-Z) face of a part.
function Build.sign(part: Part, lines: { string }, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = part
	for index, line in lines do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1 / #lines)
		label.Position = UDim2.fromScale(0, (index - 1) / #lines)
		label.Font = if index == 1 then Enum.Font.BuilderSansBold else Enum.Font.BuilderSans
		label.Text = line
		label.TextColor3 = color
		label.TextScaled = true
		label.Parent = gui
	end
end

return Build
