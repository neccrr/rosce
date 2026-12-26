--!strict
-- Where things stand in the clinic rooms, in studs from the middle of the floor.
-- -Z is the side with the door. The server builds the rooms from this, and each
-- client puts its own patient in them.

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
ClinicLayout.bench = CFrame.new(-26, 0, 14)

export type Spot = { shape: string, frame: CFrame }

-- `place` is a room, or the test being done there. In room coordinates, except for the
-- bench, which is in the hall.
function ClinicLayout.patient(place: string): Spot
	if place == "Reception" then
		return { shape = "Sit", frame = ClinicLayout.bench * CFrame.new(0, 1.45, -0.1) }
	elseif place == "Xray" then
		-- Facing the detector plate.
		return { shape = "Stand", frame = ClinicLayout.detector * CFrame.new(0, 0, -1.4) * TURN }
	elseif place == "Vitals" then
		return { shape = "Stand", frame = ClinicLayout.scale * CFrame.new(0, 0.35, 0) }
	elseif place == "Exam" then
		return { shape = "Lie", frame = ClinicLayout.couch * CFrame.new(0, ClinicLayout.couchTop, 0) }
	elseif place == "Ecg" then
		return { shape = "Lie", frame = ClinicLayout.ecgCouch * CFrame.new(0, ClinicLayout.couchTop, 0) }
	elseif place == "Ct" then
		return { shape = "Lie", frame = ClinicLayout.scanner * CFrame.new(0, ClinicLayout.scannerTop, 0) }
	elseif place == "Glucose" then
		return { shape = "Sit", frame = ClinicLayout.glucoseChair * CFrame.new(0, Layout.seat, 0) }
	end
	return { shape = "Sit", frame = ClinicLayout.chair * CFrame.new(0, Layout.seat, 0) }
end

return ClinicLayout
