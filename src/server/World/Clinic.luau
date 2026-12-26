--!strict
-- Furniture of the hospital rooms used in shifts, in room coordinates. "Place" spots get a "press E"
-- prompt on each client, and parts with "Item" or "Wash" can be clicked.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AssetRegistry = require(script.Parent.AssetRegistry)
local Build = require(Shared.Body.Build)
local ClinicLayout = require(Shared.Clinic.ClinicLayout)
local Furniture = require(script.Parent.Furniture)
local Layout = require(Shared.Body.Layout)

local kit = Furniture.kit
local colors = Build.colors
local SKY = Color3.fromRGB(14, 165, 233)
local YELLOW = Color3.fromRGB(240, 190, 60)

local v = Vector3.new
local at = CFrame.new

local Clinic = {}

local function screen(frame: CFrame, size: Vector3, lines: { string })
	local part = kit.decor("Monitor", size, frame, colors.dark)
	Build.sign(part, lines, Color3.fromRGB(125, 211, 252))
end

local function poster(frame: CFrame, color: Color3, lines: { string })
	local part = kit.decor("Poster", v(3.2, 2.2, 0.08), frame, color)
	Build.sign(part, lines, colors.paper)
end

local BACK_WALL = 11.55

local function consult()
	local desk = ClinicLayout.desk
	kit.table4(desk, v(6, 2.6, 2.6), colors.wood)
	kit.solid("Drawers", v(1.5, 2, 2), desk * at(2, 1.2, 0), colors.wood)
	for index = 0, 2 do
		kit.decor("DrawerHandle", v(0.6, 0.08, 0.08), desk * at(2, 0.6 + index * 0.62, -1.04), colors.steel)
	end
	kit.decor("Keyboard", v(1.4, 0.08, 0.5), desk * at(1.2, 2.66, -0.6), colors.steel)
	kit.column("MonitorStand", 0.25, 0.7, desk * at(1.2, 2.95, 0.4), colors.steel)
	screen(desk * at(1.2, 3.7, 0.3), v(2, 1.2, 0.12), { "Chart Pasien" })
	-- The clipboard with the patient's chart.
	kit.decor("Clipboard", v(1, 0.08, 1.3), desk * at(-1.2, 2.65, -0.4), colors.trim)
	kit.decor("ClipboardPaper", v(0.84, 0.04, 1.1), desk * at(-1.2, 2.7, -0.45), colors.paper)
	kit.spot("Consult", desk * at(0, 3.4, -0.6))
	kit.chair(ClinicLayout.chair, colors.mattress)
	kit.chair(desk * at(0, 0, -2.9) * CFrame.Angles(0, math.pi, 0), colors.dark)

	-- An examination couch along the wall.
	local couch = ClinicLayout.couch
	kit.couch(couch)
	-- A lamp on the wall above it, and the blood pressure gauge.
	kit.decor("LampArm", v(1.4, 0.12, 0.12), at(12, 8, 6), colors.steel)
	kit.column("LampHead", 1.1, 0.3, at(11.3, 7.9, 6), colors.paper)
	kit.decor("GaugePlate", v(0.1, 1.2, 1), at(12.6, 5.4, 2.4), colors.paper)
	kit.decor("Gauge", v(0.12, 0.7, 0.7), at(12.55, 5.5, 2.4), colors.dark)
	kit.spot("Exam", couch * at(-1.9, 3.2, -1))
	kit.cabinet(at(-11.8, 0, 5.4) * CFrame.Angles(0, math.rad(-90), 0), v(4, 5, 1.6), colors.wood)
	-- Outside, beside the door: who has this room.
	kit.decor("OwnerPlate", v(4.2, 1.3, 0.12), at(5.8, 6.2, -12.4), colors.dark)
	kit.spot("Claim", at(5.6, 4, -13.4))
	poster(at(3, 6.4, BACK_WALL), SKY, { "Tutup mulut saat batuk", "Cover your cough" })
end

local GEAR: { { name: string, size: Vector3, color: Color3, label: string } } = {
	{ name = "N95", size = v(1, 0.4, 0.8), color = colors.paper, label = "N95" },
	{ name = "FaceShield", size = v(1.3, 0.12, 1.3), color = colors.glass, label = "WAJAH" },
	{ name = "Gloves", size = v(1, 0.16, 1), color = Color3.fromRGB(96, 150, 220), label = "SARUNG" },
}

