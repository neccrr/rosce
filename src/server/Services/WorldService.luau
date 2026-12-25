--!strict
-- Builds the lobby and exam hall, and moves players around in them.

local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local World = script.Parent.Parent.World
local Build = require(World.Build)
local ContentIndex = require(Shared.Logic.ContentIndex)
local Figure = require(World.Figure)
local Props = require(World.Props)
local Regions = require(World.Regions)

local CHARACTERS = "Characters"
local LOBBY_CENTRE = Vector3.new(-80, 0, 0)
local ROW_OFFSET = 22 -- distance from the aisle to each row of patients
local BAY_WIDTH = 30
local CLICK_DISTANCE = 48

local WorldService = {}

local marks: { [string]: CFrame } = {}

local function addTarget(part: Part, name: string)
	part:SetAttribute("Target", name)
	local detector = Instance.new("ClickDetector")
	detector.MaxActivationDistance = CLICK_DISTANCE
	detector.Parent = part
end

local function buildStation(parent: Instance, id: string, number: number, frame: CFrame)
	local colors = Build.colors
	local model = Instance.new("Model")
	model.Name = id

	-- Bay walls and sign.
	local wall = Build.part(
		model,
		"BackWall",
		Vector3.new(BAY_WIDTH, 11, 0.5),
		frame * CFrame.new(0, 5.5, 5),
		colors.wall
	)
	Build.part(model, "Trim", Vector3.new(BAY_WIDTH, 0.4, 0.6), frame * CFrame.new(0, 8.1, 5), colors.trim)
	for _, x in { BAY_WIDTH / 2, -BAY_WIDTH / 2 } do
		Build.part(model, "SideWall", Vector3.new(0.5, 8, 14), frame * CFrame.new(x, 4, -2), colors.wall)
	end
	local title = ContentIndex.title(id)
	local sign = Build.part(
		model,
		"Sign",
		Vector3.new(12, 1.8, 0.2),
		wall.CFrame * CFrame.new(0, 4.1, -0.45),
		colors.paper,
		{ collide = false }
	)
	Build.sign(sign, { `{number}. {title.ID}`, title.EN }, colors.dark)

	-- People.
	Figure.build(model, "Patient", frame, { top = colors.gown, bottom = colors.trousers, sleeves = false })
	local examinerFrame = frame * CFrame.new(-4.5, 0, 2.6) * CFrame.Angles(0, math.rad(-15), 0)
	Figure.build(
		model,
		"Examiner",
		examinerFrame,
		{ top = colors.coat, bottom = colors.dark, sleeves = true }
	)
	local clipboard = Build.part(
		model,
		"Clipboard",
		Vector3.new(0.9, 1.2, 0.08),
		examinerFrame * CFrame.new(0.3, 3.5, -0.75) * CFrame.Angles(math.rad(-25), 0, 0),
		colors.trim,
		{ collide = false }
	)
	Build.part(
		model,
		"Checklist",
		Vector3.new(0.75, 1, 0.04),
		clipboard.CFrame * CFrame.new(0, 0, -0.06),
		colors.paper,
		{ collide = false }
	)

	-- Equipment and clickable targets.
	if Props[id] then
		Props[id](model, frame)
	end
	local content = ContentIndex.get(id)
	if content and type(content.checklist) == "table" and type(content.checklist.tools) == "table" then
		local added: { [string]: boolean } = {}
		for _, tool in content.checklist.tools do
			for _, target in if tool.instant then {} else tool.targets or {} do
				if added[target] then
					continue
				end
				added[target] = true
				local offset = Regions[target]
				local prop = model:FindFirstChild(target)
				if offset then
					local region = Build.part(
						model,
						target,
						Vector3.one * 0.24,
						frame * CFrame.new(offset),
						colors.marker,
						{ shape = Enum.PartType.Ball, transparency = 1, collide = false }
					)
					region:SetAttribute("BodyRegion", true)
					addTarget(region, target)
				elseif prop and prop:IsA("Part") then
					addTarget(prop, target)
				else
					warn(`[World] {id}: nothing in the station is called "{target}"`)
				end
			end
		end
	end

	-- The client reads these to place its camera. Both aim low, because the tool bar
	-- covers the bottom of the screen.
	model:SetAttribute("CameraWhole", frame * CFrame.lookAt(Vector3.new(0, 2.6, -16), Vector3.new(0, 2.2, 0)))
	model:SetAttribute(
		"CameraTorso",
		frame * CFrame.lookAt(Vector3.new(0.3, 2.8, -6.8), Vector3.new(0.3, 2.75, 0))
	)
	marks[id] = frame * CFrame.new(0, 3, -19) * CFrame.Angles(0, math.pi, 0)
	model.Parent = parent
end

function WorldService.build(stationOrder: { string })
	local colors = Build.colors
	local root = Instance.new("Folder")
	root.Name = "OsceWorld"

	-- One floor for the lobby and the hall, with a doorway between them.
	Build.part(root, "Floor", Vector3.new(160, 1, 64), CFrame.new(-28, -0.5, 0), colors.floor)
	Build.part(root, "Aisle", Vector3.new(96, 0.1, 10), CFrame.new(0, 0.02, 0), colors.aisle)
	for _, z in { 32, -32 } do
		Build.part(root, "OuterWall", Vector3.new(160, 14, 1), CFrame.new(-28, 7, z), colors.wall)
	end
	for _, x in { 52, -108 } do
		Build.part(root, "EndWall", Vector3.new(1, 14, 64), CFrame.new(x, 7, 0), colors.wall)
	end
	for _, z in { 19, -19 } do
		Build.part(root, "LobbyWall", Vector3.new(1, 14, 26), CFrame.new(-52, 7, z), colors.wall)
	end
	local board = Build.part(
		root,
		"WelcomeBoard",
		Vector3.new(20, 5, 0.4),
		CFrame.lookAt(Vector3.new(-80, 7, -31), Vector3.new(-80, 7, 0)),
		colors.trim
	)
	Build.sign(board, { "OSCE Sim", "Latihan ujian keterampilan klinis" }, colors.paper)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(12, 0.2, 12)
	spawn.Color = colors.aisle
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.CFrame = CFrame.lookAt(LOBBY_CENTRE + Vector3.new(0, 0.1, 0), Vector3.new(-80, 0.1, -10))
	spawn.Parent = root

	local stations = Instance.new("Folder")
	stations.Name = "Stations"
	-- Clockwise: along one side of the aisle, then back along the other.
	for index, id in stationOrder do
		local firstRow = index <= 3
		local column = if firstRow then index - 2 else 5 - index
		local side = if firstRow then -1 else 1
		local position = Vector3.new(column * (BAY_WIDTH + 2), 0, side * ROW_OFFSET)
		buildStation(stations, id, index, CFrame.lookAt(position, position * Vector3.new(1, 0, 0)))
	end
	stations.Parent = root
	root.Parent = Workspace

	-- Several players can stand at one station without pushing each other.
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

local function place(player: Player, cframe: CFrame, hold: boolean)
	local character = player.Character
	local root = if character then character:WaitForChild("HumanoidRootPart", 5) else nil
	if character and root and root:IsA("BasePart") then
		root.Anchored = hold
		character:PivotTo(cframe)
	end
end

-- Holds the player behind the station camera, facing the patient.
function WorldService.seat(player: Player, station: string)
	place(player, marks[station], true)
end

function WorldService.returnToLobby(player: Player)
	place(player, CFrame.new(LOBBY_CENTRE + Vector3.new(0, 4, 0)), false)
end

return WorldService
