--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Server = script.Parent

local Config = require(Shared.Config)
local ContentIndex = require(Shared.Logic.ContentIndex)
local ContentValidator = require(Shared.Logic.ContentValidator)
local DataService = require(Server.Services.DataService)
local Handler = require(Server.Stations.Handler)
local Remotes = require(Shared.Remotes)
local SessionService = require(Server.Services.SessionService)
local WorldService = require(Server.Services.WorldService)

local handlers: { [string]: Handler.Handler } = {
	Anthropometry = require(Server.Stations.Anthropometry),
}

-- A station with mistakes in its content is left out, and the Output window says why.
local stations: { [string]: any } = {}
for name, handler in handlers do
	local content = ContentIndex.get(name)
	if not content then
		warn(`[Content] {name} has no checklist or case file`)
		continue
	end
	local problems =
		ContentValidator.checklist(name, content.checklist, ContentIndex.answerFields[name] or {})
	for _, problem in ContentValidator.cases(name, content.cases, ContentIndex.caseNumbers[name] or {}) do
		table.insert(problems, problem)
	end
	for _, problem in problems do
		warn(`[Content] {problem}`)
	end
	if #problems == 0 then
		stations[name] = { content = content, handler = handler }
	end
end

Remotes.create()
WorldService.build(Config.stationOrder)
DataService.start()
SessionService.start(stations)
