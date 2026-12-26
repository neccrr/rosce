--!strict
-- Shows the way: a glowing path from the player's feet through the doors, chevrons that
-- run along it, and a floating marker with the distance. Everything is made once and
-- then only moved, and it fades out on arrival.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Client = script.Parent.Parent
local Make = require(Client.UI.Make)
local Theme = require(Client.UI.UITheme)
local WayPath = require(ReplicatedStorage.Shared.Clinic.WayPath)

local MAX_BEAMS = 12
local CHEVRONS = 7
local SPACING = 5 -- studs between chevrons
local SPEED = 8 -- studs a second
local FLOOR = 0.16
local START = 2.5 -- studs in front of the player
local NEAR, FAR = 6, 13 -- fades out between these distances
local REPLAN_SECONDS = 0.12
local MARKER_HEIGHT = 6.4
local STILL = 0.1 -- studs; a player who moved less needs no new path
-- The two halves of a chevron.
local LEFT = CFrame.new(-0.36, 0, 0) * CFrame.Angles(0, math.rad(40), 0)
local RIGHT = CFrame.new(0.36, 0, 0) * CFrame.Angles(0, math.rad(-40), 0)

type Chevron = { left: Part, right: Part }

local WayfinderController = {}

local guide: Part? = nil
local label: TextLabel
local billboard: BillboardGui
local fading: { { instance: any, property: string, shown: number } } = {}
local attachments: { Attachment } = {}
local beams: { Beam } = {}
local chevrons: { Chevron } = {}

local isWanted = true -- the path on the floor; the marker always shows
local target: Vector3? = nil
local title = ""
local path: { Vector3 } = {}
local pathLength = 0
local planned: Vector3? = nil -- where the player was for this path; nil asks for a new one
local shownShare = -1
local shownMetres = -1
local sincePlan = 0
local clock = 0

local function part(parent: Instance, name: string, size: Vector3): Part
	return Make.new("Part", {
		Name = name,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Material = Enum.Material.Neon,
		Color = Theme.accent,
		Size = size,
		Transparency = 1,
		Parent = parent,
	})
end

local function build(): Part
	local root = part(nil :: any, "Guide", Vector3.one * 0.2)
	for index = 1, MAX_BEAMS + 1 do
		attachments[index] = Make.new("Attachment", { Name = "Turn", Parent = root })
	end
	for index = 1, MAX_BEAMS do
		beams[index] = Make.new("Beam", {
			Attachment0 = attachments[index],
			Attachment1 = attachments[index + 1],
			Width0 = 0.9,
			Width1 = 0.9,
			FaceCamera = true,
			LightEmission = 0.5,
			LightInfluence = 0,
			Segments = 1,
			Color = ColorSequence.new(Theme.accent),
			Transparency = NumberSequence.new(0.6),
			Enabled = false,
			Parent = root,
		})
	end
	for index = 1, CHEVRONS do
		local size = Vector3.new(0.95, 0.06, 0.26)
		chevrons[index] = { left = part(root, "Chevron", size), right = part(root, "Chevron", size) }
	end

	-- The marker: a turned square over a line of text.
	billboard = Make.new("BillboardGui", {
		Name = "Marker",
		Size = UDim2.fromOffset(360, 74),
		StudsOffset = Vector3.new(0, MARKER_HEIGHT, 0),
		AlwaysOnTop = true,
		Parent = root,
	})
	label = Make.new("TextLabel", {
		Name = "Text",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 32),
		BackgroundColor3 = Theme.surface,
		Font = Theme.bold,
		TextSize = 16,
		TextColor3 = Theme.ink,
		Parent = billboard,
	}, { Make.corner(Theme.pill), Make.padding(14, 0) })
	local diamond = Make.new("Frame", {
		Name = "Diamond",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 54),
		Size = UDim2.fromOffset(18, 18),
		Rotation = 45,
		BackgroundColor3 = Theme.accent,
		Parent = billboard,
	}, { Make.corner(4) })
	local edge = Make.new("UIStroke", { Color = Theme.surface, Thickness = 3, Parent = diamond })
	fading = {
		{ instance = label, property = "BackgroundTransparency", shown = 0 },
		{ instance = label, property = "TextTransparency", shown = 0 },
		{ instance = diamond, property = "BackgroundTransparency", shown = 0 },
		{ instance = edge, property = "Transparency", shown = 0 },
	}
	return root