local function decontamination()
	local bench = at(-3, 0, 6)
	kit.table4(bench, v(9.6, 3, 2.8), colors.steel)
	kit.cabinet(at(-11.6, 0, 6) * CFrame.Angles(0, math.rad(-90), 0), v(5, 6.4, 1.8), colors.paper)
	for index, item in GEAR do
		local x = (2 - index) * 2.9
		local place = bench * at(x, 3.02 + item.size.Y / 2, 0.3)
		kit.clickable(kit.decor(item.name, item.size, place, item.color), "Item", item.name)
		local label = kit.decor("Label", v(1.8, 0.5, 0.08), bench * at(x, 2.6, -1.46), colors.trim)
		Build.sign(label, { item.label }, colors.paper)
	end
	kit.spot("Decon", bench * at(0, 3.8, -0.8))
	kit.handWashing()
	kit.column("WasteBin", 1.7, 2.4, at(5, 1.2, 9.6), YELLOW)
	local warning = kit.decor("BiohazardSign", v(1.8, 1.8, 0.06), at(5, 4.4, BACK_WALL), colors.paper)
	Build.picture(warning, AssetRegistry.pictures.biohazard)
	local steps = kit.decor("HandWashingSteps", v(3, 3, 0.06), at(9, 6.2, BACK_WALL), colors.paper)
	Build.picture(steps, AssetRegistry.pictures.handWashing)
	poster(
		at(2, 7, BACK_WALL),
		colors.trim,
		{ "APD: N95, wajah, sarung tangan", "Lepas dengan urutan terbalik" }
	)
end

local function radiology()
	local detector = ClinicLayout.detector
	kit.solid("DetectorPost", v(0.4, 7, 0.4), detector * at(0, 3.5, 1), colors.steel)
	kit.solid("Detector", v(2.8, 2.8, 0.35), detector * at(0, 4.7, 0.6), colors.dark)
	kit.decor("DetectorFrame", v(3, 3, 0.2), detector * at(0, 4.7, 0.75), colors.steel)

	-- The tube points at the plate.
	local tube = detector * at(0, 0, -9)
	kit.solid("TubePost", v(0.5, 9, 0.5), tube * at(1.6, 4.5, 0), colors.steel)
	kit.decor("TubeArm", v(1.8, 0.35, 0.35), tube * at(0.8, 4.7, 0), colors.steel)
	kit.decor("TubeHead", v(1.2, 1.2, 1.5), tube * at(0, 4.7, 0.2), colors.paper)
	local lamp = kit.decor("TubeLamp", v(0.7, 0.7, 0.1), tube * at(0, 4.7, 1), YELLOW)
	lamp.Material = Enum.Material.Neon

	-- The console stands behind a lead screen.
	local console = ClinicLayout.console
	kit.table4(console, v(3.6, 2.8, 2), colors.steel)
	kit.decor("Buttons", v(1.4, 0.12, 0.8), console * at(0, 2.9, -0.2), SKY)
	kit.spot("Xray", console * at(0, 3.6, -0.6))
	local shield = kit.solid("LeadGlass", v(0.25, 7.4, 5), console * at(-2.6, 3.7, 0), colors.glass)
	shield.Transparency = 0.45

	-- The CT scanner: a ring around the table, with its opening towards the door.
	local scanner = ClinicLayout.scanner
	local top = ClinicLayout.scannerTop
	kit.solid("ScannerBase", v(1.8, top - 0.5, 6), scanner * at(0, (top - 0.5) / 2, -0.4), colors.steel)
	kit.solid("ScannerTable", v(2.3, 0.4, 7.6), scanner * at(0, top - 0.2, 0), colors.sheet)
	local ring = scanner * at(0, top + 0.9, 2.7)
	for index = 1, 12 do
		local turn = CFrame.Angles(0, 0, math.rad(index * 30))
		kit.decor("ScannerRing", v(1.9, 1.3, 1.7), ring * turn * at(0, 2.45, 0), colors.paper)
		local glow = kit.decor("ScannerGlow", v(1, 0.1, 0.12), ring * turn * at(0, 1.85, -0.86), SKY)
		glow.Material = Enum.Material.Neon
	end
	kit.spot("Exam", scanner * at(-1.6, 3.4, -2))

	-- Each client draws its own patient's film on this.
	kit.decor("LightboxFrame", v(6.6, 7.6, 0.2), ClinicLayout.lightbox * at(0, 0, 0.1), colors.steel)
	kit.decor("Lightbox", v(6, 7, 0.2), ClinicLayout.lightbox, colors.dark)
end

