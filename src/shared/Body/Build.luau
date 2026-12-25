--!strict
-- Small helpers for building the world out of plain parts.

local Build = {}

Build.colors = {
	floor = Color3.fromRGB(222, 229, 232),
	aisle = Color3.fromRGB(196, 214, 220),
	ceiling = Color3.fromRGB(250, 250, 250),
	light = Color3.fromRGB(255, 253, 244),
	glass = Color3.fromRGB(170, 212, 232),
	wood = Color3.fromRGB(190, 150, 110),
	leaf = Color3.fromRGB(74, 140, 92),
	sheet = Color3.fromRGB(236, 243, 247),
	mattress = Color3.fromRGB(120, 176, 196),
	red = Color3.fromRGB(200, 60, 56),
	vest = Color3.fromRGB(244, 244, 240),
	wall = Color3.fromRGB(245, 247, 248),
	trim = Color3.fromRGB(15, 118, 110),
	steel = Color3.fromRGB(176, 186, 194),
	dark = Color3.fromRGB(40, 54, 68),
	paper = Color3.fromRGB(255, 255, 255),
	marker = Color3.fromRGB(20, 160, 150),
	skin = Color3.fromRGB(214, 170, 136),
	hair = Color3.fromRGB(45, 36, 32),
	gown = Color3.fromRGB(150, 190, 214),
	coat = Color3.fromRGB(250, 250, 250),
	trousers = Color3.fromRGB(70, 88, 110),
}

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
	part.Material = settings.material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Shape = settings.shape or Enum.PartType.Block
	part.Transparency = settings.transparency or 0
	part.CanCollide = settings.collide ~= false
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
