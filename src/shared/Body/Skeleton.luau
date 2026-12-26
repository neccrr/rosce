--!strict
-- A simple jointed person. Works out where every body part goes for a posture, and
-- while a joint is moving. Pure functions; Figure.luau makes the actual parts.

export type Pose = { [string]: Vector3 } -- joint -> rotation in degrees
export type Placement = { root: CFrame, pose: Pose }

type Bone = { parent: string?, offset: Vector3 }

-- Offsets are from the parent's joint. The pelvis is the root.
local BONES: { [string]: Bone } = {
	Torso = { parent = nil, offset = Vector3.zero },
	Head = { parent = "Torso", offset = Vector3.new(0, 2.35, 0) },
	RightUpperArm = { parent = "Torso", offset = Vector3.new(1.18, 1.95, 0) },
	LeftUpperArm = { parent = "Torso", offset = Vector3.new(-1.18, 1.95, 0) },
	RightForearm = { parent = "RightUpperArm", offset = Vector3.new(0, -1, 0) },
	LeftForearm = { parent = "LeftUpperArm", offset = Vector3.new(0, -1, 0) },
	RightHand = { parent = "RightForearm", offset = Vector3.new(0, -0.95, 0) },
	LeftHand = { parent = "LeftForearm", offset = Vector3.new(0, -0.95, 0) },
	RightThumb = { parent = "RightHand", offset = Vector3.new(-0.16, -0.12, -0.05) },
	LeftThumb = { parent = "LeftHand", offset = Vector3.new(0.16, -0.12, -0.05) },
	RightThigh = { parent = "Torso", offset = Vector3.new(0.45, -0.25, 0) },
	LeftThigh = { parent = "Torso", offset = Vector3.new(-0.45, -0.25, 0) },
	RightShin = { parent = "RightThigh", offset = Vector3.new(0, -1.2, 0) },
	LeftShin = { parent = "LeftThigh", offset = Vector3.new(0, -1.2, 0) },
	RightFoot = { parent = "RightShin", offset = Vector3.new(0, -1.1, 0) },
	LeftFoot = { parent = "LeftShin", offset = Vector3.new(0, -1.1, 0) },
}
local ORDER = {
	"Torso",
	"Head",
	"RightUpperArm",
	"LeftUpperArm",
	"RightForearm",
	"LeftForearm",
	"RightHand",
	"LeftHand",
	"RightThumb",
	"LeftThumb",
	"RightThigh",
	"LeftThigh",
	"RightShin",
	"LeftShin",
	"RightFoot",
	"LeftFoot",
}

local PELVIS_HEIGHT = 2.75 -- when standing

local function both(name: string, right: Vector3, into: Pose)
	into["Right" .. name] = right
	into["Left" .. name] = Vector3.new(right.X, -right.Y, -right.Z)
end

local standing: Pose = {}
both("UpperArm", Vector3.new(0, 0, 4), standing)

local sitting: Pose = {}
both("Thigh", Vector3.new(90, 0, 0), sitting)
both("Shin", Vector3.new(-90, 0, 0), sitting)
both("UpperArm", Vector3.new(18, 0, 5), sitting)
both("Forearm", Vector3.new(40, 0, 0), sitting)

local lying: Pose = {}
both("UpperArm", Vector3.new(0, 0, 14), lying)

local lyingBent: Pose = {}
both("UpperArm", Vector3.new(0, 0, 14), lyingBent)
both("Thigh", Vector3.new(48, 0, 0), lyingBent)
both("Shin", Vector3.new(-92, 0, 0), lyingBent)

-- `anchor` stands on the surface: the floor, or the top of the bed.
local SHAPES: { [string]: { pose: Pose, root: CFrame } } = {
	Stand = { pose = standing, root = CFrame.new(0, PELVIS_HEIGHT, 0) },
	Sit = { pose = sitting, root = CFrame.new(0, 0.42, 0) },
	-- On the back: the front (-Z) turns up and the head points to +Z.
	Lie = { pose = lying, root = CFrame.new(0, 0.48, 0) * CFrame.Angles(math.rad(90), 0, 0) },
	LieBent = { pose = lyingBent, root = CFrame.new(0, 0.48, 0) * CFrame.Angles(math.rad(90), 0, 0) },
	Prone = {
		pose = lying,
		root = CFrame.new(0, 0.48, 0) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-90), 0, 0),
	},
}

