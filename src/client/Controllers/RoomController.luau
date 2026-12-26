--!strict
-- Connects the hospital to this player: clickable equipment, "press E" prompts, and
-- the way to a room.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Layout = require(Shared.Body.Layout)
local WayfinderController = require(script.Parent.WayfinderController)

export type Prompt = { action: string, object: string }

local PROMPT_DISTANCE = 8

local RoomController = {}

local prompts: { [string]: ProximityPrompt } = {}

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

-- The floor in front of the spot with this name in a room, or outside the room's door.
function RoomController.spot(room: Instance, name: string): CFrame
	for _, part in room:WaitForChild("Furniture"):GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute("Place") == name then
			return part.CFrame
		end
	end
	return RoomController.doorstep(room)
end

function RoomController.guideTo(station: string?, text: string)
	RoomController.guideAt(
		if station then RoomController.spot(RoomController.room(station), "Examiner") else nil,
		text
	)
end

-- Shows the way to a place from wherever the player walks. `nil` puts the guide away.
function RoomController.guideAt(place: CFrame?, text: string)
	WayfinderController.point(if place then place.Position * Vector3.new(1, 0, 1) else nil, text)
end

return RoomController
