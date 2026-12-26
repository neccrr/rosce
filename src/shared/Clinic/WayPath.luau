--!strict
-- The way for the glowing path on the floor: from one place in the hospital to another,
-- through the doors and along the corridor. Pure functions.

local Layout = require(script.Parent.Parent.Body.Layout)

local HALL = Layout.hall
local INSIDE = 2.6 -- how far inside a door the path turns
local TURN = 3 -- studs cut from each corner to round it
local LANE = 4.4 -- this close to the middle of the atrium the path needs no extra turn

local WayPath = {}

-- The way from a place to the atrium. `steps` lie in the wing, and `approach` is where
-- the way meets the walk through the middle of the atrium.
type Way = { area: string, room: string, steps: { Vector3 }, approach: Vector3? }

local function wayOut(from: Vector3): Way
	local width, depth = Layout.room.X, Layout.room.Z
	for name, wing in Layout.wings do
		local place = wing.frame:PointToObjectSpace(from)
		local across = math.abs(place.Z)
		if place.X < 0 or place.X > Layout.wingLength(wing) or across > wing.half + depth then
			continue
		end
		local mouth = wing.frame.Position
		local approach = Vector3.new(mouth.X, 0, 0)
		if across <= wing.half then
			return { area = name, room = "", steps = {}, approach = approach }
		end
		local column = math.min(place.X // width, wing.columns - 1)
		local along, side = (column + 0.5) * width, math.sign(place.Z)
		return {
			area = name,
			room = `{column}:{side}`,
			steps = {
				wing.frame * Vector3.new(along, 0, side * (wing.half + INSIDE)),
				wing.frame * Vector3.new(along, 0, 0),
			},
			approach = approach,
		}
	end
	local door = Layout.emergencyDoor
	local bay = from - Layout.emergency.middle
	if math.abs(bay.X) <= Layout.emergency.half.X and bay.Z > -Layout.emergency.half.Y then
		return {
			area = "Emergency",
			room = "",
			steps = { door + Vector3.new(0, 0, INSIDE) },
			approach = Vector3.new(door.X, 0, 0),
		}
	end
	return {
		area = "Hall",
		room = "",
		steps = {},
		approach = if math.abs(from.Z) > LANE and math.abs(from.X - HALL.middle.X) > LANE
			then Vector3.new(from.X, 0, 0)
			else nil,
	}
end

-- The points on the floor, corners rounded.
function WayPath.find(from: Vector3, to: Vector3): { Vector3 }
	local start, finish = Vector3.new(from.X, 0, from.Z), Vector3.new(to.X, 0, to.Z)
	local out, back = wayOut(start), wayOut(finish)
	local points = { start }
	local function add(point: Vector3?)
		if not point then
			return
		end
		-- A point on the straight line to the next one is no turn.
		local last, before = points[#points], points[#points - 1]
		if (point - last).Magnitude < 0.1 then
			return
		elseif before and (last - before).Unit:Dot((point - last).Unit) > 0.9999 then
			points[#points] = point
			return
		end
		table.insert(points, point)
	end
	if out.area ~= back.area or out.room ~= back.room then
		for _, point in out.steps do
			add(point)
		end
		if out.area ~= back.area then
			add(out.approach)
			add(back.approach)
		end
		for index = #back.steps, 1, -1 do
			add(back.steps[index])
		end
	end
	add(finish)
	if #points == 1 then
		table.insert(points, finish)
	end

	local smooth = { start }
	for index = 2, #points - 1 do
		local corner = points[index]
		for _, other in { points[index - 1], points[index + 1] } do
			local away = other - corner
			local cut = math.min(TURN, away.Magnitude / 2)
			table.insert(smooth, if away.Magnitude < 0.01 then corner else corner + away.Unit * cut)
		end
	end
	table.insert(smooth, finish)
	return smooth
end

function WayPath.length(points: { Vector3 }): number
	local total = 0
	for index = 2, #points do
		total += (points[index] - points[index - 1]).Magnitude
	end
	return total
end

-- The place and direction after `distance` studs along the way.
function WayPath.at(points: { Vector3 }, distance: number): CFrame
	local left = distance
	for index = 2, #points do
		local step = points[index] - points[index - 1]
		if step.Magnitude > 0.01 and (left <= step.Magnitude or index == #points) then
			local place = points[index - 1] + step.Unit * math.min(left, step.Magnitude)
			return CFrame.lookAt(place, place + step)
		end
		left -= step.Magnitude
	end
	return CFrame.new(points[#points])
end

return WayPath
