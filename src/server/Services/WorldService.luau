--!strict
-- Puts the hospital in the Workspace, and knows which room a player is in.

local Lighting = game:GetService("Lighting")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local World = script.Parent.Parent.World
local Build = require(Shared.Body.Build)
local ContentIndex = require(Shared.Logic.ContentIndex)
local Furniture = require(World.Furniture)
local Choices = require(Shared.Content.Clinic.Choices)
local Clinic = require(World.Clinic)
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Hospital = require(World.Hospital)
local Layout = require(Shared.Body.Layout)
local Types = require(Shared.Types)

local CHARACTERS = "Characters"
local DOOR_MARGIN = 3 -- standing in the doorway still counts as inside

local WorldService = {}

type Area = { frame: CFrame, half: Vector3 }

local areas: { [string]: Area } = {}

-- `resolved` holds the checklists of the stations that can be played.
function WorldService.build(order: { string }, resolved: { [string]: Types.Checklist })
	local root = Instance.new("Folder")
	root.Name = "OsceWorld"
	local titles = {}
	for _, station in order do
		table.insert(titles, ContentIndex.title(station))
	end
	local clinicTitles = {}
	for _, room in Choices.rooms do
		table.insert(clinicTitles, room.name)
	end
	local rooms, clinicRooms = Hospital.build(root, titles, clinicTitles)
	local half = Layout.room / 2
	areas.Reception = Hospital.hall
	for index, room in Choices.rooms do
		local frame = ClinicLayout.room(index)
		areas[room.id] = { frame = frame, half = half }
		clinicRooms[index]:SetAttribute("Clinic", room.id)
		clinicRooms[index]:SetAttribute("Frame", frame)
		Clinic.furnish(clinicRooms[index], room.id, frame)
	end

	for index, station in order do
		local frame = Hospital.roomFrame(index)
		areas[station] = { frame = frame, half = half }
		local room = rooms[index]
		room:SetAttribute("Station", station)
		room:SetAttribute("Frame", frame)
		local checklist = resolved[station]
		local tools = {}
		for _, tool in if checklist then checklist.tools else {} do
			if not tool.hands then
				table.insert(tools, tool.id)
			end
		end
		Furniture.build(room, station, frame, tools, checklist ~= nil and checklist.noPatient)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "ReceptionSpawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(8, 0.2, 8)
	spawn.Color = Build.colors.aisle
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.CFrame = Hospital.spawn
	spawn.Parent = root
	root.Parent = Workspace

	-- Even light indoors, without dark corners.
	Lighting.Ambient = Color3.fromRGB(112, 116, 122)
	Lighting.OutdoorAmbient = Color3.fromRGB(112, 116, 122)
	Lighting.Brightness = 0.8
	Lighting.ClockTime = 12

	-- Several players can work in one room without pushing each other.
	PhysicsService:RegisterCollisionGroup(CHARACTERS)
	PhysicsService:CollisionGroupSetCollidable(CHARACTERS, CHARACTERS, false)
end

function WorldService.prepareCharacter(character: Model)
	local function assign(instance: Instance)
		if instance:IsA("BasePart") then
			instance.CollisionGroup = CHARACTERS
		end
	end
	character.DescendantAdded:Connect(assign)
	for _, instance in character:GetDescendants() do
		assign(instance)
	end
end

-- `id` is an OSCE station, a clinic room or "Reception".
function WorldService.isInRoom(player: Player, id: string): boolean
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local area = areas[id]
	if not root or not root:IsA("BasePart") or not area then
		return false
	end
	local place = area.frame:PointToObjectSpace(root.CFrame.Position)
	local half = area.half
	return math.abs(place.X) <= half.X + 1 and place.Z <= half.Z + 1 and place.Z >= -half.Z - DOOR_MARGIN
end

return WorldService
