--!strict
-- The patient of this player's own station: posture, clothes, moving joints, and the
-- points a tool can be used on. All of it is local, so players do not share patients.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Config = require(Shared.Config)
local Figure = require(Shared.Body.Figure)
local Layout = require(Shared.Body.Layout)
local Locale = require(script.Parent.Locale)
local Places = require(Shared.Content.Places) :: any
local Points = require(Shared.Body.Points)
local Skeleton = require(Shared.Body.Skeleton)
local Types = require(Shared.Types)

local MARKER_SIZE = 0.19
local NEXT = Color3.fromRGB(245, 158, 11)
local HOVER = Color3.fromRGB(255, 255, 255)
local SWING_SECONDS = 4

type Marker = { part: Part, bone: string, offset: Vector3 }

local PatientController = {}

local folder: Folder? = nil
local figure: Figure.Figure? = nil
local start: Types.StationStart? = nil
local roomModel: Instance? = nil
local roomFrame = CFrame.new()
local placement: Skeleton.Placement = Skeleton.shape("Stand")
local markers: { Marker } = {}
local talkSpot: Part? = nil
local swinging = 0 -- counts movements, so a new one stops the last
local moved: { [BasePart]: CFrame } = {} -- equipment to put back

local SMALL = { baby = 0.4, child = 0.55 }

local function look(patient: { sex: string, kind: string? }): Figure.Look
	local colors = Build.colors
	local small = if patient.kind then SMALL[patient.kind] else nil
	return {
		top = if small then Color3.fromRGB(244, 200, 96) else colors.gown,
		bottom = colors.trousers,
		female = patient.sex == "F" and patient.kind ~= "baby",
		scale = small,
		bigHead = small ~= nil,
	}
end

local function refresh()
	local current = figure
	if not current then
		return
	end
	for _, marker in markers do
		marker.part.CFrame = current:at(marker.bone, marker.offset)
	end
	if talkSpot then
		talkSpot.CFrame = current:at("Head", Vector3.new(0, 0.6, -0.4))
	end
end

-- The sliding bars rest on the patient.
local function slide(name: string, to: CFrame?)
	local furniture = if roomModel then roomModel:FindFirstChild("Furniture") else nil
	local part = if furniture then furniture:FindFirstChild(name) else nil
	if not part or not part:IsA("BasePart") then
		return
	end
	moved[part] = moved[part] or part.CFrame
	part.CFrame = to or moved[part]
end

function PatientController.apply(room: Types.RoomState)
	local current, info = figure, start
	if not current or not info then
		return
	end
	swinging += 1
	local spot = Layout.spot(info.station, room.posture)
	placement = Skeleton.shape(spot.shape)
	current:pose(roomFrame * spot.frame, placement)
	current:setCovered(info.clothing, room.covered)
	refresh()
	if room.posture == "OnStadiometer" then
		local top = roomFrame:PointToObjectSpace(current:at("Head", Vector3.new(0, 1.2, 0)).Position)
		local rest = Layout.stadiometer
		slide("HeadBar", roomFrame * CFrame.new(rest.X, top.Y, rest.Z + 0.05))
	else
		slide("HeadBar", nil)
	end
	if room.posture == "OnInfantometer" then
		slide("FootBoard", roomFrame * Layout.babyTable * CFrame.new(0, 3.2, 1.05))
	else
		slide("FootBoard", nil)
	end
end

function PatientController.show(info: Types.StationStart, room: Instance): BasePart?
	PatientController.clear()
	start = info
	roomModel = room
	roomFrame = room:GetAttribute("Frame") :: CFrame
	if info.noPatient then
		return nil
	end
	local container = Instance.new("Folder")
	container.Name = "LocalPatient"
	container.Parent = room
	folder = container
	figure = Figure.new(container, "Patient", look(info.patient))
	if info.patient.kind then
		local mother = Figure.new(container, "Mother", {
			top = Color3.fromRGB(196, 120, 140),
			bottom = Build.colors.trousers,
			longSleeves = true,
			female = true,
		})
		mother:pose(roomFrame * Layout.guestChair * CFrame.new(0, Layout.seat, 0), Skeleton.shape("Sit"))
	end
	local spot = Build.part(
		container,
		"TalkSpot",
		Vector3.one * 0.3,
		CFrame.new(),
		Build.colors.marker,
		{ transparency = 1, collide = false }
	)
	talkSpot = spot
	PatientController.apply(info.room)
	return spot
