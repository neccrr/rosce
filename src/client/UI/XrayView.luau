--!strict
-- Draws a chest X-ray out of plain frames, on the tablet or on the radiology wall.
-- As on a real film, the patient's right side is on the left of the picture.

local Make = require(script.Parent.Make)

type Spot = { x: number, y: number, size: number, tall: number?, strength: number, hollow: boolean? }

local FILMS: { [string]: { Spot } } = {
	clear = {},
	cavity = {
		{ x = 0.3, y = 0.24, size = 0.2, strength = 0.75 },
		{ x = 0.29, y = 0.23, size = 0.09, strength = 1, hollow = true },
	},
	cavities = {
		{ x = 0.3, y = 0.24, size = 0.2, strength = 0.75 },
		{ x = 0.29, y = 0.23, size = 0.09, strength = 1, hollow = true },
		{ x = 0.69, y = 0.26, size = 0.18, strength = 0.7 },
		{ x = 0.7, y = 0.25, size = 0.07, strength = 1, hollow = true },
		{ x = 0.33, y = 0.42, size = 0.13, strength = 0.4 },
	},
	nodes = {
		{ x = 0.41, y = 0.42, size = 0.12, strength = 0.85 },
		{ x = 0.39, y = 0.5, size = 0.09, strength = 0.75 },
	},
	lobar = { { x = 0.3, y = 0.64, size = 0.24, tall = 0.24, strength = 0.85 } },
	bilateral = {
		{ x = 0.3, y = 0.62, size = 0.24, tall = 0.28, strength = 0.85 },
		{ x = 0.72, y = 0.6, size = 0.2, tall = 0.28, strength = 0.8 },
	},
	mass = { { x = 0.71, y = 0.38, size = 0.14, strength = 1 } },
}

local BLACK = Color3.fromRGB(8, 12, 18)
local LUNG = Color3.fromRGB(26, 34, 44)
local TISSUE = Color3.fromRGB(104, 118, 132)
local BONE = Color3.fromRGB(196, 208, 218)

local XrayView = {}

local function shape(parent: Instance, x: number, y: number, w: number, h: number, props: { [string]: any })
	local settings: { [string]: any } = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		Parent = parent,
	}
	for name, value in props do
		settings[name] = value
	end
	return Make.new("Frame", settings, { Make.new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
end

-- Fades from its middle, so it has no hard edge: several layers of growing size.
local function shadow(parent: Instance, spot: Spot, order: number)
	local layers = if spot.hollow then 2 else 5
	for layer = 1, layers do
		local share = 1.25 - layer * (0.75 / layers)
		shape(parent, spot.x, spot.y, spot.size * share, (spot.tall or spot.size) * share * 0.86, {
			BackgroundColor3 = if spot.hollow then LUNG else BONE,
			BackgroundTransparency = 1 - spot.strength * (if spot.hollow then 0.6 else 0.26),
			ZIndex = order,
		})
	end
end

-- Fills `parent`, which should be about 6 wide and 7 high.
function XrayView.render(parent: Instance, film: string): any
	local view = Make.new("Frame", {
		Name = "Film",
		BackgroundColor3 = BLACK,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 1),
		Parent = parent,
	}, { Make.corner(8) })

	-- Shoulders, chest and neck.
	shape(view, 0.5, 0.62, 0.9, 1.05, { BackgroundColor3 = TISSUE, BackgroundTransparency = 0.25 })
	shape(view, 0.5, 0.04, 0.24, 0.3, { BackgroundColor3 = TISSUE, BackgroundTransparency = 0.25 })
	for _, x in { 0.3, 0.7 } do
		shape(view, x, 0.43, 0.32, 0.68, { BackgroundColor3 = LUNG, ZIndex = 2 })
	end
	-- Belly, with the liver's dome a little higher.
	shape(view, 0.3, 0.88, 0.46, 0.36, { BackgroundColor3 = TISSUE, ZIndex = 3 })
	shape(view, 0.7, 0.91, 0.46, 0.36, { BackgroundColor3 = TISSUE, ZIndex = 3 })
	-- Spine and heart.
	shape(view, 0.5, 0.5, 0.09, 1.1, { BackgroundColor3 = BONE, BackgroundTransparency = 0.45, ZIndex = 3 })
	shape(view, 0.57, 0.58, 0.26, 0.3, { BackgroundColor3 = BONE, BackgroundTransparency = 0.25, ZIndex = 4 })
	shape(view, 0.5, 0.33, 0.13, 0.26, { BackgroundColor3 = BONE, BackgroundTransparency = 0.4, ZIndex = 4 })

	for index, spot in FILMS[film] or {} do
		shadow(view, spot, 4 + index)
	end

	-- Ribs and collarbones over everything.
	for index = 1, 8 do
		local y = 0.14 + index * 0.075
		for side, x in { 0.3, 0.7 } do
			shape(view, x, y, 0.33, 0.016, {
				BackgroundColor3 = BONE,
				BackgroundTransparency = 0.72,
				Rotation = if side == 1 then -14 else 14,
				ZIndex = 12,
			})
		end
	end
	for side, x in { 0.29, 0.71 } do
		shape(view, x, 0.13, 0.38, 0.028, {
			BackgroundColor3 = BONE,
			BackgroundTransparency = 0.35,
			Rotation = if side == 1 then 9 else -9,
			ZIndex = 12,
		})
	end
	Make.new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.03, 0.02),
		Size = UDim2.fromScale(0.1, 0.08),
		Font = Enum.Font.BuilderSansBold,
		Text = "R",
		TextColor3 = BONE,
		TextScaled = true,
		ZIndex = 13,
		Parent = view,
	})
	return view
end

return XrayView