-- Largest swing of each movement, for the right side; the left is mirrored.
type Swing = { bone: string, from: Vector3, to: Vector3 }
local SWINGS: { [string]: Swing } = {
	["Shoulder:FlexExt"] = { bone = "UpperArm", from = Vector3.new(-50, 0, 4), to = Vector3.new(170, 0, 4) },
	["Shoulder:AbdAdd"] = { bone = "UpperArm", from = Vector3.new(12, 0, -20), to = Vector3.new(0, 0, 165) },
	["Shoulder:Rotation"] = { bone = "UpperArm", from = Vector3.new(0, -60, 6), to = Vector3.new(0, 80, 6) },
	["Elbow:FlexExt"] = { bone = "Forearm", from = Vector3.zero, to = Vector3.new(145, 0, 0) },
	["Elbow:ProSup"] = { bone = "Forearm", from = Vector3.new(90, -75, 0), to = Vector3.new(90, 80, 0) },
	["Wrist:FlexExt"] = { bone = "Hand", from = Vector3.new(-70, 0, 0), to = Vector3.new(80, 0, 0) },
	["Wrist:Deviation"] = { bone = "Hand", from = Vector3.new(0, 0, -20), to = Vector3.new(0, 0, 35) },
	["Wrist:ProSup"] = { bone = "Hand", from = Vector3.new(0, -75, 0), to = Vector3.new(0, 80, 0) },
	["Thumb:FlexExt"] = { bone = "Thumb", from = Vector3.new(0, 0, -20), to = Vector3.new(0, 0, 60) },
	["Thumb:AbdAdd"] = { bone = "Thumb", from = Vector3.zero, to = Vector3.new(70, 0, 0) },
	["Thumb:Opposition"] = { bone = "Thumb", from = Vector3.zero, to = Vector3.new(60, 0, 60) },
	["Hip:FlexExt"] = { bone = "Thigh", from = Vector3.zero, to = Vector3.new(115, 0, 0) },
	["Hip:AbdAdd"] = { bone = "Thigh", from = Vector3.new(0, 0, -10), to = Vector3.new(0, 0, 45) },
	["Hip:Rotation"] = { bone = "Thigh", from = Vector3.new(90, -40, 0), to = Vector3.new(90, 45, 0) },
	["Knee:FlexExt"] = { bone = "Shin", from = Vector3.zero, to = Vector3.new(-125, 0, 0) },
	["Knee:Rotation"] = { bone = "Shin", from = Vector3.new(0, -15, 0), to = Vector3.new(0, 20, 0) },
	["Ankle:ProSup"] = { bone = "Foot", from = Vector3.new(0, 0, -20), to = Vector3.new(0, 0, 30) },
	["Ankle:DorsiPlantar"] = { bone = "Foot", from = Vector3.new(20, 0, 0), to = Vector3.new(-45, 0, 0) },
}

local LIMITED_SHARE = 0.45

local Skeleton = {}

Skeleton.bones = ORDER
Skeleton.swings = SWINGS

function Skeleton.shape(name: string): Placement
	local shape = SHAPES[name]
	assert(shape, `Unknown posture "{name}"`)
	return { root = shape.root, pose = shape.pose }
end

-- Every body part's joint, relative to the anchor.
function Skeleton.solve(placement: Placement): { [string]: CFrame }
	local solved: { [string]: CFrame } = {}
	for _, name in ORDER do
		local bone = BONES[name]
		local parent = if bone.parent then solved[bone.parent] else placement.root
		local angles = placement.pose[name] or Vector3.zero
		solved[name] = parent
			* CFrame.new(bone.offset)
			* CFrame.Angles(0, 0, math.rad(angles.Z))
			* CFrame.Angles(math.rad(angles.X), 0, 0)
			* CFrame.Angles(0, math.rad(angles.Y), 0)
	end
	return solved
end

-- The pose part-way through a movement. `time` runs from 0 to 1: one side goes to
-- both ends and back, then the other. A limited joint (right side) stops early.
function Skeleton.swing(rest: Pose, movement: string, time: number, limited: boolean): Pose
	local swing = SWINGS[movement]
	if not swing or time <= 0 or time >= 1 then
		return rest
	end
	-- The healthy side goes first.
	local first = time < 0.5
	local side = if first == limited then "Left" else "Right"
	local progress = (time % 0.5) * 2
	local sign = if side == "Right" then 1 else -1
	local function mirror(angles: Vector3): Vector3
		return Vector3.new(angles.X, angles.Y * sign, angles.Z * sign)
	end
	local name = side .. swing.bone
	local start = rest[name] or Vector3.zero
	local share = if limited and side == "Right" then LIMITED_SHARE else 1
	local from = start:Lerp(mirror(swing.from), share)
	local to = start:Lerp(mirror(swing.to), share)
	local angles
	if progress < 0.25 then
		angles = start:Lerp(from, progress / 0.25)
	elseif progress < 0.7 then
		angles = from:Lerp(to, (progress - 0.25) / 0.45)
	else
		angles = to:Lerp(start, (progress - 0.7) / 0.3)
	end
	local pose = table.clone(rest)
	pose[name] = angles
	return pose
end

return Skeleton
