--!strict
-- Checks edited content and explains each mistake with the file and step it is in.

local ActionCheck = require(script.Parent.ActionCheck)
local Types = require(script.Parent.Parent.Types)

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

-- `fields` lists the worksheet fields this station supports.
function ContentValidator.checklist(
	station: string,
	checklist: any,
	fields: { [string]: Types.AnswerField }
): { string }
	local problems: { string } = {}
	local file = `Checklists/{station}`
	local function report(where: string, message: string)
		table.insert(problems, `{file}, {where}: {message}`)
	end

	if type(checklist) ~= "table" then
		return { `{file}: the file must return a table` }
	end
	for _, key in { "tools", "dialogue", "steps" } do
		if type(checklist[key]) ~= "table" then
			return { `{file}: "{key}" is missing` }
		end
	end
	if checklist.station ~= station then
		report("top", `station must be "{station}"`)
	end
	if not isText(checklist.title) then
		report("top", "title needs ID and EN text")
	end
	if checklist.timeLimit ~= nil and not isCount(checklist.timeLimit) then
		report("top", "timeLimit must be a whole number of seconds, or nil")
	end

	local function checkIds(kind: string, list: { any })
		local seen: { [string]: boolean } = {}
		for index, entry in list do
			if type(entry) ~= "table" or type(entry.id) ~= "string" then
				report(`{kind} {index}`, "id is missing")
			elseif seen[entry.id] then
				report(`{kind} "{entry.id}"`, "this id is used twice")
			else
				seen[entry.id] = true
			end
		end
	end
	checkIds("tool", checklist.tools)
	checkIds("dialogue line", checklist.dialogue)
	checkIds("step", checklist.steps)
	if #problems > 0 then
		return problems
	end

	for _, tool in checklist.tools do
		local where = `tool "{tool.id}"`
		if not isText(tool.name) then
			report(where, "name needs ID and EN text")
		end
		if tool.action ~= "UseTool" and tool.action ~= "Examine" then
			report(where, 'action must be "UseTool" or "Examine"')
		end
		if type(tool.targets) ~= "table" or #tool.targets == 0 then
			report(where, "targets needs at least one entry")
			return problems
		end
	end
	for _, line in checklist.dialogue do
		if not isText(line.text) then
			report(`dialogue line "{line.id}"`, "text needs ID and EN text")
		end
		if line.reply ~= nil and not isText(line.reply) then
			report(`dialogue line "{line.id}"`, "reply needs ID and EN text")
		end
	end

	local byId: { [string]: any } = {}
	for _, step in checklist.steps do
		byId[step.id] = step
	end

	for _, step in checklist.steps do
		local where = `step "{step.id}"`
		if not isText(step.text) then
			report(where, "text needs ID and EN text")
		end
		for _, key in { "hint", "feedback" } do
			if step[key] ~= nil and not isText(step[key]) then
				report(where, `{key} needs ID and EN text`)
			end
		end
		if type(step.points) ~= "number" or step.points <= 0 then
			report(where, "points must be a number above 0")
		end
		if step.times ~= nil and not isCount(step.times) then
			report(where, "times must be a whole number, 1 or more")
		end
		if step.after ~= nil and type(step.after) ~= "table" then
			report(where, 'after must be a list, such as { "consent" }')
		else
			for _, id in step.after or {} do
				if not byId[id] then
					report(where, `after names "{id}", which is not a step`)
				end
			end
		end

		local action = step.action
		if type(action) ~= "table" or not ActionCheck.types[action.type] then
			report(where, "action needs a valid type")
			continue
		end
		if action.type == "Answer" then
			if not fields[action.field] then
				report(where, `answer field "{action.field}" is not supported by this station`)
			end
			continue
		end
		local complete = true
		for _, field in ActionCheck.types[action.type] do
			if type(action[field]) ~= "string" then
				report(where, `action needs "{field}"`)
				complete = false
			end
		end
		if complete and not ActionCheck.isOffered(checklist, action) then
			report(where, "its action is impossible: check the tool, target or dialogue id")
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
		if type(byId[id].after) == "table" then
			for _, nextId in byId[id].after do
				visit(nextId)
			end
		end
		marks[id] = "done"
	end
	for _, step in checklist.steps do
		visit(step.id)
	end
	return problems
end

-- `dataKeys` lists the numbers every case of this station needs in `data`.
function ContentValidator.cases(station: string, cases: any, dataKeys: { string }): { string }
	local problems: { string } = {}
	local file = `Cases/{station}`
	if type(cases) ~= "table" or #cases == 0 then
		return { `{file}: the file must return a list with at least one case` }
	end
	local seen: { [string]: boolean } = {}
	for index, case in cases do
		local where = `{file}, case {index}`
		if type(case) ~= "table" or type(case.id) ~= "string" then
			table.insert(problems, `{where}: id is missing`)
			continue
		end
		if seen[case.id] then
			table.insert(problems, `{where}: the id "{case.id}" is used twice`)
		end
		seen[case.id] = true
		local patient = case.patient
		if
			type(patient) ~= "table"
			or type(patient.name) ~= "string"
			or type(patient.age) ~= "number"
			or (patient.sex ~= "M" and patient.sex ~= "F")
		then
			table.insert(problems, `{where}: patient needs a name, an age and sex "M" or "F"`)
		end
		if not isText(case.intro) then
			table.insert(problems, `{where}: intro needs ID and EN text`)
		end
		for _, key in dataKeys do
			if type(case.data) ~= "table" or type(case.data[key]) ~= "number" or case.data[key] <= 0 then
				table.insert(problems, `{where}: data.{key} must be a number above 0`)
			end
		end
	end
	return problems
end

return ContentValidator
