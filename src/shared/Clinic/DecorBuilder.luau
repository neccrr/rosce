--!strict
-- Builds a decoration from its list of parts: in a room by the server, and in the shop's
-- small pictures by each client.

local Shared = script.Parent.Parent
local Build = require(Shared.Body.Build)
local Decor = require(Shared.Content.Decor)

local DecorBuilder = {}

function DecorBuilder.build(parent: Instance, item: Decor.Item, frame: CFrame)
	for _, piece in item.pieces do
		local place = frame * CFrame.new(piece.at) * CFrame.Angles(0, math.rad(piece.turn or 0), 0)
		local size = piece.size
		local part: Part
		if piece.shape == "column" then
			part = Build.column(parent, "Decoration", size.X, size.Y, place, piece.color)
		elseif piece.shape == "disc" then
			-- Turns the round face of a cylinder to the front.
			part = Build.part(
				parent,
				"Decoration",
				Vector3.new(size.Y, size.X, size.X),
				place * CFrame.Angles(0, math.rad(90), 0),
				piece.color,
				{ shape = Enum.PartType.Cylinder, collide = false }
			)
		else
			part = Build.part(parent, "Decoration", size, place, piece.color, {
				shape = if piece.shape == "ball" then Enum.PartType.Ball else Enum.PartType.Block,
				material = if piece.glow then Enum.Material.Neon else nil,
				transparency = if piece.glass then 0.6 else 0,
				collide = false,
			})
		end
		part.CanQuery = false
		part.CanTouch = false
		if piece.lines then
			Build.sign(part, piece.lines, piece.ink or Build.colors.dark)
		end
	end
end

return DecorBuilder
