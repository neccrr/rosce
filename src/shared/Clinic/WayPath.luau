--!strict
-- The way for the glowing path on the floor: from one place in the hospital to another,
-- through the doors and along the corridor. Pure functions.

local Layout = require(script.Parent.Parent.Body.Layout)

local CORRIDOR = Layout.corridor
local HALL = Layout.reception.X -- reception lies between x = -HALL and x = 0
local IN, OUT = 2.6, 2.6 -- how far inside and outside a door the path turns
local TURN = 3 -- studs cut from each corner to round it
local LANE = 4.4 -- the path stays this close to the middle of the corridor

local WayPath = {}

local function inHall(point: Vector3): boolean
	return point.X > -HALL and point.X < 0
end

-- The middle of the room that a point is in, or nil outside the rooms.
local function roomX(point: Vector3): number?
	if inHall(point) or math.abs(point.Z) <= CORRIDOR then
		return nil
	end
	local width = Layout.room.X
	if point.X >= 0 then
		return (point.X // width) * width + width / 2
	end
	return -HALL - (((-HALL - point.X) // width) * width + width / 2)
end

-- The turns on the way from a place out into the corridor.
local function wayOut(from: Vector3, to: Vector3): { Vector3 }
	local x = roomX(from)
	if x then
		local side = math.sign(from.Z)
		return {
			Vector3.new(x, 0, side * (CORRIDOR + IN)),
			Vector3.new(x, 0, side * (CORRIDOR - OUT)),
		}
	elseif inHall(from) and not inHall(to) then
		local mouth = if to.X >= 0 then 0 else -HALL
		return { Vector3.new(mouth, 0, math.clamp(from.Z, -LANE, LANE)) }
	end
	return {}
end

-- The points on the floor, corners rounded.
function WayPath.find(from: Vector3, to: Vector3): { Vector3 }
	local start, finish = Vector3.new(from.X, 0, from.Z), Vector3.new(to.X, 0, to.Z)
	local points = { start }
	local room = roomX(start)
	local isSameRoom = room ~= nil and room == roomX(finish) and start.Z * finish.Z > 0
	if not isSameRoom then
		for _, point in wayOut(start, finish) do
			table.insert(points, point)
		end
		local last = wayOut(finish, start)
		for index = #last, 1, -1 do
			table.insert(points, last[index])
		end
	end
	table.insert(points, finish)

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
