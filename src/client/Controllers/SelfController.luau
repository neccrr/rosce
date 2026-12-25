--!strict
-- What the player holds and wears, drawn on their own character.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Build = require(ReplicatedStorage.Shared.Body.Build)

type Piece =
	{ limb: { string }, size: Vector3, offset: CFrame, color: Color3, clear: number?, ball: boolean? }

local HEAD = { "Head" }
local TORSO = { "UpperTorso", "Torso" }
local RIGHT = { "RightHand", "Right Arm" }
local LEFT = { "LeftHand", "Left Arm" }
local BLUE = Color3.fromRGB(120, 180, 215)
local CREAM = Color3.fromRGB(245, 240, 225)

local ITEMS: { [string]: { Piece } } = {
	Headcap = {
		{
			limb = HEAD,
			size = Vector3.one * 1.5,
			offset = CFrame.new(0, 0.32, 0.1),
			color = BLUE,
			ball = true,
		},
	},
	Mask = {
		{
			limb = HEAD,
			size = Vector3.new(0.95, 0.5, 0.2),
			offset = CFrame.new(0, -0.22, -0.6),
			color = BLUE,
		},
	},
	Goggles = {
		{
			limb = HEAD,
			size = Vector3.new(1.1, 0.35, 0.25),
			offset = CFrame.new(0, 0.18, -0.6),
			color = Color3.fromRGB(80, 110, 130),
			clear = 0.3,
		},
	},
	FaceShield = {
		{
			limb = HEAD,
			size = Vector3.new(1.3, 1.4, 0.06),
			offset = CFrame.new(0, 0, -0.82),
			color = Build.colors.glass,
			clear = 0.55,
		},
	},
	Apron = {
		{
			limb = TORSO,
			size = Vector3.new(2.1, 2.8, 0.15),
			offset = CFrame.new(0, -0.5, -0.62),
			color = Color3.fromRGB(86, 150, 190),
		},
	},
	Gloves = {
		{
			limb = RIGHT,
			size = Vector3.one * 1.15,
			offset = CFrame.new(0, -0.1, 0),
			color = CREAM,
			ball = true,
		},
		{
			limb = LEFT,
			size = Vector3.one * 1.15,
			offset = CFrame.new(0, -0.1, 0),
			color = CREAM,
			ball = true,
		},
	},
}

local HELD: { [string]: { size: Vector3, color: Color3 } } = {
	Stethoscope = { size = Vector3.new(0.4, 0.2, 0.4), color = Build.colors.steel },
	Cuff = { size = Vector3.new(0.7, 0.4, 0.7), color = Build.colors.dark },
	Thermometer = { size = Vector3.new(0.15, 0.15, 1), color = Build.colors.red },
	Oximeter = { size = Vector3.new(0.4, 0.35, 0.6), color = Build.colors.trim },
	TapeMeasure = { size = Vector3.new(0.6, 0.3, 0.6), color = Color3.fromRGB(240, 190, 60) },
}

local SelfController = {}

local shown: { [string]: { Part } } = {}

local function attach(piece: Piece): Part?
	local character = Players.LocalPlayer.Character
	if not character then
		return nil
	end
	for _, name in piece.limb do
		local limb = character:FindFirstChild(name)
		if limb and limb:IsA("BasePart") then
			local part =
				Build.part(character, "OsceWorn", piece.size, limb.CFrame * piece.offset, piece.color, {
					shape = if piece.ball then Enum.PartType.Ball else Enum.PartType.Block,
					transparency = piece.clear or 0,
					collide = false,
				})
			part.Massless = true
			part.CanQuery = false
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = limb
			weld.Part1 = part
			weld.Parent = part
			part.Anchored = false
			return part
		end
	end
	return nil
end

local function remove(key: string)
	for _, part in shown[key] or {} do
		part:Destroy()
	end
	shown[key] = nil
end

function SelfController.wear(items: { string })
	for name in ITEMS do
		local wanted = table.find(items, name) ~= nil
		if wanted and not shown[name] then
			local parts = {}
			for _, piece in ITEMS[name] do
				local part = attach(piece)
				if part then
					table.insert(parts, part)
				end
			end
			shown[name] = parts
		elseif not wanted then
			remove(name)
		end
	end
end

-- `nil`, or a bare-hands technique, leaves the hand empty.
function SelfController.hold(tool: string?)
	remove("held")
	local held = if tool then HELD[tool] else nil
	if held then
		local part =
			attach({ limb = RIGHT, size = held.size, offset = CFrame.new(0, -0.3, -0.4), color = held.color })
		shown.held = if part then { part } else {}
	end
end

function SelfController.clear()
	SelfController.wear({})
	SelfController.hold(nil)
end

return SelfController
