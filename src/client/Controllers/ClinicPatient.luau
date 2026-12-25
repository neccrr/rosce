--!strict
-- This player's own patient in the clinic, with a small sign overhead, and the film on
-- the radiology wall.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Figure = require(Shared.Body.Figure)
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
	Make.new("TextLabel", {
		Name = "Label",
		BackgroundColor3 = Theme.surface,
		Size = UDim2.fromScale(1, 1),
		Font = Theme.bold,
		TextSize = Theme.small,
		TextColor3 = Theme.ink,
		Text = name,
		Parent = gui,
	}, { Make.corner(Theme.pill), Make.stroke() })
end

local NEEDS: { [string]: string } = {
	goalCall = "👋",
	goalProtect = "😷",
	goalAsk = "💬",
	goalOrder = "📋",
	goalWait = "⏳",
	goalTreat = "💊",
	goalDecon = "✅",
}
local PLACE_ICONS: { [string]: string } = { Radiology = "☢", Vitals = "⚖", Lab = "🧪" }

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
	if shownAt ~= patient.at then
		shownAt = patient.at
		local spot = ClinicLayout.patient(patient.at)
		local base = CFrame.new()
		if patient.at ~= "Reception" then
			base = roomOf(patient.at):GetAttribute("Frame") :: CFrame
		end
		current:pose(base * spot.frame, Skeleton.shape(spot.shape))
	end
	local goal = snapshot.goal
	if goal then
		local icon = if goal.key == "goalExamine" then PLACE_ICONS[goal.place] else NEEDS[goal.key]
		local head = current.model:FindFirstChild("Head") :: any
		head.Overhead.Label.Text = `{icon or ""} {patient.name}`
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