end

local function rootPart(): BasePart?
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- Lays the beams along a new path. The ones that are not needed go out.
local function lay(root: Part, goal: Vector3, from: Vector3)
	path = WayPath.find(from, goal)
	pathLength = WayPath.length(path)
	for index, attachment in attachments do
		local point = path[index]
		if point then
			attachment.CFrame = CFrame.new(point + Vector3.yAxis * FLOOR - root.CFrame.Position)
		end
	end
	for index, beam in beams do
		beam.Enabled = isWanted and path[index + 1] ~= nil and shownShare > 0
	end
end

local function setShare(share: number)
	if math.abs(share - shownShare) < 0.02 and (share > 0) == (shownShare > 0) then
		return
	end
	shownShare = share
	for _, item in fading do
		item.instance[item.property] = 1 - share * (1 - item.shown)
	end
	billboard.Enabled = share > 0
	local clear = NumberSequence.new(1 - share * 0.4)
	for index, beam in beams do
		beam.Transparency = clear
		beam.Enabled = isWanted and share > 0 and path[index + 1] ~= nil
	end
end

local function moveChevrons()
	local shift = (clock * SPEED) % SPACING
	for index, chevron in chevrons do
		local distance = START + shift + (index - 1) * SPACING
		local clear = 1
		if isWanted and shownShare > 0 and distance < pathLength then
			-- They come in at the feet and go out at the far end.
			local reach =
				math.min(distance - START, CHEVRONS * SPACING + START - distance, pathLength - distance)
			clear = 1 - shownShare * math.clamp(reach / SPACING, 0, 1) * 0.9
			local place = WayPath.at(path, distance) + Vector3.yAxis * (FLOOR + 0.04)
			chevron.left.CFrame = place * LEFT
			chevron.right.CFrame = place * RIGHT
		end
		chevron.left.Transparency = clear
		chevron.right.Transparency = clear
	end
end

local function update(delta: number)
	local goal, root = target, guide
	if not goal or not root then
		return
	end
	local body = rootPart()
	if not body then
		if shownShare ~= 0 then
			setShare(0)
			moveChevrons()
			planned = nil
		end
		return
	end
	clock += delta
	sincePlan += delta
	local here = body.CFrame.Position
	if sincePlan >= REPLAN_SECONDS then
		sincePlan = 0
		if not planned or (here - planned).Magnitude > STILL then
			planned = here
			lay(root, goal, here)
			local metres = math.round(pathLength)
			if metres ~= shownMetres then
				shownMetres = metres
				label.Text = `{title} · {metres}m`
			end
			local before = shownShare
			setShare(math.clamp((pathLength - NEAR) / (FAR - NEAR), 0, 1))
			if shownShare == 0 and before ~= 0 then
				moveChevrons() -- the last time, to put them out
			end
		end
	end
	if shownShare <= 0 then
		return -- arrived: nothing to see, nothing to do
	end
	moveChevrons()
	billboard.StudsOffset = Vector3.new(0, MARKER_HEIGHT + math.sin(clock * 2.4) * 0.25, 0)
end

-- Points at a place on the floor. `nil` puts the guide away.
function WayfinderController.point(place: Vector3?, text: string)
	if not place then
		target = nil
		if guide then
			guide.Parent = nil
		end
		return
	end
	local root = guide or build()
	guide = root
	local isNew = target ~= place or title ~= text
	target, title = place, text
	if isNew then
		root.CFrame = CFrame.new(place)
		sincePlan, planned, shownMetres = REPLAN_SECONDS, nil, -1 -- plans the way at once
	end
	root.Parent = Workspace
	update(0)
end

function WayfinderController.setPath(on: boolean)
	isWanted = on
	sincePlan, planned = REPLAN_SECONDS, nil
end

function WayfinderController.hasPath(): boolean
	return isWanted
end

function WayfinderController.start()
	RunService.RenderStepped:Connect(function(delta)
		debug.profilebegin("Wayfinder")
		update(delta)
		debug.profileend()
	end)
end

return WayfinderController