end

function PatientController.hidePoints()
	for _, marker in markers do
		marker.part:Destroy()
	end
	markers = {}
end

-- Shows points to click. `joints` shows the joints instead of the places on the body.
-- `isNext` marks the points of the next step, in Practice only.
function PatientController.showPoints(
	joints: boolean,
	isNext: ((id: string) -> boolean)?,
	onClick: (id: string) -> ()
)
	PatientController.hidePoints()
	local container, info = folder, start
	if not container or not info then
		return
	end
	local ids = {}
	if joints then
		for joint in info.rom do
			table.insert(ids, joint)
		end
	else
		ids = info.places
	end
	local source: any = if joints then Points.joints else Points.body
	for _, id in ids do
		local point = source[id]
		if not point then
			continue
		end
		local color = if isNext and isNext(id) then NEXT else Build.colors.marker
		local part = Build.part(
			container,
			"Point_" .. id,
			Vector3.one * (if joints then MARKER_SIZE * 1.6 else MARKER_SIZE),
			CFrame.new(),
			color,
			{ shape = Enum.PartType.Ball, collide = false, material = Enum.Material.Neon }
		)
		local detector = Instance.new("ClickDetector")
		detector.MaxActivationDistance = Config.reach
		detector.Parent = part
		-- Names help while practising, but would give the answer away in an exam.
		local label: BillboardGui? = nil
		if info.mode == "Practice" then
			local gui = Instance.new("BillboardGui")
			gui.Size = UDim2.fromOffset(220, 26)
			gui.StudsOffset = Vector3.new(0, 0.35, 0)
			gui.AlwaysOnTop = true
			gui.Enabled = false
			local text = Instance.new("TextLabel")
			text.Size = UDim2.fromScale(1, 1)
			text.BackgroundTransparency = 1
			text.Font = Enum.Font.BuilderSansBold
			text.TextSize = 17
			text.TextColor3 = Color3.new(1, 1, 1)
			text.TextStrokeTransparency = 0.2
			text.Text = Locale.pick(Places[if joints then id .. "Joint" else id])
			text.Parent = gui
			gui.Parent = part
			label = gui
		end
		detector.MouseClick:Connect(function()
			onClick(id)
		end)
		detector.MouseHoverEnter:Connect(function()
			part.Color = HOVER
			if label then
				label.Enabled = true
			end
		end)
		detector.MouseHoverLeave:Connect(function()
			part.Color = color
			if label then
				label.Enabled = false
			end
		end)
		table.insert(markers, { part = part, bone = point.part, offset = point.offset })
	end
	refresh()
end

-- Plays a joint movement, first on the healthy side.
function PatientController.move(movement: string, limited: boolean)
	local current = figure
	if not current then
		return
	end
	swinging += 1
	local mine = swinging
	local elapsed = 0
	task.spawn(function()
		while mine == swinging and elapsed < SWING_SECONDS do
			elapsed += RunService.RenderStepped:Wait() or 1 / 60
			if mine ~= swinging then
				return
			end
			local pose = Skeleton.swing(placement.pose, movement, elapsed / SWING_SECONDS, limited)
			current:pose(current.anchor, { root = placement.root, pose = pose })
			refresh()
		end
	end)
end

function PatientController.clear()
	swinging += 1
	PatientController.hidePoints()
	for part, cframe in moved do
		part.CFrame = cframe
	end
	moved = {}
	if folder then
		folder:Destroy()
	end
	folder, figure, start, talkSpot, roomModel = nil, nil, nil, nil, nil
end

return PatientController