local function laboratory()
	local bench = at(0, 0, 8)
	kit.table4(bench, v(14, 3, 3), colors.stone)
	for _, x in { -5, 0, 5 } do
		kit.solid("BenchCabinet", v(3.6, 2.4, 2.4), bench * at(x, 1.35, 0.2), colors.paper)
		kit.decor("BenchHandle", v(1, 0.1, 0.08), bench * at(x, 2.2, -1.06), colors.steel)
	end
	kit.cabinet(at(10.6, 0, 10), v(3, 6.6, 2.2), colors.steel) -- the refrigerator for samples
	-- The molecular test machine, with four slots.
	kit.solid("Analyser", v(3.4, 2.4, 2), bench * at(-2.6, 4.2, 0.2), colors.sheet)
	for index = 1, 4 do
		local x = -2.6 + (index - 2.5) * 0.75
		kit.decor(
			"Slot",
			v(0.55, 1.5, 0.1),
			bench * at(x, 4.2, -0.82),
			if index == 2 then SKY else colors.dark
		)
	end
	kit.spot("Sputum", bench * at(-2.6, 3.8, -1.2))
	-- A microscope and a rack of tubes.
	kit.solid("MicroscopeFoot", v(1, 0.2, 1.3), bench * at(3, 3.1, 0), colors.dark)
	kit.decor("MicroscopeArm", v(0.3, 1.5, 0.3), bench * at(3, 3.9, 0.4), colors.steel)
	kit.column(
		"MicroscopeTube",
		0.35,
		1.1,
		bench * at(3, 4.4, 0) * CFrame.Angles(math.rad(25), 0, 0),
		colors.dark
	)
	kit.decor("Rack", v(2, 0.5, 0.8), bench * at(5.4, 3.25, 0), colors.wood)
	for index = 1, 4 do
		kit.column(
			"Tube",
			0.24,
			0.9,
			bench * at(4.5 + index * 0.36, 3.6, 0),
			if index % 2 == 0 then YELLOW else SKY
		)
	end
	-- The blood analyser and its sample tubes.
	local side = at(-9, 0, 2.6)
	kit.table4(side, v(3, 3, 4), colors.paper)
	kit.solid("BloodAnalyser", v(2, 1.7, 2), side * at(-0.2, 3.85, 0.6), colors.sheet)
	kit.decor("BloodScreen", v(0.1, 0.8, 1.2), side * at(0.85, 4.1, 0.6), SKY)
	for index = 1, 3 do
		local tube = side * at(0.7, 3.4, -0.6 - index * 0.35)
		kit.column("BloodTube", 0.22, 0.8, tube, Color3.fromRGB(190, 50, 60))
	end
	kit.spot("Blood", side * at(1, 3.8, -0.4))
	poster(at(6, 7.2, BACK_WALL), SKY, { "TCM: tes utama TB", "TCM: the main TB test" })
end

local function vitals()
	local scale = ClinicLayout.scale
	kit.solid("ScalePlatform", v(2, 0.35, 2), scale * at(0, 0.175, 0), colors.dark)
	kit.column("ScaleColumn", 0.2, 3.9, scale * at(1.5, 1.95, 0.4), colors.steel)
	kit.decor("ScaleDisplay", v(1.4, 0.8, 0.25), scale * at(1.5, 4.2, 0.3), colors.dark)
	local cart = at(4, 0, 4)
	kit.table4(cart, v(3, 2.8, 2), colors.steel)
	screen(cart * at(0, 3.9, 0.3), v(2.2, 1.6, 0.14), { "SpO2  HR", "RR  °C" })
	kit.decor("Oximeter", v(0.45, 0.35, 0.65), cart * at(-0.9, 2.95, -0.5), colors.trim)
	kit.column("Stethoscope", 0.5, 0.2, cart * at(0.8, 2.9, -0.5), colors.dark)
	kit.spot("Vitals", cart * at(0, 3.4, -0.7))
	-- The ECG couch and its machine.
	local couch = ClinicLayout.ecgCouch
	kit.couch(couch)
	kit.solid("EcgCart", v(1.4, 2.9, 1.2), couch * at(-2.7, 1.45, 2.2), colors.steel)
	local paper = kit.decor("EcgScreen", v(1.4, 1, 0.12), couch * at(-2.7, 3.5, 2.2), colors.paper)
	Build.sign(paper, { "EKG" }, Color3.fromRGB(220, 80, 90))
	kit.spot("Ecg", couch * at(-2.3, 3.2, 0.4))
	-- The finger-prick table.
	local small = ClinicLayout.glucose
	kit.table4(small, v(3, 2.6, 1.8), colors.wood)
	kit.decor("Glucometer", v(0.6, 0.16, 0.9), small * at(0.4, 2.7, 0), colors.dark)
	kit.decor("GlucometerScreen", v(0.44, 0.04, 0.4), small * at(0.4, 2.8, 0.15), SKY)
	kit.decor("StripBox", v(0.7, 0.4, 0.5), small * at(-0.7, 2.8, 0.1), colors.trim)
	kit.chair(ClinicLayout.glucoseChair, colors.mattress)
	kit.spot("Glucose", small * at(0, 3.2, -0.6))
	poster(at(5, 7, BACK_WALL), colors.trim, { "Dosis mengikuti berat", "Doses follow weight" })
end

local ROOMS: { [string]: () -> () } = {
	Decon = decontamination,
	Radiology = radiology,
	Lab = laboratory,
	Vitals = vitals,
}

function Clinic.furnish(parent: Instance, id: string, frame: CFrame)
	local place = if string.find(id, "Consult") then consult else ROOMS[id]
	assert(place, `No furniture for the clinic room "{id}"`)
	Furniture.furnish(parent, frame, function()
		place()
		if id ~= "Decon" then
			-- Hand rub beside the door of every other room.
			local pump = kit.decor("HandRub", v(0.8, 1.3, 0.5), Layout.handRub, colors.trim)
			pump.CanQuery = false
		end
	end)
end

return Clinic
