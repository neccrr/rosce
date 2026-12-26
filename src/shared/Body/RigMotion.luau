--!strict
-- Postures and walking for an R15 character, by turning its joints. It uses no
-- animation assets, so it looks the same for everyone and works without permissions.

local Rig = require(script.Parent.Rig)

type Angles = { [string]: Vector3 } -- joint -> degrees

local STRIDE = 5.2 -- studs for two steps of a grown-up
local HIP_SHARE = 2.7 / Rig.rootHeight -- the hips, as a share of the root's height

local function both(name: string, right: Vector3, into: Angles)
	into["Right" .. name] = right
	into["Left" .. name] = Vector3.new(right.X, -right.Y, -right.Z)
end

local standing: Angles = {}
both("Shoulder", Vector3.new(0, 0, 4), standing)

local sitting: Angles = {}
both("Hip", Vector3.new(88, 0, 3), sitting)
both("Knee", Vector3.new(-88, 0, 0), sitting)
both("Shoulder", Vector3.new(22, 0, 4), sitting)
both("Elbow", Vector3.new(48, 0, 0), sitting)

local lying: Angles = {}
both("Shoulder", Vector3.new(0, 0, 9), lying)

local POSES: { [string]: Angles } = { Stand = standing, Sit = sitting, Lie = lying }

type Joint = { motor: Motor6D, rest: CFrame }

export type Body = {
	root: BasePart,
	height: number, -- of the root part above the floor
	scale: number,
	joints: { [string]: Joint },
	walking: boolean, -- only the arms and legs still have to move
}

local RigMotion = {}

-- Finds the joints of a model. Call it once, before anything has moved.
function RigMotion.body(model: Model): Body?
	local root = model:FindFirstChild("HumanoidRootPart")
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid then
		return nil
	end
	local joints = {}
	for _, item in model:GetDescendants() do
		if item:IsA("Motor6D") then
			joints[item.Name] = { motor = item, rest = item.C0 }
		end
	end
	local height = humanoid.HipHeight + root.Size.Y / 2
	return {
		root = root,
		height = height,
		scale = height / Rig.rootHeight,
		joints = joints,
		walking = false,
	}
end

function RigMotion.count(body: Body): number
	local count = 0
	for _ in body.joints do
		count += 1
	end
	return count
end

-- Where the root part goes so that the body rests on `surface`: the floor, a seat or a bed.
function RigMotion.rootFrame(body: Body, surface: CFrame, shape: string): CFrame
	local scale = body.scale
	if shape == "Sit" then
		return surface * CFrame.new(0, body.height * (1 - HIP_SHARE) + 0.44 * scale, 0)
	elseif shape == "Lie" then
		-- On the back, with the head towards +Z.
		return surface * CFrame.new(0, 0.5 * scale, 0.45 * scale) * CFrame.Angles(math.rad(90), 0, 0)
	end
	return surface * CFrame.new(0, body.height, 0)
end

local function turn(joint: Joint?, x: number, y: number, z: number)
	if joint then
		joint.motor.C0 = joint.rest * CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
	end
end

-- Turns the arms and legs for walking, after `distance` studs. This runs every frame for
-- every patient, so it makes no tables and leaves the other joints alone.
local function walk(body: Body, distance: number)
	local joints = body.joints
	if not body.walking then
		body.walking = true
		for _, joint in joints do
			joint.motor.C0 = joint.rest
		end
	end
	local phase = distance / (STRIDE * body.scale) * 2 * math.pi
	local swing, lift = math.sin(phase), math.cos(phase)
	turn(joints.RightHip, swing * 30, 0, 0)
	turn(joints.LeftHip, -swing * 30, 0, 0)
	-- A knee bends while its leg comes forward.
	turn(joints.RightKnee, -math.max(0, lift) * 42, 0, 0)
	turn(joints.LeftKnee, -math.max(0, -lift) * 42, 0, 0)
	turn(joints.RightShoulder, -swing * 26, 0, 4)
	turn(joints.LeftShoulder, swing * 26, 0, -4)
	turn(joints.RightElbow, 16, 0, 0)
	turn(joints.LeftElbow, 16, 0, 0)
end

-- Turns the joints part of the way (0 to 1) from one posture to another. `distance` is
-- set while walking.
function RigMotion.pose(body: Body, from: string, to: string, share: number, distance: number?)
	if distance then
		walk(body, distance)
		return
	end
	body.walking = false
	local first, second = POSES[from], POSES[to]
	for name, joint in body.joints do
		local angles = (first[name] or Vector3.zero):Lerp(second[name] or Vector3.zero, share)
		turn(joint, angles.X, angles.Y, angles.Z)
	end
end

return RigMotion
