--!strict
-- Where each clickable place sits on the body: the body part it moves with, and its
-- offset in studs from that part's joint. +X is the person's right, -Z the front.
-- See Skeleton.luau for the joints.

type Point = { part: string, offset: Vector3 }

local body: { [string]: Point } = {}

local function add(name: string, part: string, x: number, y: number, z: number)
	body[name] = { part = part, offset = Vector3.new(x, y, z) }
end

-- Torso points are measured from the pelvis.
local FRONT = -0.52
add("Face", "Head", 0, 0.55, -0.52)
add("Vertex", "Head", 0, 1.12, 0)
add("Chest", "Torso", 0, 1.5, FRONT)
add("Bronchus", "Torso", 0, 2.02, FRONT)
add("HeartBase", "Torso", -0.17, 1.8, FRONT)
add("HeartApex", "Torso", -0.4, 1.22, FRONT)
for side, sign in { R = 1, L = -1 } :: { [string]: number } do
	for index, spot in
		{
			Vector2.new(0.36, 2.06),
			Vector2.new(0.42, 1.84),
			Vector2.new(0.48, 1.62),
			Vector2.new(0.58, 1.42),
			Vector2.new(0.7, 1.24),
			Vector2.new(0.78, 1.03),
		}
	do
		add(`Thorax{side}{index}`, "Torso", sign * spot.X, spot.Y, FRONT)
	end
end

local BELLY = -0.47
for name, spot in
	{
		RightHypochondrium = Vector2.new(0.52, 0.94),
		Epigastrium = Vector2.new(0, 0.94),
		LeftHypochondrium = Vector2.new(-0.52, 0.94),
		RightLumbar = Vector2.new(0.52, 0.66),
		Umbilical = Vector2.new(0, 0.66),
		LeftLumbar = Vector2.new(-0.52, 0.66),
		RightIliac = Vector2.new(0.52, 0.38),
		Hypogastrium = Vector2.new(0, 0.38),
		LeftIliac = Vector2.new(-0.52, 0.38),
		RightUpper = Vector2.new(0.27, 0.8),
		LeftUpper = Vector2.new(-0.27, 0.8),
		RightLower = Vector2.new(0.27, 0.52),
		LeftLower = Vector2.new(-0.27, 0.52),
		Liver = Vector2.new(0.34, 1.12),
		Spleen = Vector2.new(-0.72, 1.12),
	} :: { [string]: Vector2 }
do
	add(name, "Torso", spot.X, spot.Y, BELLY)
end
add("Abdomen", "Torso", 0, 0.14, BELLY)
add("LowestRib", "Torso", 0.78, 1, -0.2)
add("WaistMidpoint", "Torso", 0.8, 0.7, -0.2)
add("IliacCrest", "Torso", 0.84, 0.4, -0.2)
add("HipWidest", "Torso", 0.9, -0.02, -0.2)

add("HipFront", "Torso", 0.5, 0.12, -0.5)
add("HipSide", "Torso", 0.9, 0.05, 0)
add("HipBack", "Torso", 0.45, 0, 0.5)
add("LegTrue", "Torso", 0.72, 0.3, -0.5)
add("LegApparent", "Torso", 0, 0.62, BELLY)

add("ShoulderFront", "RightUpperArm", 0, -0.08, -0.36)
add("ShoulderSide", "RightUpperArm", 0.36, -0.05, 0)
add("ShoulderBack", "RightUpperArm", 0, -0.08, 0.36)
add("Acromion", "RightUpperArm", 0.18, 0.24, 0)
add("ArmMidpoint", "RightUpperArm", 0.24, -0.5, 0)
add("Axilla", "RightUpperArm", -0.16, -0.4, -0.26)
add("UpperArm", "RightUpperArm", 0, -0.62, -0.26)
add("ElbowFront", "RightForearm", 0, -0.04, -0.27)
add("ElbowCrease", "RightForearm", 0, -0.04, -0.27)
add("ElbowSide", "RightForearm", 0.27, 0, 0)
add("ElbowBack", "RightForearm", 0, 0, 0.27)
add("Olecranon", "RightForearm", 0.1, 0.02, 0.27)
add("RadialPulse", "RightForearm", 0.12, -0.84, -0.2)
add("WristPalm", "RightHand", 0, -0.2, -0.2)
add("WristBack", "RightHand", 0, -0.2, 0.2)
add("Fingertip", "RightHand", 0, -0.42, -0.06)

add("Adductor", "RightThigh", -0.1, -0.5, -0.4)
add("Trochanter", "RightThigh", 0.2, -0.32, -0.4)
add("ThighCircumference", "RightThigh", 0, -0.82, -0.4)
add("KneeFront", "RightShin", 0, 0, -0.36)
add("KneeSide", "RightShin", 0.36, 0, 0)
add("KneeBack", "RightShin", 0, 0, 0.36)
add("Malleolus", "RightFoot", 0.24, 0.05, -0.05)
add("Foot", "RightFoot", 0, -0.02, -0.5)
add("Sole", "RightFoot", 0, -0.18, -0.2)

-- Joints for range of motion, by the names used in `rom`.
local joints: { [string]: Point } = {
	Shoulder = { part = "RightUpperArm", offset = Vector3.new(0.2, 0, -0.3) },
	Elbow = { part = "RightForearm", offset = Vector3.new(0.1, 0, -0.27) },
	Wrist = { part = "RightHand", offset = Vector3.new(0.1, 0, -0.2) },
	Thumb = { part = "RightHand", offset = Vector3.new(-0.2, -0.3, -0.12) },
	Hip = { part = "RightThigh", offset = Vector3.new(0.25, -0.05, -0.4) },
	Knee = { part = "RightShin", offset = Vector3.new(0.1, 0, -0.36) },
	Ankle = { part = "RightFoot", offset = Vector3.new(0.15, 0.05, -0.25) },
}

return { body = body, joints = joints }
