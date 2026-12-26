--!strict
-- How a patient walks through the hospital. The server plans a route and every client
-- plays the same route on the server's clock, so all players see the patient in the same
-- place, without a position being sent many times a second. Pure functions.

local Shared = script.Parent.Parent
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(script.Parent.ClinicConfig)
local ClinicLayout = require(script.Parent.ClinicLayout)
local Layout = require(Shared.Body.Layout)

-- `place` is a room, "Reception" or "Exit". `spot` is a name in ClinicLayout.spots.
-- `turn` counts those already there: the first one gets the spot itself, or in reception
-- a seat, and the others stand nearby.
export type Goal = { place: string, spot: string, turn: number }

export type Route = {
	points: { Vector3 }, -- on the floor
	startedAt: number,
	from: CFrame?, -- the surface the patient gets up from
	fromShape: string,
	final: CFrame, -- the surface the patient ends on
	shape: string,
	lengths: { number }, -- of each part of the way
	total: number,
}

-- A way in from the middle of the atrium: the corridor first, then the door, and so on to the spot.
-- From an open step, everything after it can be reached directly from anywhere after it.
type Step = { key: string, point: Vector3, open: boolean? }
export type Chain = { Step }

-- `chains[i]` is the way back to the corridor during the part from point i to i + 1.
export type Plan = { route: Route, chains: { Chain } }

export type Moment = {
	surface: CFrame,
	from: string, -- posture
	to: string,
	share: number, -- how far from one to the other, 0 to 1
	distance: number?, -- walked so far, while walking
	arrived: boolean,
}

local LANE = 1.6 -- patients keep to one side of the corridor
local CHANGE_SECONDS = 0.45 -- for sitting down, lying down and getting up
local HUB = Vector3.new(0, 0, -6) -- just inside a room, clear of furniture
local SIDE = 2.1 -- between patients who wait beside each other

local PatientRoutes = {}

local function roomIndex(id: string): number
	for index, room in Choices.rooms do
		if room.id == id then
			return index
		end
	end
	error(`There is no room "{id}"`)
end

local function look(from: Vector3, to: Vector3): CFrame
	local flat = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	return if flat.Magnitude < 0.01 then CFrame.new(from) else CFrame.lookAt(from, from + flat)
end

