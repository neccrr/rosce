--!strict
-- Where things stand in an exam room, in studs from the middle of the room's floor.
-- -Z is the side with the door. The server builds the furniture from this, and each
-- client puts its own patient on it.

local function facing(x: number, y: number, z: number, degrees: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(degrees), 0)
end

local Layout = {}

Layout.room = Vector3.new(26, 12, 24)
Layout.doorWidth = 6

-- The atrium in the middle of the hospital. Everything leads off it.
Layout.hall = { middle = Vector3.new(-32, 0, 0), half = Vector2.new(32, 20), height = 19 }
-- The doors to the emergency bay and to the outside, in the south wall of the atrium.
Layout.emergencyDoor = Vector3.new(-13, 0, 20)
Layout.entranceDoor = Vector3.new(-32, 0, 20)
-- The emergency bay reaches from the atrium to its own doors.
Layout.emergency = { middle = Vector3.new(-13, 0, 32), half = Vector2.new(13, 12) }

-- A corridor with rooms on both sides. Its frame stands where it leaves the atrium, with
-- X along the corridor.
export type Wing = { frame: CFrame, half: number, columns: number }
Layout.wings = {
	Osce = { frame = CFrame.new(), half = 7, columns = 4 },
	Poli = { frame = facing(-64, 0, 0, 180), half = 7, columns = 3 },
	Diagnostics = { frame = facing(-32, 0, -20, 90), half = 5, columns = 2 },
} :: { [string]: Wing }

function Layout.wingLength(wing: Wing): number
	return wing.columns * Layout.room.X
end

-- The rooms are numbered from the atrium. `side` is 1 or -1, to the corridor's Z and
-- away from it. The room's -Z points to the corridor.
function Layout.wingRoom(wing: Wing, column: number, side: number): CFrame
	local along, across = (column - 0.5) * Layout.room.X, side * (wing.half + Layout.room.Z / 2)
	return wing.frame * facing(along, 0, across, if side < 0 then 180 else 0)
end

-- The room of an OSCE station: odd ones to the north and even ones to the south.
function Layout.stationRoom(index: number): CFrame
	return Layout.wingRoom(Layout.wings.Osce, (index + 1) // 2, if index % 2 == 1 then -1 else 1)
end

Layout.bed = CFrame.new(-6, 0, 4)
Layout.bedTop = 2.4
Layout.chair = CFrame.new(-1, 0, 4)
Layout.seat = 1.15
Layout.guestChair = facing(-9.5, 0, -7.5, 150)
Layout.sink = facing(11.6, 0, 8, 90)
Layout.handRub = facing(12.5, 4.2, 4.6, 90)
Layout.trolley = CFrame.new(7.2, 0, 10.4)
Layout.examiner = facing(8.8, 0, -7.6, 125)
Layout.scale = CFrame.new(2.6, 0, 9.4)
Layout.stadiometer = CFrame.new(-1.4, 0, 10.2)
Layout.babyTable = CFrame.new(11, 0, -0.6)
Layout.ppeTable = CFrame.new(0, 0, 4)

export type Spot = { shape: string, frame: CFrame }

local SPOTS: { [string]: Spot } = {
	Stand = { shape = "Stand", frame = CFrame.new(1.5, 0, 1.5) },
	Sit = { shape = "Sit", frame = facing(-4.9, Layout.bedTop, 3.6, -90) },
	Lie = { shape = "Lie", frame = CFrame.new(-6, Layout.bedTop, 3.8) },
	LieBent = { shape = "LieBent", frame = CFrame.new(-6, Layout.bedTop, 3.8) },
	Prone = { shape = "Prone", frame = CFrame.new(-6, Layout.bedTop, 3.8) },
	OnScale = { shape = "Stand", frame = Layout.scale * CFrame.new(0, 0.35, 0) },
	OnStadiometer = { shape = "Stand", frame = Layout.stadiometer * CFrame.new(0, 0.2, 0) },
	OnBabyScale = { shape = "Lie", frame = Layout.babyTable * CFrame.new(0, 3.05, -2.2) },
	OnInfantometer = { shape = "Lie", frame = Layout.babyTable * CFrame.new(0, 2.85, 2.25) },
	OnMother = { shape = "Sit", frame = Layout.guestChair * CFrame.new(0, Layout.seat + 0.62, -0.75) },
}

-- Rooms where the patient sits on a chair instead of the bed.
local CHAIR_ROOMS = { Anamnesis = true }

function Layout.hasChair(station: string): boolean
	return CHAIR_ROOMS[station] == true
end

function Layout.spot(station: string, posture: string): Spot
	if posture == "Sit" and CHAIR_ROOMS[station] then
		return { shape = "Sit", frame = Layout.chair * CFrame.new(0, Layout.seat, 0) }
	end
	local spot = SPOTS[posture]
	assert(spot, `Unknown posture "{posture}"`)
	return spot
end

return Layout
