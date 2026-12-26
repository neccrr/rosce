--!strict
-- Where things stand in the clinic rooms, in studs from the middle of the floor.
-- -Z is the side with the door. The server builds the rooms from this and sends the
-- patients to them.

local Layout = require(script.Parent.Parent.Body.Layout)

local TURN = CFrame.Angles(0, math.pi, 0)

local ClinicLayout = {}

ClinicLayout.chair = CFrame.new(-2, 0, 6.4)
ClinicLayout.desk = CFrame.new(-2, 0, 3.2)
ClinicLayout.scale = CFrame.new(-3, 0, 6)
ClinicLayout.detector = CFrame.new(-5, 0, 9)
ClinicLayout.console = CFrame.new(7, 0, 0)
ClinicLayout.lightbox = CFrame.new(3, 6, 11.55)
-- The top of the examination couch, the ECG couch and the scanner's table.
ClinicLayout.couch = CFrame.new(9.8, 0, 4)
ClinicLayout.ecgCouch = CFrame.new(9.6, 0, 6)
ClinicLayout.scanner = CFrame.new(9, 0, 6.6)
ClinicLayout.couchTop = 2.1
ClinicLayout.scannerTop = 2.7
ClinicLayout.glucose = CFrame.new(-9, 0, 4.6)
ClinicLayout.glucoseChair = CFrame.new(-9, 0, 7.4)

-- The frame of a room by its place in Choices.rooms.
function ClinicLayout.room(index: number): CFrame
	return Layout.roomFrame(index, true)
end

-- The seats on the two benches in reception.
local BENCHES = { CFrame.new(-26, 0, 14), CFrame.new(-13, 0, 14) }
local SEATS = { 1.1, -1.1, 3.3, -3.3 }
ClinicLayout.seats = {} :: { CFrame }
for _, bench in BENCHES do
	for _, x in SEATS do
		table.insert(ClinicLayout.seats, bench * CFrame.new(x, 1.45, -0.1))
	end
end
-- The middle of the sliding doors, and where patients appear, on the path outside.
ClinicLayout.entranceDoor = Vector3.new(-19.5, 0, Layout.reception.Y)
ClinicLayout.entrance = Vector3.new(-19.5, 0, 25)
ClinicLayout.foyer = Vector3.new(-19.5, 0, 9.8)

export type Spot = { shape: string, frame: CFrame, way: { Vector3 } }

local couchTop = CFrame.new(0, ClinicLayout.couchTop, 0)

-- Where the patient is for each thing done in a room, and the way there from the
-- middle of the room, around the furniture. "Consult" is the chair at the desk.
ClinicLayout.spots = {
	Consult = {
		shape = "Sit",
		frame = ClinicLayout.chair * CFrame.new(0, Layout.seat, 0),
		way = { Vector3.new(3, 0, -3), Vector3.new(2.6, 0, 6.2) },
	},
	Exam = {
		shape = "Lie",
		frame = ClinicLayout.couch * couchTop,
		way = { Vector3.new(6.9, 0, 2) },
	},
	Xray = {
		shape = "Stand", -- facing the detector plate
		frame = ClinicLayout.detector * CFrame.new(0, 0, -1.4) * TURN,
		way = { Vector3.new(0, 0, 5), Vector3.new(-4.4, 0, 6.8) },
	},
	Ct = {
		shape = "Lie",
		frame = ClinicLayout.scanner * CFrame.new(0, ClinicLayout.scannerTop, 0),
		way = { Vector3.new(2, 0, 4.4), Vector3.new(6.8, 0, 4.4) },
	},
	Vitals = {
		shape = "Stand",
		frame = ClinicLayout.scale * CFrame.new(0, 0.35, 0),
		way = { Vector3.new(-3, 0, 3.6) },
	},
	Ecg = {
		shape = "Lie",
		frame = ClinicLayout.ecgCouch * couchTop,
		way = { Vector3.new(7, 0, -1), Vector3.new(7, 0, 3.6) },
	},
	Glucose = {
		shape = "Sit",
		frame = ClinicLayout.glucoseChair * CFrame.new(0, Layout.seat, 0),
		way = { Vector3.new(-6, 0, 1), Vector3.new(-6.4, 0, 7.2) },
	},
} :: { [string]: Spot }

return ClinicLayout