-- The way to a goal, and what the patient does there.
local function wayTo(goal: Goal): (Chain, CFrame, string)
	local chain: Chain = {}
	local function add(key: string, point: Vector3, open: boolean?)
		table.insert(chain, { key = key, point = point, open = open })
	end
	add("hall", Layout.hall.middle)
	if goal.place == "Reception" or goal.place == "Exit" then
		if goal.place == "Exit" then
			add("foyer", ClinicLayout.foyer)
			add("exit", ClinicLayout.entrance)
			return chain, look(ClinicLayout.entrance, ClinicLayout.entrance + Vector3.zAxis), "Stand"
		end
		local seats = ClinicLayout.seats
		local seat = seats[goal.turn]
		if seat then
			add(`seat{goal.turn}`, Vector3.new(seat.X, 0, seat.Z - 2.2))
			return chain, seat, "Sit"
		end
		-- All seats taken: stand in a row in front of them.
		local place = ClinicLayout.queue * Vector3.new(((goal.turn - #seats - 1) % 10) * SIDE, 0, 0)
		add(`stand{goal.turn}`, place)
		return chain, look(place, place - Vector3.zAxis), "Stand"
	end

	local index = roomIndex(goal.place)
	local frame = ClinicLayout.room(index)
	local spot = ClinicLayout.spots[goal.spot]
	local half = Layout.room.Z / 2
	local place = ClinicLayout.place(index)
	local wing = Layout.wings[place.wing]
	local along = (place.column - 0.5) * Layout.room.X
	add(`wing{place.wing}`, wing.frame.Position, true)
	add(`lane{index}`, wing.frame * Vector3.new(along, 0, place.side * LANE))
	add(`door{index}`, frame * Vector3.new(0, 0, -half - 0.6))
	add(`hub{index}`, frame * HUB)
	for step, point in spot.way do
		add(`{goal.place}:{goal.spot}:{step}`, frame * point)
	end
	if goal.turn == 1 then
		return chain, frame * spot.frame, spot.shape
	end
	-- Someone else is there: wait along the wall beside the door.
	while chain[#chain].key ~= `hub{index}` do
		table.remove(chain)
	end
	local side = if goal.turn % 2 == 0 then 1 else -1
	local wait = frame * Vector3.new(side * (4 + (goal.turn // 2) * SIDE), 0, -9.4)
	add(`wait{index}:{goal.turn}`, wait)
	return chain, look(wait, frame.Position), "Stand"
end

local function slice(chain: Chain, last: number): Chain
	return table.move(chain, 1, last, 1, {})
end

-- The length of the way is worked out once, because `at` is asked for every frame.
function PatientRoutes.route(
	points: { Vector3 },
	startedAt: number,
	from: CFrame?,
	fromShape: string,
	final: CFrame,
	shape: string
): Route
	local lengths, total = {}, 0
	for index = 1, #points - 1 do
		lengths[index] = (points[index + 1] - points[index]).Magnitude
		total += lengths[index]
	end
	return {
		points = points,
		startedAt = startedAt,
		from = from,
		fromShape = fromShape,
		final = final,
		shape = shape,
		lengths = lengths,
		total = total,
	}
end

-- Plans the way from `here`, which hangs on the end of `back`, to a goal.
local function plan(here: Vector3, back: Chain, goal: Goal, from: CFrame?, shape: string, now: number): Plan
	local target, final, finalShape = wayTo(goal)
	local shared = 0
	while back[shared + 1] and target[shared + 1] and back[shared + 1].key == target[shared + 1].key do
		shared += 1
	end
	local points: { Vector3 } = { here }
	local chains: { Chain } = {}
	local function go(point: Vector3, chain: Chain)
		table.insert(points, point)
		table.insert(chains, chain)
	end
	local top = math.max(1, shared)
	if shared > 0 and target[shared].open then
		top = shared + 1
	end
	for index = #back, top, -1 do
		go(back[index].point, slice(back, index))
	end
	for index = shared + 1, #target do
		go(target[index].point, slice(target, index - 1))
	end
	-- Once there, the way back starts at the step before the last one.
	table.insert(chains, slice(target, #target - 1))
	return {
		route = PatientRoutes.route(points, now, from, shape, final, finalShape),
		chains = chains,
	}
end

-- A new patient comes in from outside.
function PatientRoutes.enter(goal: Goal, now: number): Plan
	local way = wayTo({ place = "Exit", spot = "", turn = 1 })
	return plan(ClinicLayout.entrance, slice(way, #way - 1), goal, nil, "Stand", now)
end

-- Seconds until the patient has arrived and settled.
function PatientRoutes.duration(route: Route): number
	local walk = route.total / ClinicConfig.patientSpeed
	return (if route.from then CHANGE_SECONDS else 0) + walk + CHANGE_SECONDS
end

local function fill(
	moment: Moment,
	surface: CFrame,
	from: string,
	to: string,
	share: number,
	distance: number?,
	arrived: boolean
): Moment
	moment.surface = surface
	moment.from, moment.to = from, to
	moment.share = share
	moment.distance = distance
	moment.arrived = arrived
	return moment
end

-- Where the patient is at a moment, and the part of the route it is on. Whoever asks
-- every frame passes the same `into` again, so that no new table is made.
function PatientRoutes.at(route: Route, now: number, into: Moment?): (Moment, number)
	local moment: Moment = into or ({} :: any)
	local points = route.points
	local total = route.total
	local time = math.max(0, now - route.startedAt)
	local from = route.from
	if from then
		if time < CHANGE_SECONDS then
			local share = time / CHANGE_SECONDS
			local up = look(points[1], points[2] or points[1])
			return fill(moment, from:Lerp(up, share), route.fromShape, "Stand", share, nil, false), 1
		end
		time -= CHANGE_SECONDS
	end
	local distance = time * ClinicConfig.patientSpeed
	if distance < total then
		local left = distance
		for index, length in route.lengths do
			if left < length then
				local a, b = points[index], points[index + 1]
				local place = a:Lerp(b, left / length)
				local surface = CFrame.lookAt(place, place + (b - a))
				return fill(moment, surface, "Stand", "Stand", 1, distance, false), index
			end
			left -= length
		end
	end
	local settling = time - total / ClinicConfig.patientSpeed
	local share = math.clamp(settling / CHANGE_SECONDS, 0, 1)
	local last = points[#points]
	local standing = look(points[#points - 1] or last, last)
	local surface = (standing.Rotation + last):Lerp(route.final, share)
	return fill(moment, surface, "Stand", route.shape, share, nil, share >= 1), #points
end

-- Changes the goal, also halfway: the patient turns around and never walks through a wall.
function PatientRoutes.turn(current: Plan, goal: Goal, now: number): Plan
	local moment, index = PatientRoutes.at(current.route, now)
	local route = current.route
	if index == #route.points then
		local shape = if moment.arrived then route.shape else "Stand"
		return plan(route.points[index], current.chains[index], goal, moment.surface, shape, now)
	end
	if route.from and not moment.distance then
		-- Still getting up.
		return plan(route.points[1], current.chains[1], goal, moment.surface, route.fromShape, now)
	end
	local place = moment.surface.Position
	return plan(Vector3.new(place.X, 0, place.Z), current.chains[index], goal, nil, "Stand", now)
end

-- For the model's attributes, which cannot hold a list.
function PatientRoutes.encode(points: { Vector3 }): string
	local parts = {}
	for _, point in points do
		table.insert(parts, string.format("%.2f,%.2f", point.X, point.Z))
	end
	return table.concat(parts, ";")
end

function PatientRoutes.decode(text: string): { Vector3 }
	local points = {}
	for _, pair in string.split(text, ";") do
		local numbers = string.split(pair, ",")
		table.insert(points, Vector3.new(tonumber(numbers[1]) or 0, 0, tonumber(numbers[2]) or 0))
	end
	return points
end

return PatientRoutes
