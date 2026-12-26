--!strict
-- The patients that walk through the hospital. The server owns them: it decides where each
-- one goes and when, and every player sees the same patient in the same place. The
-- clients only play the route, see PatientRoutes and PatientActors.
--
-- To use your own characters, put R15 models named "Man", "Woman" or "Child" in
-- ReplicatedStorage/Assets/Patients.

local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Looks = require(Shared.Body.Looks)
local PatientRoutes = require(Shared.Clinic.PatientRoutes)
local Rig = require(Shared.Body.Rig)
local RigMotion = require(Shared.Body.RigMotion)

-- Who the patient is and where the shift wants them, from ShiftMachine.
export type Wish = {
	id: string,
	name: string,
	age: number,
	sex: string,
	child: boolean,
	at: string,
	spot: string,
}

type Walker = {
	id: string,
	model: Model,
	body: RigMotion.Body,
	goal: PatientRoutes.Goal,
	plan: PatientRoutes.Plan,
	leaving: boolean,
	arrivesAt: number,
	placed: boolean, -- the server has put the model at the end of its route
}

local FOLDER = "ClinicPatients"
local GROUP = "Patients"

local PatientService = {}

local folder: Folder
local walkers: { [string]: Walker } = {}

function PatientService.start()
	local made = Instance.new("Folder")
	made.Name = FOLDER
	made.Parent = Workspace
	folder = made
	PhysicsService:RegisterCollisionGroup(GROUP)
	for _, other in { "Default", "Characters", GROUP } do
		PhysicsService:CollisionGroupSetCollidable(GROUP, other, false)
	end
end

local function template(wish: Wish): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local patients = if assets then assets:FindFirstChild("Patients") else nil
	local name = if wish.child then "Child" elseif wish.sex == "F" then "Woman" else "Man"
	local found = if patients then patients:FindFirstChild(name) else nil
	if found and found:IsA("Model") and RigMotion.body(found) then
		return found:Clone()
	end
	return nil
end

local function makeModel(wish: Wish): (Model, RigMotion.Body)
	local model = template(wish) or Rig.build("Patient", Looks.of(wish))
	model.Name = "Patient"
	model:SetAttribute("PatientId", wish.id)
	for _, item in model:GetDescendants() do
		if item:IsA("BasePart") then
			item.CollisionGroup = GROUP
			item.CanTouch = false
			item.CanQuery = false
		end
	end
	local body = RigMotion.body(model) :: RigMotion.Body
	body.root.Anchored = true
	-- Clients wait until all joints have arrived.
	model:SetAttribute("Joints", RigMotion.count(body))
	return model, body
end

-- The first free turn at a spot, so that two patients never share a chair.
local function freeTurn(place: string, spot: string, id: string): number
	local taken = {}
	for _, walker in walkers do
		if walker.id ~= id and walker.goal.place == place and walker.goal.spot == spot then
			taken[walker.goal.turn] = true
		end
	end
	local turn = 1
	while taken[turn] do
		turn += 1
	end
	return turn
end

local function publish(walker: Walker)
	local route = walker.plan.route
	local model = walker.model
	model:SetAttribute("Points", PatientRoutes.encode(route.points))
	model:SetAttribute("From", route.from)
	model:SetAttribute("FromShape", route.fromShape)
	model:SetAttribute("Final", route.final)
	model:SetAttribute("Shape", route.shape)
	-- Last, because the clients wait for this one.
	model:SetAttribute("StartedAt", route.startedAt)
	walker.arrivesAt = route.startedAt + PatientRoutes.duration(route)
	walker.placed = false
end

local function send(walker: Walker, place: string, spot: string, now: number)
	walker.goal = { place = place, spot = spot, turn = freeTurn(place, spot, walker.id) }
	walker.plan = PatientRoutes.turn(walker.plan, walker.goal, now)
	publish(walker)
end

-- Makes the patient go where the shift says. New patients come in through the entrance.
function PatientService.sync(wish: Wish, now: number)
	local walker = walkers[wish.id]
	-- ShiftMachine names the room itself when the patient just sits at the desk.
	local spot = if wish.at == "Reception" then "" elseif wish.spot == wish.at then "Consult" else wish.spot
	if not walker then
		local model, body = makeModel(wish)
		local goal = { place = wish.at, spot = spot, turn = freeTurn(wish.at, spot, wish.id) }
		local created: Walker = {
			id = wish.id,
			model = model,
			body = body,
			goal = goal,
			plan = PatientRoutes.enter(goal, now),
			leaving = false,
			arrivesAt = 0, -- set by `publish`
			placed = false,
		}
		walkers[wish.id] = created
		local start = PatientRoutes.at(created.plan.route, now)
		body.root.CFrame = RigMotion.rootFrame(body, start.surface, "Stand")
		publish(created)
		model.Parent = folder
	elseif not walker.leaving and (walker.goal.place ~= wish.at or walker.goal.spot ~= spot) then
		send(walker, wish.at, spot, now)
	end
end

-- The patient walks out and disappears at the entrance.
function PatientService.discharge(id: string, now: number)
	local walker = walkers[id]
	if walker and not walker.leaving then
		walker.leaving = true
		send(walker, "Exit", "", now)
	end
end

function PatientService.hasArrived(id: string, now: number): boolean
	local walker = walkers[id]
	return walker == nil or now >= walker.arrivesAt
end

-- Call this a few times a second.
function PatientService.tick(now: number)
	for id, walker in walkers do
		if now < walker.arrivesAt then
			continue
		elseif walker.leaving then
			walker.model:Destroy()
			walkers[id] = nil
		elseif not walker.placed then
			-- For players who join later, and for anything on the server that looks.
			local route = walker.plan.route
			walker.placed = true
			walker.body.root.CFrame = RigMotion.rootFrame(walker.body, route.final, route.shape)
		end
	end
	-- Someone who waited gets the spot when it becomes free.
	for _, walker in walkers do
		local goal = walker.goal
		if
			goal.turn > 1
			and goal.place ~= "Reception"
			and not walker.leaving
			and now >= walker.arrivesAt
			and freeTurn(goal.place, goal.spot, walker.id) < goal.turn
		then
			send(walker, goal.place, goal.spot, now)
		end
	end
end

return PatientService
