--!strict
-- A hospital patient as an R15 character: the standard part and joint names, a Humanoid
-- and an anchored HumanoidRootPart. Built from plain parts, so no asset has to load.
-- RigMotion moves it, and also moves any other R15 model with the same joint names.

export type Look = {
	top: Color3,
	bottom: Color3,
	skin: Color3,
	hair: Color3,
	female: boolean,
	scale: number,
	bigHead: boolean,
}

type Limb = {
	name: string,
	size: Vector3,
	position: Vector3, -- the middle, from the floor, for a grown-up
	color: "skin" | "top" | "bottom" | "shoe",
	joint: string,
	parent: string,
	pivot: Vector3, -- where the joint turns
}

local ROOT_HEIGHT = 3.4 -- the middle of the root part above the floor
local SHOE = Color3.fromRGB(45, 52, 64)
local DARK = Color3.fromRGB(32, 32, 38)
local LIP = Color3.fromRGB(150, 82, 74)

local v = Vector3.new

local LIMBS: { Limb } = {
	{
		name = "LowerTorso",
		size = v(1.7, 0.45, 0.9),
		position = v(0, 2.85, 0),
		color = "bottom",
		joint = "Root",
		parent = "HumanoidRootPart",
		pivot = v(0, 2.7, 0),
	},
	{
		name = "UpperTorso",
		size = v(1.8, 1.55, 0.95),
		position = v(0, 3.82, 0),
		color = "top",
		joint = "Waist",
		parent = "LowerTorso",
		pivot = v(0, 3.05, 0),
	},
	{
		name = "Head",
		size = v(1.15, 1.2, 1.15),
		position = v(0, 5.24, 0),
		color = "skin",
		joint = "Neck",
		parent = "UpperTorso",
		pivot = v(0, 4.6, 0),
	},
}
for _, side in { "Left", "Right" } do
	local x = if side == "Left" then -1 else 1
	local function add(
		name: string,
		size: Vector3,
		position: Vector3,
		color: any,
		joint: string,
		parent: string,
		pivot: Vector3
	)
		table.insert(LIMBS, {
			name = side .. name,
			size = size,
			position = position,
			color = color,
			joint = side .. joint,
			parent = parent,
			pivot = pivot,
		})
	end
	local arm, leg = 1.28 * x, 0.45 * x
	add("UpperArm", v(0.72, 1.1, 0.78), v(arm, 4, 0), "top", "Shoulder", "UpperTorso", v(arm, 4.35, 0))
	add("LowerArm", v(0.64, 1.05, 0.7), v(arm, 3, 0), "skin", "Elbow", side .. "UpperArm", v(arm, 3.5, 0))
	add("Hand", v(0.6, 0.36, 0.66), v(arm, 2.32, 0), "skin", "Wrist", side .. "LowerArm", v(arm, 2.48, 0))
	add("UpperLeg", v(0.84, 1.25, 0.88), v(leg, 2.1, 0), "bottom", "Hip", "LowerTorso", v(leg, 2.7, 0))
	add("LowerLeg", v(0.78, 1.25, 0.8), v(leg, 0.93, 0), "bottom", "Knee", side .. "UpperLeg", v(leg, 1.5, 0))
	add("Foot", v(0.8, 0.32, 1.1), v(leg, 0.16, -0.12), "shoe", "Ankle", side .. "LowerLeg", v(leg, 0.34, 0))
end

local Rig = {}

Rig.rootHeight = ROOT_HEIGHT
Rig.headHeight = 5.24

local function part(parent: Instance, name: string, size: Vector3, frame: CFrame, color: Color3): Part
	local made = Instance.new("Part")
	made.Name = name
	made.Size = size
	made.CFrame = frame
	made.Color = color
	made.Material = Enum.Material.SmoothPlastic
	made.TopSurface = Enum.SurfaceType.Smooth
	made.BottomSurface = Enum.SurfaceType.Smooth
	made.CanCollide = false
	made.CanTouch = false
	made.Massless = true
	made.Parent = parent
	return made
end

local function round(target: Part, kind: Enum.MeshType, scale: Vector3?)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = kind
	mesh.Scale = scale or Vector3.one
	mesh.Parent = target
end

-- The parts stand upright with the feet at the origin, facing -Z.
function Rig.build(name: string, look: Look): Model
	local model = Instance.new("Model")
	model.Name = name
	local scale = look.scale
	local parts: { [string]: Part } = {}

	local root = part(
		model,
		"HumanoidRootPart",
		v(1.8, 2, 0.95) * scale,
		CFrame.new(0, ROOT_HEIGHT * scale, 0),
		look.top
	)
	root.Transparency = 1
	root.Anchored = true
	parts.HumanoidRootPart = root
	model.PrimaryPart = root

	local colors = { skin = look.skin, top = look.top, bottom = look.bottom, shoe = SHOE }
	local headScale = if look.bigHead then 1.3 else 1
	for _, limb in LIMBS do
		local isHead = limb.name == "Head"
		local grow = if isHead then headScale else 1
		local middle = if isHead then limb.pivot + (limb.position - limb.pivot) * grow else limb.position
		local made = part(
			model,
			limb.name,
			limb.size * scale * grow,
			CFrame.new(middle * scale),
			(colors :: any)[limb.color]
		)
		if isHead then
			round(made, Enum.MeshType.Sphere)
		end
		parts[limb.name] = made
		local parent = parts[limb.parent]
		local pivot = CFrame.new(limb.pivot * scale)
		local joint = Instance.new("Motor6D")
		joint.Name = limb.joint
		joint.Part0 = parent
		joint.Part1 = made
		joint.C0 = parent.CFrame:ToObjectSpace(pivot)
		joint.C1 = made.CFrame:ToObjectSpace(pivot)
		joint.Parent = made
	end

	-- Hair and face, fixed to the head. Offsets are for a head of 1.15 studs.
	local head = parts.Head
	local size = scale * headScale
	local function onHead(label: string, wide: Vector3, offset: Vector3, color: Color3)
		local extra = part(model, label, wide * size, head.CFrame * CFrame.new(offset * size), color)
		round(extra, Enum.MeshType.Sphere)
		extra.CastShadow = false -- the head's own shadow is enough
		local weld = Instance.new("Weld")
		weld.Part0 = head
		weld.Part1 = extra
		weld.C0 = CFrame.new(offset * size)
		weld.Parent = extra
	end
	onHead("Hair", v(1.24, 1.05, 1.2), v(0, 0.2, 0.1), look.hair)
	if look.female then
		onHead("LongHair", v(1.2, 1.7, 0.7), v(0, -0.2, 0.36), look.hair)
	end
	for _, x in { -0.2, 0.2 } do
		onHead("Eye", v(0.12, 0.17, 0.08), v(x, 0.02, -0.55), DARK)
	end
	onHead("Nose", v(0.13, 0.15, 0.16), v(0, -0.12, -0.58), look.skin)
	onHead("Mouth", v(0.3, 0.07, 0.08), v(0, -0.29, -0.52), LIP)

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.HipHeight = (ROOT_HEIGHT - 1) * scale
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	-- Nothing falls, climbs or gets up here: the route decides where the patient is.
	humanoid.EvaluateStateMachine = false
	humanoid.Parent = model
	return model
end

return Rig
