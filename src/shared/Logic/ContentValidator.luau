--!strict
-- Checks edited content and explains each mistake with the file and step it is in.

local Shared = script.Parent.Parent
local ActionCheck = require(Shared.Logic.ActionCheck)
local ContentIndex = require(Shared.Logic.ContentIndex)
local Places = require(Shared.Content.Places) :: any
local Points = require(Shared.Body.Points) :: any
local Types = require(Shared.Types)

local ContentValidator = {}

local function isText(value: any): boolean
	return type(value) == "table"
		and type(value.ID) == "string"
		and value.ID ~= ""
		and type(value.EN) == "string"
		and value.EN ~= ""
end

local function isCount(value: any): boolean
	return type(value) == "number" and value >= 1 and value % 1 == 0
end

local function entries(value: any): { any }
	return if type(value) == "table" then value else { value }
end

-- Every concrete action that a step asks for.
function ContentValidator.expand(action: any): { any }
	local actions = { table.clone(action) }
	for key, value in action do
		if type(value) == "table" then
			actions = {}
			for _, entry in value do
				local copy = table.clone(action)
				copy[key] = entry
				table.insert(actions, copy)
			end
		end
	end
	for _, item in actions do
		if item.type == "UseTool" and item.tool == nil then
			item.tool = "HandRub"
		elseif item.type == "Answer" then
			item.value = 0
		end
	end
	return actions
end

local function checkSteps(file: string, checklist: Types.Checklist): { string }
	local problems = {}
	local function report(where: string, message: string)
		table.insert(problems, `{file}, {where}: {message}`)
	end

	local byId: { [string]: any } = {}
	for index, step in checklist.steps do
		if type(step.id) ~= "string" then
			report(`step {index} of "{step.section}"`, "id is missing")
			return problems
		end
		if byId[step.id] then
			report(`step "{step.id}"`, "this id is used twice")
		end
		byId[step.id] = step
	end

	for _, step in checklist.steps do
		local where = `step "{step.id}"`
		if not isText(step.text) then
			report(where, "text needs ID and EN text")
		end
		for _, key in { "hint", "feedback" } do
			local value = (step :: any)[key]
			if value ~= nil and not isText(value) then
				report(where, `{key} needs ID and EN text`)
			end
		end
		if type(step.points) ~= "number" or step.points <= 0 then
			report(where, "points must be a number above 0")
		end
		if step.times ~= nil and not isCount(step.times) then
			report(where, "times must be a whole number, 1 or more")
		end
		for _, id in step.after do
			if not byId[id] then
				report(where, `after names "{id}", which is not a step`)
			end
		end

		if type(step.action) ~= "table" or not ActionCheck.types[step.action.type] then
			report(where, "action needs a valid type")
			continue
		end
		if step.action.type == "UseTool" then
			for _, target in entries(step.action.target) do
				if not Places[target] then
					report(where, `target "{target}" has no name in Places.luau`)
				elseif table.find(checklist.places, target) and not Points.body[target] then
					report(where, `target "{target}" has no position in Body/Points.luau`)
				end
			end
		end
		for _, action in ContentValidator.expand(step.action) do
			local cleaned = ActionCheck.clean(action)
			if not cleaned or not ActionCheck.isOffered(checklist, cleaned) then
				report(where, "its action is impossible: check the tool, target, line or field")
				break
			end
		end
	end

	-- Steps that wait for each other can never be done in order.
	local marks: { [string]: string } = {}
	local function visit(id: string)
		if marks[id] == "done" or not byId[id] then
			return
		end
		if marks[id] == "open" then
			report(`step "{id}"`, "after goes round in a circle")
			return
		end
		marks[id] = "open"
		for _, nextId in byId[id].after do
			visit(nextId)
		end
		marks[id] = "done"
	end
	for _, step in checklist.steps do
		visit(step.id)
	end
	return problems
end

