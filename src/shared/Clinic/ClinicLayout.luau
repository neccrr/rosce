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
ClinicLayout.bench = CFrame.new(-26, 0, 14)

export type Spot = { shape: string, frame: CFrame }

-- In room coordinates, except for the bench, which is in the hall.
function ClinicLayout.patient(place: string): Spot
	if place == "Reception" then
		return { shape = "Sit", frame = ClinicLayout.bench * CFrame.new(0, 1.45, -0.1) }
	elseif place == "Radiology" then
		-- Facing the detector plate.
		return { shape = "Stand", frame = ClinicLayout.detector * CFrame.new(0, 0, -1.4) * TURN }
	elseif place == "Vitals" then
		return { shape = "Stand", frame = ClinicLayout.scale * CFrame.new(0, 0.35, 0) }
	end
	return { shape = "Sit", frame = ClinicLayout.chair * CFrame.new(0, Layout.seat, 0) }
end

return ClinicLayout
