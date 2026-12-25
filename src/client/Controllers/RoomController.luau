--!strict
-- Connects the hospital to this player: clickable equipment, "press E" prompts, and
-- the sign that shows the way to a room.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Layout = require(Shared.Body.Layout)
local Theme = require(script.Parent.Parent.UI.UITheme)

export type Prompt = { action: string, object: string }

local PROMPT_DISTANCE = 8

local RoomController = {}

local prompts: { [string]: ProximityPrompt } = {}
local guide: Part? = nil

function RoomController.building(): Instance
	return Workspace:WaitForChild("OsceWorld"):WaitForChild("Building")
end

local function roomIndex(station: string): number
	return table.find(Config.stationOrder, station) or 1
end

function RoomController.number(station: string): number
	return roomIndex(station)
end

function RoomController.room(station: string): Instance
	return RoomController.building():WaitForChild(`Room{roomIndex(station)}`)
end

function RoomController.addPrompt(part: Instance, key: string, onTriggered: () -> ()): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	-- The desk or the patient may stand between the player and the spot.
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Triggered:Connect(function()
		onTriggered()
	end)
	prompt.Parent = part
	prompts[key] = prompt
	return prompt
end

-- For a prompt whose part is about to go.
function RoomController.forgetPrompt(key: string)
	prompts[key] = nil
end

-- `nil` hides the prompt.
function RoomController.setPrompt(key: string, text: Prompt?)
	local prompt = prompts[key]
	if not prompt then
		return
	end
	prompt.Enabled = text ~= nil
	if text then
		prompt.ActionText = text.action
		prompt.ObjectText = text.object
	end
end

-- Connects everything in the building once. `onUse(station, kind, name)` gets the
-- clicks, and `onPlace(station?, place)` the prompts.
function RoomController.connect(
	onUse: (station: string, kind: string, name: string) -> (),
	onPlace: (station: string?, place: string) -> ()
)
	for _, child in RoomController.building():GetChildren() do
		local station = child:GetAttribute("Station") :: string?
		for _, part in if station then child:GetDescendants() else { child } do
			local place = part:GetAttribute("Place")
			if type(place) == "string" then
				RoomController.addPrompt(part, `{station or "Hall"}:{place}`, function()
					onPlace(station, place)
				end)
			end
			local detector = part:FindFirstChildOfClass("ClickDetector")
			if not station or not detector then
				continue
			end
			for _, kind in { "Target", "Tool", "Item", "Wash" } do
				local name = part:GetAttribute(kind)
				if type(name) == "string" then
					detector.MouseClick:Connect(function()
						onUse(station, kind, name)
					end)
				end
			end
		end
	end
end

-- Shows or hides a part of the room's equipment for this player only.
function RoomController.setVisible(station: string, name: string, visible: boolean)
	local part = RoomController.room(station):WaitForChild("Furniture"):FindFirstChild(name)
	if part and part:IsA("BasePart") then
		part.Transparency = if visible then 0 else 1
	end
end

-- The place just outside a room's door.
function RoomController.doorstep(room: Instance): CFrame
	local frame = room:GetAttribute("Frame") :: CFrame
	return frame * CFrame.new(0, 0.12, -Layout.room.Z / 2 - 2)
end

function RoomController.guideTo(station: string?, text: string)
	RoomController.guideAt(
		if station then RoomController.doorstep(RoomController.room(station)) else nil,
		text
	)
end

-- A mark on the floor with a sign that can be seen through walls. `nil` removes it.
function RoomController.guideAt(place: CFrame?, text: string)
	if guide then
		guide:Destroy()
		guide = nil
	end
	if not place then
		return
	end
	local part = Instance.new("Part")
	part.Name = "Guide"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.Transparency = 0.55
	part.Material = Enum.Material.Neon
	part.Color = Theme.warn
	part.Size = Vector3.new(Layout.doorWidth, 0.2, 3)
	part.CFrame = place
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(300, 40)
	gui.StudsOffset = Vector3.new(0, 6, 0)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Theme.surface
	label.TextColor3 = Theme.ink
	label.Font = Theme.bold
	label.TextSize = 18
	label.TextWrapped = true
	label.Text = text
	label.Parent = gui
	Theme.corner(label, Theme.pill)
	gui.Parent = part
	part.Parent = Workspace
	guide = part
end

return RoomController
