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
	moment: PatientRoutes.Moment, -- filled again every frame
	still: boolean, -- arrived and drawn
	steps: Sound?,
}

local HEARING = 45 -- studs
local FAR = 90 -- studs from the camera; patients further away move in larger steps
local FAR_SECONDS = 1 / 15
local SCAN_SECONDS = 0.1 -- between looks for patients who came or went

local PatientActors = {}

local actors: { [Model]: Actor } = {}
local folder: Instance
local sinceScan, sinceFar = SCAN_SECONDS, 0

local function readRoute(model: Model): PatientRoutes.Route
	local function read(name: string): any
		return model:GetAttribute(name)
	end
	return PatientRoutes.route(
		PatientRoutes.decode(read("Points")),
		read("StartedAt"),
		read("From"),
		read("FromShape"),
		read("Final"),
		read("Shape")
	)
end

-- Takes in a patient once all its parts have arrived.
local function welcome(model: Model)
	if actors[model] or not model:GetAttribute("StartedAt") then
		return
	end
	local body = RigMotion.body(model)
	if body and RigMotion.count(body) >= (model:GetAttribute("Joints") :: number) then
		actors[model] =
			{ body = body, route = readRoute(model), moment = {} :: any, still = false, steps = nil }
	end
end

local function scan()
	for model in actors do
		if model.Parent == nil then
			actors[model] = nil
		end
	end
	for _, model in folder:GetChildren() do
		welcome(model :: Model)
	end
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

local function play(actor: Actor, now: number)
	local moment = PatientRoutes.at(actor.route, now, actor.moment)
	local body = actor.body
	local after = RigMotion.rootFrame(body, moment.surface, moment.to)
	body.root.CFrame = if moment.from == moment.to
		then after
		else RigMotion.rootFrame(body, moment.surface, moment.from):Lerp(after, moment.share)
	RigMotion.pose(body, moment.from, moment.to, moment.share, moment.distance)
	footsteps(actor, moment.distance ~= nil)
	actor.still = moment.arrived
end

-- Runs every frame, so it makes no tables and skips everyone who sits, lies or waits.
local function update(delta: number)
	debug.profilebegin("PatientActors")
	sinceScan += delta
	if sinceScan >= SCAN_SECONDS then
		sinceScan = 0
		scan()
	end
	sinceFar += delta
	local isFarTurn = sinceFar >= FAR_SECONDS
	if isFarTurn then
		sinceFar = 0
	end
	local now = Workspace:GetServerTimeNow()
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	for model, actor in actors do
		local startedAt = model:GetAttribute("StartedAt")
		if startedAt ~= actor.route.startedAt then
			actor.route = readRoute(model)
			actor.still = false
		end
		if not actor.still and (isFarTurn or (actor.body.root.CFrame.Position - eye).Magnitude < FAR) then
			play(actor, now)
		end
	end
	debug.profileend()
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
