--!strict
-- A simple standing person made of parts, facing the frame's front (-Z), feet at
-- the frame's origin. Regions.luau depends on these measurements.

local Build = require(script.Parent.Build)

export type Outfit = { top: Color3, bottom: Color3, sleeves: boolean }

local Figure = {}

function Figure.build(parent: Instance, name: string, frame: CFrame, outfit: Outfit): Model
	local model = Instance.new("Model")
	model.Name = name
	local colors = Build.colors

	local function block(partName: string, size: Vector3, x: number, y: number, color: Color3): Part
		return Build.part(model, partName, size, frame * CFrame.new(x, y, 0), color, { collide = false })
	end

	for side, x in { Right = 0.45, Left = -0.45 } :: { [string]: number } do
		Build.column(model, side .. "Leg", 0.76, 2.4, frame * CFrame.new(x, 1.3, 0), outfit.bottom)
		block(side .. "Foot", Vector3.new(0.6, 0.2, 1), x, 0.1, colors.skin)
		local armColor = if outfit.sleeves then outfit.top else colors.skin
		local armX = x / 0.45 * 1.2
		Build.column(model, side .. "Arm", 0.44, 2, frame * CFrame.new(armX, 3.7, 0), armColor)
		Build.part(
			model,
			side .. "Shoulder",
			Vector3.one * 0.62,
			frame * CFrame.new(armX * 0.92, 4.65, 0),
			outfit.top,
			{ shape = Enum.PartType.Ball, collide = false }
		)
		Build.part(
			model,
			side .. "Hand",
			Vector3.one * 0.46,
			frame * CFrame.new(armX, 2.6, 0),
			colors.skin,
			{ shape = Enum.PartType.Ball, collide = false }
		)
	end

	block("Pelvis", Vector3.new(1.75, 0.8, 0.95), 0, 2.7, outfit.bottom)
	block("Abdomen", Vector3.new(1.55, 0.75, 0.85), 0, 3.45, outfit.top)
	block("Chest", Vector3.new(1.85, 1.1, 0.95), 0, 4.35, outfit.top)
	Build.column(model, "Neck", 0.42, 0.4, frame * CFrame.new(0, 5.05, 0), colors.skin)
	local head = Build.part(
		model,
		"Head",
		Vector3.one * 1.05,
		frame * CFrame.new(0, 5.65, 0),
		colors.skin,
		{ shape = Enum.PartType.Ball, collide = false }
	)
	Build.part(
		model,
		"Hair",
		Vector3.one * 1.1,
		frame * CFrame.new(0, 5.75, 0.09),
		colors.hair,
		{ shape = Enum.PartType.Ball, collide = false }
	)
	for _, x in { 0.18, -0.18 } do
		Build.part(
			model,
			"Eye",
			Vector3.one * 0.1,
			frame * CFrame.new(x, 5.65, -0.5),
			colors.dark,
			{ shape = Enum.PartType.Ball, collide = false }
		)
	end

	model.PrimaryPart = head
	model.Parent = parent
	return model
end

return Figure
