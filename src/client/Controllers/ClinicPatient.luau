--!strict
-- The sign over the head of this player's own patient, and the film on the radiology
-- wall. The patient itself is played by PatientActors.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local Choices = require(Shared.Content.Clinic.Choices)
local Icons = require(Shared.UI.Icons)
local Make = require(Client.UI.Make)
local PatientActors = require(script.Parent.PatientActors)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Theme = require(Client.UI.UITheme)
local XrayView = require(Client.UI.XrayView)

local FLASH_SECONDS = 0.35
local RETRY_SECONDS = 0.2
local FAR, CLOSE = 60, 14 -- studs from which the sign can be read

local ClinicPatient = {}

local sign: BillboardGui? = nil
local shownId = ""
local shownNeed = ""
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
	if sign then
		sign:Destroy()
		sign = nil
	end
	shownId = ""
	removeFilm()
end

local function overhead(head: Instance, name: string): BillboardGui
	local gui = Make.new("BillboardGui", {
		Name = "Overhead",
		Size = UDim2.fromOffset(190, 34),
		StudsOffset = Vector3.new(0, 1.9, 0),
		MaxDistance = FAR,
		AlwaysOnTop = true,
		Adornee = head,
		Parent = head,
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
	return gui
end

local NEEDS: { [string]: string } = {
	goalCall = "wave",
	goalProtect = "shield",
	goalAsk = "message",
	goalOrder = "chart",
	goalWait = "hourglass",
	goalTreat = "pill",
	goalDecon = "check",
	goalTeam = "users",
}

-- What the patient is waiting for.
local function showNeed(gui: BillboardGui, goal: ShiftMachine.Goal)
	local name = NEEDS[goal.key]
	for _, order in Choices.orders do
		if order.id == goal.order then
			name = order.icon
		end
	end
	local panel = (gui :: any).Panel
	local old = panel:FindFirstChild("Icon")
	if old and shownNeed == name then
		return
	elseif old then
		old:Destroy()
	end
	shownNeed = name
	Icons.new(name, 20, Theme.accent, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Parent = panel,
	})
end

-- Puts the sign on the patient, who may arrive a little later than the shift's state.
local function showSign(id: string, name: string, goal: ShiftMachine.Goal)
	if shownId ~= id then
		ClinicPatient.clear()
		shownId = id
	end
	if not sign then
		local model = PatientActors.find(id)
		if not model then
			task.delay(RETRY_SECONDS, function()
				if shownId == id and not sign then
					showSign(id, name, goal)
				end
			end)
			return
		end
		sign = overhead(model:FindFirstChild("Head") :: Instance, name)
	end
	showNeed(sign :: BillboardGui, goal)
	-- From afar the way marker already points at this patient; both would overlap.
	local isMarked = goal.place ~= "Reception" and goal.place ~= "Decon"
	(sign :: BillboardGui).MaxDistance = if isMarked then CLOSE else FAR
end

-- `roomOf` finds a clinic room by its id.
function ClinicPatient.show(snapshot: ShiftMachine.Snapshot, roomOf: (string) -> Instance)
	local patient, goal = snapshot.patient, snapshot.goal
	if not patient or not goal then
		ClinicPatient.clear()
		return
	end
	showSign(patient.id, patient.name, goal)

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
