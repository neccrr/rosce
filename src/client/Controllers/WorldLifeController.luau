--!strict
-- Small things that make the building feel alive, played on each player's own device:
-- the sliding entrance, the wall clocks and a soft chime from the speakers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local AudioController = require(script.Parent.AudioController)
local ClinicLayout = require(ReplicatedStorage.Shared.Clinic.ClinicLayout)
local RoomController = require(script.Parent.RoomController)

local CHECK_SECONDS = 0.2
local OPEN_DISTANCE = 9
local SLIDE = 4.5
local CHIME_FROM, CHIME_TO = 100, 200 -- seconds between chimes
local MOTION = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local WorldLifeController = {}

local isOpen = false
local doors: { { part: BasePart, closed: CFrame, side: number } } = {}

local function isNear(model: Instance?): boolean
	local root = if model then model:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return false
	end
	local away = root.CFrame.Position - ClinicLayout.entranceDoor
	return Vector3.new(away.X, 0, away.Z).Magnitude < OPEN_DISTANCE
end

local function someoneNear(patients: Instance): boolean
	for _, patient in patients:GetChildren() do
		if isNear(patient) then
			return true
		end
	end
	for _, player in Players:GetPlayers() do
		if isNear(player.Character) then
			return true
		end
	end
	return false
end

local function slide(open: boolean)
	isOpen = open
	for _, door in doors do
		local place = if open then door.closed + Vector3.xAxis * door.side * SLIDE else door.closed
		TweenService:Create(door.part, MOTION, { CFrame = place }):Play()
	end
	AudioController.play("door", { at = doors[1].part })
end

function WorldLifeController.start()
	local building = RoomController.building()
	for _, side in { 1, -1 } do
		local part = building:WaitForChild(if side == 1 then "EntranceRight" else "EntranceLeft") :: BasePart
		table.insert(doors, { part = part, closed = part.CFrame, side = side })
	end
	local clocks: { TextLabel } = {}
	for _, part in building:GetChildren() do
		if part.Name == "WallClock" then
			local face = part:FindFirstChildWhichIsA("TextLabel", true)
			if face then
				table.insert(clocks, face)
			end
		end
	end

	local random = Random.new()
	task.spawn(function()
		local patients = Workspace:WaitForChild("ClinicPatients")
		local shownTime = ""
		local chimeAt = os.clock() + random:NextNumber(CHIME_FROM, CHIME_TO)
		while true do
			local open = someoneNear(patients)
			if open ~= isOpen then
				slide(open)
			end
			local now = os.date("%H:%M") :: string
			if now ~= shownTime then
				shownTime = now
				for _, face in clocks do
					face.Text = now
				end
			end
			if os.clock() >= chimeAt then
				chimeAt = os.clock() + random:NextNumber(CHIME_FROM, CHIME_TO)
				AudioController.play("announcement")
			end
			task.wait(CHECK_SECONDS)
		end
	end)
end

return WorldLifeController
