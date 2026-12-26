--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Server = script.Parent

local Config = require(Shared.Config)
local ContentIndex = require(Shared.Logic.ContentIndex)
local ContentValidator = require(Shared.Logic.ContentValidator)
local DataService = require(Server.Services.DataService)
local ProfileService = require(Server.Services.ProfileService)
local Remotes = require(Shared.Remotes)
local SessionService = require(Server.Services.SessionService)
local ShiftService = require(Server.Services.ShiftService)
local Store = require(Server.Services.Store)
local Types = require(Shared.Types)
local WorldService = require(Server.Services.WorldService)

-- A station with mistakes in its content is left out, and the Output window says why.
local available: { [string]: boolean } = {}
local resolved: { [string]: Types.Checklist } = {}
for _, station in Config.stationOrder do
	local problems = ContentValidator.station(station)
	for _, problem in problems do
		warn(`[Content] {problem}`)
	end
	if #problems == 0 then
		available[station] = true
		resolved[station] = ContentIndex.resolve(station, nil)
	end
end

Remotes.create()
WorldService.build(Config.stationOrder, resolved)
DataService.start()
Store.waitAtShutdown(ProfileService.flushAll)
SessionService.start(available, ShiftService.isActive)
ShiftService.start(SessionService.isActive)
