--!strict
-- This player's own patient in the clinic, with a small sign overhead, and the film on
-- the radiology wall.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Figure = require(Shared.Body.Figure)
local Icons = require(Shared.UI.Icons)
local Looks = require(script.Parent.Looks)
local Make = require(Client.UI.Make)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Skeleton = require(Shared.Body.Skeleton)
local Theme = require(Client.UI.UITheme)
local XrayView = require(Client.UI.XrayView)

local FLASH_SECONDS = 0.35

local ClinicPatient = {}

local figure: Figure.Figure? = nil
local shownNumber = 0
local shownAt = ""
local film: Instance? = nil
local shownFilm: string? = nil

local function removeFilm()
	if film then
		film:Destroy()
		film = nil
	end
	shownFilm = nil
end

function ClinicPatient.clear()
	if figure then
		figure:destroy()
		figure = nil
	end
	shownNumber, shownAt = 0, ""
	removeFilm()
end

local function overhead(shown: Figure.Figure, name: string)
	local gui = Make.new("BillboardGui", {
		Name = "Overhead",
		Size = UDim2.fromOffset(190, 34),
		StudsOffset = Vector3.new(0, 1.9, 0),
		MaxDistance = 60,
		AlwaysOnTop = true,
		Parent = shown.model:FindFirstChild("Head"),
	})
	Make.new("Frame", {
		Name = "Panel",
		BackgroundColor3 = Theme.surface,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	}, {
		Make.corner(Theme.pill),
		Make.stroke(),
		Make.new("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(34, 0),
			Size = UDim2.new(1, -46, 1, 0),
			Font = Theme.bold,
			Text = name,
			TextSize = Theme.small,
			TextColor3 = Theme.ink,
		}),
	})
end

local NEEDS: { [string]: string } = {
	goalCall = "wave",
	goalProtect = "shield",
	goalAsk = "message",
	goalOrder = "chart",
	goalWait = "hourglass",
	goalTreat = "pill",
	goalDecon = "check",
}

-- What the patient is waiting for.
local function showNeed(shown: Figure.Figure, goal: ShiftMachine.Goal)
	local name = NEEDS[goal.key]
	for _, order in Choices.orders do
		if order.id == goal.order then
			name = order.icon
		end
	end
	local panel = (shown.model:FindFirstChild("Head") :: any).Overhead.Panel
	if panel:GetAttribute("Need") == name then
		return
	end
	panel:SetAttribute("Need", name)
	local old = panel:FindFirstChild("Icon")
	if old then
		old:Destroy()
	end
	Icons.new(name, 20, Theme.accent, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Parent = panel,
	})
end

-- `roomOf` finds a clinic room by its id.
function ClinicPatient.show(snapshot: ShiftMachine.Snapshot, roomOf: (string) -> Instance)
	local patient = snapshot.patient
	if not patient then
		ClinicPatient.clear()
		return
	end
	local shown = figure
	if not shown or shownNumber ~= snapshot.number then
		ClinicPatient.clear()
		local created = Figure.new(Workspace, "ClinicPatient", Looks.of(patient))
		overhead(created, patient.name)
		figure, shown = created, created
		shownNumber = snapshot.number
	end
	local current = shown :: Figure.Figure
	local where = `{patient.at}:{patient.spot}`
	if shownAt ~= where then
		shownAt = where
		local spot = ClinicLayout.patient(patient.spot)
		local base = CFrame.new()
		if patient.at ~= "Reception" then
			base = roomOf(patient.at):GetAttribute("Frame") :: CFrame
		end
		current:pose(base * spot.frame, Skeleton.shape(spot.shape))
	end
	local goal = snapshot.goal
	if goal then
		showNeed(current, goal)
	end

	local xray = snapshot.orders.Xray
	local wanted = if xray then xray.film else nil
	if wanted ~= shownFilm then
		removeFilm()
		shownFilm = wanted
		if wanted then
			local gui = Make.new("SurfaceGui", {
				Name = "FilmGui",
				Face = Enum.NormalId.Front,
				SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
				PixelsPerStud = 60,
				LightInfluence = 0,
				Parent = roomOf("Radiology"):WaitForChild("Furniture"):WaitForChild("Lightbox"),
			})
			XrayView.render(gui, wanted)
			film = gui
		end
	end
end

-- The X-ray tube lights up for a moment.
function ClinicPatient.flash(room: Instance)
	local lamp = room:WaitForChild("Furniture"):WaitForChild("TubeLamp")
	local light = Make.new("PointLight", { Range = 26, Brightness = 6, Parent = lamp })
	task.delay(FLASH_SECONDS, function()
		light:Destroy()
	end)
end

return ClinicPatient
