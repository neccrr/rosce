--!strict
-- Makes the part for one piece of GearCatalog, measured from a body part.

local GearCatalog = require(script.Parent.GearCatalog)

local GearBuilder = {}

-- The part, and its place relative to the middle of the limb.
function GearBuilder.build(piece: GearCatalog.Piece, limb: BasePart, isR6: boolean): (Part, CFrame)
	local scale = if isR6 and piece.r6Scale then piece.r6Scale else piece.scale
	local at = if isR6 and piece.r6At then piece.r6At else piece.at or Vector3.zero
	local turn = piece.turn or Vector3.zero

	local part = Instance.new("Part")
	part.Size = limb.Size * scale + (piece.add or Vector3.zero)
	part.Color = piece.color
	-- Not Glass: it would hide the avatar's face, which is a transparent picture.
	part.Material = Enum.Material.SmoothPlastic
	part.Transparency = piece.clear or 0
	part.CastShadow = piece.clear == nil
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	if piece.round then
		-- Unlike a ball part, this fills all three sizes.
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	local offset = CFrame.new(limb.Size / 2 * at + (piece.shift or Vector3.zero))
		* CFrame.Angles(0, math.rad(turn.Y), 0)
		* CFrame.Angles(math.rad(turn.X), 0, math.rad(turn.Z))
	return part, offset
end

return GearBuilder
