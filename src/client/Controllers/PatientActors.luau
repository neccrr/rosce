--!strict
-- Plays the routes of all patients on this player's screen, every frame, on the server's
-- clock.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").Shared
local AudioController = require(script.Parent.AudioController)
local PatientRoutes = require(Shared.Clinic.PatientRoutes)
local RigMotion = require(Shared.Body.RigMotion)

type Actor = {
	body: RigMotion.Body,
	route: PatientRoutes.Route,
	still: boolean, -- arrived and drawn
	steps: Sound?,
}

local HEARING = 45 -- studs

local PatientActors = {}

local actors: { [Model]: Actor } = {}
local folder: Instance

local function readRoute(model: Model): PatientRoutes.Route
	local function read(name: string): any
		return model:GetAttribute(name)
	end
	return {
		points = PatientRoutes.decode(read("Points")),
		startedAt = read("StartedAt"),
		from = read("From"),
		fromShape = read("FromShape"),
		final = read("Final"),
		shape = read("Shape"),
	}
end

-- The actor for a model with its newest route, or nil while the model is still loading.
local function actorOf(model: Model): Actor?
	local startedAt = model:GetAttribute("StartedAt")
	if not startedAt then
		return nil
	end
	local known = actors[model]
	if known then
		if known.route.startedAt ~= startedAt then
			known.route = readRoute(model)
			known.still = false
		end
		return known
	end
	local body = RigMotion.body(model)
	if not body or RigMotion.count(body) < (model:GetAttribute("Joints") :: number) then
		return nil
	end
	local actor: Actor = { body = body, route = readRoute(model), still = false }
	actors[model] = actor
	return actor
end

local function footsteps(actor: Actor, walking: boolean)
	local sound = actor.steps
	if walking and not sound then
		local camera = Workspace.CurrentCamera
		if camera and (camera.CFrame.Position - actor.body.root.CFrame.Position).Magnitude < HEARING then
			actor.steps = AudioController.loop("steps", actor.body.root)
		end
	elseif not walking and sound then
		sound:Destroy()
		actor.steps = nil
	end
end

local function update()
	local now = Workspace:GetServerTimeNow()
	for model in actors do
		if model.Parent == nil then
			actors[model] = nil
		end
	end
	for _, model in folder:GetChildren() do
		local actor = actorOf(model :: Model)
		if not actor or actor.still then
			continue
		end
		local moment = PatientRoutes.at(actor.route, now)
		local body = actor.body
		local before = RigMotion.rootFrame(body, moment.surface, moment.from)
		local after = RigMotion.rootFrame(body, moment.surface, moment.to)
		body.root.CFrame = before:Lerp(after, moment.share)
		RigMotion.pose(body, moment.from, moment.to, moment.share, moment.distance)
		footsteps(actor, moment.distance ~= nil)
		actor.still = moment.arrived
	end
end

-- The model of a patient, once it is here.
function PatientActors.find(id: string): Model?
	for _, model in folder:GetChildren() do
		if model:GetAttribute("PatientId") == id and model:FindFirstChild("Head") then
			return model :: Model
		end
	end
	return nil
end

function PatientActors.start()
	folder = Workspace:WaitForChild("ClinicPatients")
	RunService.RenderStepped:Connect(update)
end

return PatientActors
