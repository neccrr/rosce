--!strict
-- The tool in the player's hand, seen by this player only. The server's GearService
-- puts on everything that is worn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Build = require(ReplicatedStorage.Shared.Body.Build)

local RIGHT = { "RightHand", "Right Arm" }

local HELD: { [string]: { size: Vector3, color: Color3 } } = {
	Stethoscope = { size = Vector3.new(0.4, 0.2, 0.4), color = Build.colors.steel },
	Cuff = { size = Vector3.new(0.7, 0.4, 0.7), color = Build.colors.dark },
	Thermometer = { size = Vector3.new(0.15, 0.15, 1), color = Build.colors.red },
	Oximeter = { size = Vector3.new(0.4, 0.35, 0.6), color = Build.colors.trim },
	TapeMeasure = { size = Vector3.new(0.6, 0.3, 0.6), color = Color3.fromRGB(240, 190, 60) },
}

local SelfController = {}

local held: Part? = nil

local function hand(): BasePart?
	local character = Players.LocalPlayer.Character
	for _, name in if character then RIGHT else {} do
		local limb = (character :: Model):FindFirstChild(name)
		if limb and limb:IsA("BasePart") then
			return limb
		end
	end
	return nil
end

-- `nil`, or a bare-hands technique, leaves the hand empty.
function SelfController.hold(tool: string?)
	if held then
		held:Destroy()
		held = nil
	end
	local look = if tool then HELD[tool] else nil
	local limb = hand()
	if not look or not limb then
		return
	end
	local part = Build.part(
		limb.Parent :: Instance,
		"OsceHeld",
		look.size,
		limb.CFrame * CFrame.new(0, -0.3, -0.4),
		look.color,
		{ collide = false }
	)
	part.Massless = true
	part.CanQuery = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = limb
	weld.Part1 = part
	weld.Parent = part
	part.Anchored = false
	held = part
end

function SelfController.clear()
	SelfController.hold(nil)
end

return SelfController
