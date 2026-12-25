--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Server = script.Parent

local Config = require(Shared.Config)
local ContentIndex = require(Shared.Logic.ContentIndex)
local ContentValidator = require(Shared.Logic.ContentValidator)
local DataService = require(Server.Services.DataService)
local Remotes = require(Shared.Remotes)
local SessionService = require(Server.Services.SessionService)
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
SessionService.start(available)
