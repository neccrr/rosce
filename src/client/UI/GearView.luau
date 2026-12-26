--!strict
-- A small 3D picture of a piece of protective equipment, made from the same parts that
-- the player wears.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local GearBuilder = require(Shared.Gear.GearBuilder)
local GearCatalog = require(Shared.Gear.GearCatalog)
local Make = require(script.Parent.Make)

local BODY = Color3.fromRGB(203, 213, 225)

-- Where the plain body parts stand, and how the camera looks at them.
local LIMBS: { [string]: { size: Vector3, frame: CFrame } } = {
	Head = { size = Vector3.new(1.2, 1.2, 1.2), frame = CFrame.new() },
	LeftHand = { size = Vector3.new(0.6, 0.6, 0.6), frame = CFrame.new(-0.55, -0.5, 0) },
	LeftLowerArm = { size = Vector3.new(0.6, 1.1, 0.6), frame = CFrame.new(-0.55, 0.35, 0) },
	RightHand = { size = Vector3.new(0.6, 0.6, 0.6), frame = CFrame.new(0.55, -0.5, 0) },
	RightLowerArm = { size = Vector3.new(0.6, 1.1, 0.6), frame = CFrame.new(0.55, 0.35, 0) },
}
local EYE = Vector3.new(1.9, 0.6, -3.4)

local GearView = {}

function GearView.render(parent: Instance, item: string, props: { [string]: any }): any
	local view = Make.new("ViewportFrame", {
		Name = "GearView",
		BackgroundTransparency = 1,
		Ambient = Color3.fromRGB(190, 196, 204),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1, 1.4),
	})
	for name, value in props do
		view[name] = value
	end
	local limbs: { [string]: Part } = {}
	for _, piece in GearCatalog.items[item] do
		local place = LIMBS[piece.limb]
		if not place then
			continue
		end
		local limb = limbs[piece.limb]
		if not limb then
			limb = Instance.new("Part")
			limb.Anchored = true
			limb.Color = BODY
			limb.Material = Enum.Material.SmoothPlastic
			limb.Size = place.size
			limb.CFrame = place.frame
			if piece.limb == "Head" then
				Make.new("SpecialMesh", { MeshType = Enum.MeshType.Sphere, Parent = limb })
			end
			limb.Parent = view
			limbs[piece.limb] = limb
		end
		local part, offset = GearBuilder.build(piece, limb, false)
		part.Anchored = true
		part.CFrame = place.frame * offset
		part.Parent = view
	end
	local camera = Make.new("Camera", {
		CFrame = CFrame.lookAt(EYE, Vector3.new(0, 0, -0.1)),
		FieldOfView = 32,
		Parent = view,
	})
	view.CurrentCamera = camera
	view.Parent = parent
	return view
end

return GearView
