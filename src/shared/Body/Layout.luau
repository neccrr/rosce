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
Layout.corridor = 7 -- half the width of the corridor
Layout.reception = Vector2.new(38, 17) -- length of the hall, and half its width

-- The OSCE rooms lie on one side of reception, and the rooms for shifts on the other.
-- Odd rooms are on one side of the corridor and even rooms on the other. The frame's -Z
-- points to the corridor.
function Layout.roomFrame(index: number, forShifts: boolean): CFrame
	local along = ((index - 1) // 2) * Layout.room.X + Layout.room.X / 2
	local x = if forShifts then -Layout.reception.X - along else along
	local z = Layout.corridor + Layout.room.Z / 2
	if index % 2 == 1 then
		return CFrame.new(x, 0, -z) * CFrame.Angles(0, math.pi, 0)
	end
	return CFrame.new(x, 0, z)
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
