--!strict
-- Shows the points the chosen tool can be used on, and reports clicks on them.
-- Changes made here are local, so players at the same station do not affect each other.

local Workspace = game:GetService("Workspace")

local MARKER = Color3.fromRGB(20, 160, 150)
local HOVER = Color3.fromRGB(245, 158, 11)
local MARKER_TRANSPARENCY = 0.15

type Target = { part: Part, isRegion: boolean, highlight: Highlight? }

local TargetController = {}

local targets: { [string]: Target } = {}
local connections: { RBXScriptConnection } = {}
local active: { [string]: boolean } = {}

local function setHover(target: Target, hovering: boolean)
	local color = if hovering then HOVER else MARKER
	if target.isRegion then
		target.part.Color = color
	elseif target.highlight then
		target.highlight.OutlineColor = color
	end
end

local function getStation(station: string): Model
	return Workspace:WaitForChild("OsceWorld"):WaitForChild("Stations"):WaitForChild(station) :: Model
end

function TargetController.getCamera(station: string, name: string): CFrame
	return getStation(station):GetAttribute(name) :: CFrame
end

function TargetController.attach(station: string, onClick: (target: string) -> ())
	TargetController.detach()
	for _, part in getStation(station):GetDescendants() do
		local name = part:GetAttribute("Target")
		local detector = part:FindFirstChildOfClass("ClickDetector")
		if type(name) ~= "string" or not detector or not part:IsA("Part") then
			continue
		end
		local isRegion = part:GetAttribute("BodyRegion") == true
		local highlight: Highlight? = nil
		if not isRegion then
			local outline = Instance.new("Highlight")
			outline.FillTransparency = 1
			outline.OutlineColor = MARKER
			outline.Enabled = false
			outline.Parent = part
			highlight = outline
		end
		local target: Target = { part = part, isRegion = isRegion, highlight = highlight }
		targets[name] = target
		detector.MaxActivationDistance = 0
		table.insert(
			connections,
			detector.MouseClick:Connect(function()
				if active[name] then
					onClick(name)
				end
			end)
		)
		table.insert(
			connections,
			detector.MouseHoverEnter:Connect(function()
				setHover(target, true)
			end)
		)
		table.insert(
			connections,
			detector.MouseHoverLeave:Connect(function()
				setHover(target, false)
			end)
		)
	end
end

-- Makes exactly these targets visible and clickable.
function TargetController.show(names: { string })
	active = {}
	for _, name in names do
		active[name] = true
	end
	for name, target in targets do
		local isActive = active[name] == true
		if target.isRegion then
			target.part.Transparency = if isActive then MARKER_TRANSPARENCY else 1
		elseif target.highlight then
			target.highlight.Enabled = isActive
		end
		local detector = target.part:FindFirstChildOfClass("ClickDetector")
		if detector then
			-- Zero distance also hides the hand cursor on points the tool cannot use.
			detector.MaxActivationDistance = if isActive then 48 else 0
		end
	end
end

function TargetController.detach()
	TargetController.show({})
	for _, connection in connections do
		connection:Disconnect()
	end
	for _, target in targets do
		setHover(target, false)
		if target.highlight then
			target.highlight:Destroy()
		end
	end
	connections = {}
	targets = {}
end

return TargetController
