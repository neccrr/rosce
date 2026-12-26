--!strict
-- Draws an X-ray film or a head CT out of plain frames, on the tablet or on the radiology wall.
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

local function chest(view: Instance, film: string)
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

	for index, spot in FILMS[film] do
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
end

local function bone(view: Instance, x: number, y: number, w: number, h: number, order: number, turn: number?)
	shape(view, x, y, w, h, {
		BackgroundColor3 = BONE,
		BackgroundTransparency = 0.12,
		Rotation = turn or 0,
		ZIndex = order,
	})
	-- The marrow is a little darker than the edge.
	shape(view, x, y, w * 0.6, h * 0.9, {
		BackgroundColor3 = TISSUE,
		BackgroundTransparency = 0.45,
		Rotation = turn or 0,
		ZIndex = order + 1,
	})
end

-- A right knee from the front, worn on the inner side.
local function knee(view: Instance)
	shape(view, 0.5, 0.5, 0.78, 1.3, { BackgroundColor3 = TISSUE, BackgroundTransparency = 0.6 })
	bone(view, 0.5, 0.17, 0.26, 0.56, 2)
	bone(view, 0.37, 0.43, 0.27, 0.17, 4)
	bone(view, 0.63, 0.45, 0.27, 0.17, 4)
	bone(view, 0.5, 0.86, 0.26, 0.6, 2)
	bone(view, 0.5, 0.6, 0.56, 0.13, 4, 2)
	bone(view, 0.24, 0.86, 0.09, 0.52, 2)
	-- Bony spurs at the edges of the joint.
	bone(view, 0.785, 0.52, 0.09, 0.04, 6, 28)
	bone(view, 0.79, 0.585, 0.09, 0.035, 6, -24)
	bone(view, 0.225, 0.5, 0.06, 0.03, 6, -28)
end

-- A right ankle from the front.
local function ankle(view: Instance, broken: boolean)
	shape(view, 0.5, 0.45, 0.66, 1.2, { BackgroundColor3 = TISSUE, BackgroundTransparency = 0.6 })
	bone(view, 0.55, 0.26, 0.24, 0.72, 2)
	bone(view, 0.56, 0.58, 0.36, 0.12, 4)
	bone(view, 0.71, 0.65, 0.1, 0.16, 6)
	bone(view, 0.55, 0.73, 0.32, 0.14, 4)
	bone(view, 0.54, 0.9, 0.4, 0.2, 2)
	if broken then
		bone(view, 0.32, 0.26, 0.1, 0.62, 6)
		-- The lower piece has slipped outwards.
		bone(view, 0.285, 0.66, 0.13, 0.2, 6, 8)
		shape(view, 0.305, 0.56, 0.24, 0.022, { BackgroundColor3 = BLACK, Rotation = -32, ZIndex = 9 })
	else
		bone(view, 0.32, 0.34, 0.1, 0.78, 6)
		bone(view, 0.32, 0.67, 0.13, 0.18, 8)
	end
end

-- One slice of a head CT without bleeding.
local function head(view: Instance)
	shape(view, 0.5, 0.5, 0.78, 0.86, { BackgroundColor3 = BONE })
	shape(view, 0.5, 0.5, 0.7, 0.79, { BackgroundColor3 = TISSUE, ZIndex = 2 })
	for index = 0, 5 do
		local y = 0.2 + index * 0.12
		for side, x in { 0.24, 0.76 } do
			shape(view, x, y, 0.13, 0.012, {
				BackgroundColor3 = LUNG,
				BackgroundTransparency = 0.45,
				Rotation = if side == 1 then 20 else -20,
				ZIndex = 3,
			})
		end
	end
	shape(view, 0.5, 0.5, 0.008, 0.78, { BackgroundColor3 = BONE, BackgroundTransparency = 0.5, ZIndex = 3 })
	for side, x in { 0.44, 0.56 } do
		shape(view, x, 0.42, 0.065, 0.2, {
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.2,
			Rotation = if side == 1 then -16 else 16,
			ZIndex = 4,
		})
		shape(view, if side == 1 then 0.41 else 0.59, 0.62, 0.05, 0.13, {
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 0.3,
			Rotation = if side == 1 then 18 else -18,
			ZIndex = 4,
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
	if film == "knee" then
		knee(view)
	elseif film == "ankle" or film == "ankle_broken" then
		ankle(view, film == "ankle_broken")
	elseif film == "head" then
		head(view)
	else
		assert(FILMS[film], `Unknown film "{film}"`)
		chest(view, film)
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