-- All problems of one station: the checklist by itself, then with each case.
function ContentValidator.station(station: string): { string }
	local file = `Checklists/{station}`
	local raw = ContentIndex.checklist(station)
	if type(raw) ~= "table" or type(raw.sections) ~= "table" then
		return { `{file}: "sections" is missing` }
	end
	if raw.station ~= station then
		return { `{file}: station must be "{station}"` }
	end
	if not isText(raw.title) then
		return { `{file}: title needs ID and EN text` }
	end

	local ok, whole = pcall(ContentIndex.resolve, station, nil)
	if not ok then
		return { `{file}: {whole}` }
	end
	local problems = {}
	local known: { [string]: boolean } = {}
	for _, step in whole.steps do
		if type(step.id) == "string" then
			known[step.id] = true
		end
	end
	for _, step in whole.steps do
		for _, id in step.after do
			if not known[id] then
				table.insert(problems, `{file}, step "{step.id}": after names "{id}", which is not a step`)
			end
		end
	end
	for _, line in whole.dialogue do
		if not isText(line.text) then
			table.insert(problems, `{file}, dialogue line "{line.id}": text needs ID and EN text`)
		end
	end
	for name, field in whole.fields do
		for _, option in field.options or {} do
			if type(option.id) ~= "string" or not isText(option.text) then
				table.insert(problems, `{file}, field "{name}": each option needs an id, and ID and EN text`)
			end
		end
	end
	if #problems > 0 then
		return problems
	end

	local caseFile = `Cases/{station}`
	local cases = ContentIndex.cases(station)
	if #cases == 0 then
		return { `{caseFile}: the file must return a list with at least one case` }
	end
	local seenCases: { [string]: boolean } = {}
	for index, case in cases do
		local where = `{caseFile}, case {index}`
		if type(case.id) ~= "string" or seenCases[case.id] then
			table.insert(problems, `{where}: id is missing or used twice`)
			continue
		end
		seenCases[case.id] = true
		where = `{caseFile}, case "{case.id}"`
		local patient = case.patient :: any
		if
			type(patient) ~= "table"
			or type(patient.name) ~= "string"
			or not (patient.sex == "M" or patient.sex == "F")
		then
			table.insert(problems, `{where}: patient needs a name and sex "M" or "F"`)
			continue
		end
		if not isText(case.intro) or type(case.data) ~= "table" then
			table.insert(problems, `{where}: it needs an intro in ID and EN, and data`)
			continue
		end

		local resolved = ContentIndex.resolve(station, case)
		for _, problem in checkSteps(`{file} with case "{case.id}"`, resolved) do
			table.insert(problems, problem)
		end
		local lines: { [string]: boolean } = {}
		for _, line in resolved.dialogue do
			lines[line.id] = true
			if line.topic == "illness" and not isText(line.reply) then
				table.insert(problems, `{where}: replies has no answer for "{line.id}"`)
			end
		end
		for id, reply in case.data.replies or {} do
			if not lines[id] or not isText(reply) then
				table.insert(problems, `{where}: reply "{id}" does not match a line, or lacks ID or EN text`)
			end
		end
		for key, finding in case.data.findings or {} do
			local target = string.match(key, ":(%w+)$")
			if not target or not Places[target] or not isText(finding) then
				table.insert(problems, `{where}: finding "{key}" needs a known place, and ID and EN text`)
			end
		end
		for name, answer in case.data.answers or {} do
			local field = resolved.fields[name]
			local valid = field ~= nil and field.options == nil
			for _, option in if field then field.options or {} else {} do
				valid = valid or option.id == answer
			end
			if not valid then
				table.insert(problems, `{where}: answer "{name}" is not one of the options of that field`)
			end
		end
		for key in case.data.moves or {} do
			local joint, movement = string.match(key, "^(%w+):(%w+)$")
			local found = false
			for _, item in if joint then resolved.rom[joint] or {} else {} do
				found = found or item.id == movement
			end
			if not found then
				table.insert(problems, `{where}: move "{key}" is not a movement of this station`)
			end
		end
	end
	return problems
end

return ContentValidator
