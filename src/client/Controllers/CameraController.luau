--!strict
-- Holds the camera on the patient during a station.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BIND_NAME = "OsceStationCamera"
local FIELD_OF_VIEW = 40
local DEFAULT_FIELD_OF_VIEW = 70
local SMOOTHNESS = 10

local CameraController = {}

local goal: CFrame? = nil

function CameraController.focus(cframe: CFrame)
	local camera = Workspace.CurrentCamera
	if not goal then
		camera.CFrame = cframe
		RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function(delta)
			-- Set every frame: a respawn hands the camera back to the default scripts.
			local current = Workspace.CurrentCamera
			current.CameraType = Enum.CameraType.Scriptable
			current.FieldOfView = FIELD_OF_VIEW
			if goal then
				current.CFrame = current.CFrame:Lerp(goal, 1 - math.exp(-SMOOTHNESS * delta))
			end
		end)
	end
	goal = cframe
end

function CameraController.release()
	if not goal then
		return
	end
	goal = nil
	RunService:UnbindFromRenderStep(BIND_NAME)
	local camera = Workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = DEFAULT_FIELD_OF_VIEW
	local character = Players.LocalPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid then
		camera.CameraSubject = humanoid
	end
end

return CameraController
