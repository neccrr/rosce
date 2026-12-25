--!strict
-- Makes a person out of plain parts on top of the Skeleton, and moves them.

local Build = require(script.Parent.Build)
local Skeleton = require(script.Parent.Skeleton)

export type Look = {
	top: Color3,
	bottom: Color3,
	longSleeves: boolean?,
	female: boolean?,
	skin: Color3?,
	hair: Color3?,
	scale: number?,
	bigHead: boolean?,
}

type Piece = { part: Part, bone: string, offset: CFrame }

local Figure = {}
Figure.__index = Figure

export type Figure = typeof(setmetatable(
	{} :: {
		model: Model,
		pieces: { Piece },
		scale: number,
		anchor: CFrame,
		solved: { [string]: CFrame },
		look: Look,
	},
	Figure
))

local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

function Figure.new(parent: Instance, name: string, look: Look): Figure
	local model = Instance.new("Model")
	model.Name = name
	local scale = look.scale or 1
	local colors = Build.colors
	local skin = look.skin or colors.skin
	local hair = look.hair or colors.hair
	local pieces: { Piece } = {}

	local function add(
		bone: string,
		partName: string,
		size: Vector3,
		offset: CFrame,
		color: Color3,
		shape: Enum.PartType?
	)
		local part = Build.part(
			model,
			partName,
			size * scale,
			CFrame.new(),
			color,
			{ shape = shape or Enum.PartType.Block, collide = false }
		)
		local scaled = CFrame.new(offset.Position * scale) * (offset - offset.Position)
		table.insert(pieces, { part = part, bone = bone, offset = scaled })
	end
	local function ball(bone: string, partName: string, size: number, x: number, y: number, z: number, color)
		add(bone, partName, Vector3.one * size, CFrame.new(x, y, z), color, Enum.PartType.Ball)
	end
	local function rod(bone: string, partName: string, wide: number, long: number, y: number, color)
		local offset = CFrame.new(0, y, 0) * UPRIGHT
		add(bone, partName, Vector3.new(long, wide, wide), offset, color, Enum.PartType.Cylinder)
	end

	-- Torso. The points in Points.luau lie just in front of these.
	add("Torso", "Hips", Vector3.new(1.62, 0.62, 0.88), CFrame.new(0, 0.02, 0), look.bottom)
	add("Torso", "Belly", Vector3.new(1.46, 0.95, 0.8), CFrame.new(0, 0.7, 0), look.top)
	add("Torso", "Ribs", Vector3.new(1.72, 1.15, 0.9), CFrame.new(0, 1.65, 0), look.top)
	rod("Torso", "Neck", 0.46, 0.4, 2.35, skin)

	local head = if look.bigHead then 1.32 else 1.08
	local middle = head / 2
	ball("Head", "Head", head, 0, middle, 0, skin)
	ball("Head", "Hair", head * 1.05, 0, middle + 0.09, 0.1, hair)
	if look.female then
		add("Head", "LongHair", Vector3.new(0.86, 1, 0.34), CFrame.new(0, 0.18, 0.42), hair)
	end
	for _, x in { 0.19, -0.19 } do
		ball("Head", "Eye", 0.11, x, middle + 0.02, -head * 0.455, colors.dark)
	end
	ball("Head", "Nose", 0.14, 0, middle - 0.1, -head * 0.49, skin)

	for _, side in { "Right", "Left" } do
		local sign = if side == "Right" then 1 else -1
		local sleeve = if look.longSleeves then look.top else skin
		ball(side .. "UpperArm", side .. "Shoulder", 0.62, 0, 0, 0, look.top)
		rod(side .. "UpperArm", side .. "Sleeve", 0.52, 0.6, -0.3, look.top)
		rod(side .. "UpperArm", side .. "UpperArm", 0.43, 0.95, -0.5, sleeve)
		ball(side .. "Forearm", side .. "Elbow", 0.43, 0, 0, 0, sleeve)
		rod(side .. "Forearm", side .. "Forearm", 0.38, 0.95, -0.47, sleeve)
		add(side .. "Hand", side .. "Hand", Vector3.new(0.36, 0.4, 0.17), CFrame.new(0, -0.2, 0), skin)
		add(side .. "Hand", side .. "Fingers", Vector3.new(0.32, 0.26, 0.12), CFrame.new(0, -0.5, 0), skin)
		add(
			side .. "Thumb",
			side .. "Thumb",
			Vector3.new(0.12, 0.3, 0.12),
			CFrame.new(-0.06 * sign, -0.12, 0),
			skin
		)
		ball(side .. "Thigh", side .. "HipJoint", 0.76, 0, 0, 0, look.bottom)
		rod(side .. "Thigh", side .. "Thigh", 0.7, 1.2, -0.6, look.bottom)
		ball(side .. "Shin", side .. "Knee", 0.62, 0, 0, 0, look.bottom)
		rod(side .. "Shin", side .. "Shin", 0.54, 1.1, -0.55, look.bottom)
		add(side .. "Foot", side .. "Foot", Vector3.new(0.5, 0.26, 1), CFrame.new(0, -0.05, -0.22), skin)
	end

	model.Parent = parent
	local self = setmetatable({
		model = model,
		pieces = pieces,
		scale = scale,
		anchor = CFrame.new(),
		solved = {},
		look = look,
	}, Figure)
	self:pose(CFrame.new(), Skeleton.shape("Stand"))
	return self
end

function Figure.pose(self: Figure, anchor: CFrame, placement: Skeleton.Placement)
	self.anchor = anchor
	for name, joint in Skeleton.solve(placement) do
		self.solved[name] = anchor * CFrame.new(joint.Position * self.scale) * (joint - joint.Position)
	end
	for _, piece in self.pieces do
		piece.part.CFrame = self.solved[piece.bone] * piece.offset
	end
end

-- The world position of a point given as a bone and an offset.
function Figure.at(self: Figure, bone: string, offset: Vector3): CFrame
	return self.solved[bone] * CFrame.new(offset * self.scale)
end

local TOP_PARTS = { "Belly", "Ribs", "RightShoulder", "LeftShoulder", "RightSleeve", "LeftSleeve" }
local LOWER_LEGS = { "RightShin", "LeftShin", "RightKnee", "LeftKnee" }
local ARMS = { "RightSleeve", "LeftSleeve" }

-- Opens the clothes that the examination needs. A vest and shorts always stay on.
function Figure.setCovered(self: Figure, clothing: string?, covered: boolean)
	local skin = self.look.skin or Build.colors.skin
	local function paint(names: { string }, color: Color3)
		for _, name in names do
			local part = self.model:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				part.Color = color
			end
		end
	end
	paint(TOP_PARTS, self.look.top)
	paint(LOWER_LEGS, self.look.bottom)
	if covered then
		return
	elseif clothing == "top" then
		paint(TOP_PARTS, Build.colors.vest)
		paint(ARMS, skin)
	elseif clothing == "arm" then
		paint(ARMS, skin)
	elseif clothing == "leg" then
		paint(LOWER_LEGS, skin)
	end
end

function Figure.destroy(self: Figure)
	self.model:Destroy()
end

return Figure
