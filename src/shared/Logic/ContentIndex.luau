--!strict
-- Reads the content files and turns a checklist plus a case into the exact steps,
-- tools and lines of one attempt.

local Shared = script.Parent.Parent
local Anthropometry = require(Shared.Logic.Anthropometry)
local Common = require(Shared.Content.Common) :: any
local Describe = require(Shared.Logic.Describe)
local Types = require(Shared.Types)

-- Used through the equipment itself, never chosen as a tool.
local PROP_TOOLS = { Hand = true, Sink = true, HandRub = true }

local ContentIndex = {}

local function load(folder: Instance, station: string): any
	local module = folder:FindFirstChild(station)
	return if module then (require :: any)(module) else nil
end

function ContentIndex.checklist(station: string): any
	return load(Shared.Content.Checklists, station)
end

function ContentIndex.cases(station: string): { Types.Case }
	return load(Shared.Content.Cases, station) or {}
end

function ContentIndex.title(station: string): Types.Text
	local checklist = ContentIndex.checklist(station)
	return if checklist then checklist.title else { ID = station, EN = station }
end

local function merge(base: any, extra: any): any
	local result = table.clone(base)
	for key, value in extra or {} do
		result[key] = value
	end
	return result
end

-- Every section that this case uses, with borrowed ones filled in, plus the
-- checklists they come from.
local function collectSections(raw: any, includes: { [string]: boolean }?): ({ any }, { any })
	local sections, sources = {}, { raw }
	for _, section in raw.sections do
		if includes and section.only and not includes[section.only] then
			continue
		end
		if not section.borrow then
			table.insert(sections, section)
			continue
		end
		local station, id = string.match(section.borrow, "^(%w+)%.([%w_]+)$")
		local source = if station then ContentIndex.checklist(station) else nil
		local found = nil
		for _, candidate in if source then source.sections else {} do
			if candidate.id == id then
				found = candidate
			end
		end
		assert(found, `borrow = "{section.borrow}" does not name a section of another checklist`)
		table.insert(sections, found)
		table.insert(sources, source)
	end
	return sections, sources
end

local function resolveStep(entry: any): any
	if type(entry) == "string" then
		local step = Common.steps[entry]
		assert(step, `"{entry}" is not a step in Common.luau`)
		return merge(step, { id = entry })
	elseif entry.use then
		local step = Common.steps[entry.use]
		assert(step, `use = "{entry.use}" is not a step in Common.luau`)
		return merge(merge(step, { id = entry.use }), entry)
	end
	return entry
end

-- With no case, every optional step is kept: the validator checks them all.
function ContentIndex.resolve(station: string, case: Types.Case?): Types.Checklist
	local raw = ContentIndex.checklist(station)
	local data: { [string]: any } = if case then case.data else {}
	local includes: { [string]: boolean }? = nil
	if case then
		local set: { [string]: boolean } = {}
		for _, name in data.include or {} do
			set[name] = true
		end
		includes = set
	end

	local sections, sources = collectSections(raw, includes)
	local findings, fields, extraDialogue = {}, {}, {}
	if station == "Anthropometry" then
		fields = table.clone(Anthropometry.fields) :: any
	end
	-- The station's own entries come last, so they win over borrowed ones.
	for index = #sources, 1, -1 do
		findings = merge(findings, sources[index].findings)
		fields = merge(fields, sources[index].fields)
	end
	for _, entry in raw.dialogue or {} do
		table.insert(extraDialogue, entry)
	end

	local steps: { Types.Step } = {}
	local present: { [string]: boolean } = {}
	for _, section in sections do
		for _, entry in section.steps do
			local source = resolveStep(entry)
			if includes and source.only and not includes[source.only] then
				continue
			end
			local action = table.clone(source.action)
			if case then
				for key, value in action do
					if type(value) == "string" and string.sub(value, 1, 1) == "$" then
						action[key] = data[string.sub(value, 2)]
					end
				end
			end
			local after = {}
			for _, list in { section.after or {}, source.after or {} } do
				for _, id in list do
					if id ~= source.id and not table.find(after, id) then
						table.insert(after, id)
					end
				end
			end
			present[source.id] = true
			table.insert(steps, {
				id = source.id,
				section = section.id,
				text = source.text,
				action = action,
				points = source.points or 1,
				critical = source.critical == true,
				after = after,
				times = source.times,
				inOrder = source.inOrder,
				hint = source.hint,
				feedback = source.feedback,
			})
		end
	end
	-- Steps without their own hint or feedback say what to do.
	local lines: { [string]: any } = table.clone(Common.dialogue)
	for _, entry in extraDialogue do
		if type(entry) == "table" then
			lines[entry.id] = entry
		end
	end
	for _, step in steps do
		local description = Describe.action(step.action, lines, raw.items or {}, raw.rom or {})
		step.hint = step.hint or description
		step.feedback = step.feedback or description
	end
	if case then
		-- A step this case leaves out cannot be waited for.
		for _, step in steps do
			for index = #step.after, 1, -1 do
				if not present[step.after[index]] then
					table.remove(step.after, index)
				end
			end
		end
	end

	-- Collect the tools, places, props and lines the steps mention.
	local tools: { Types.Tool }, places: { string }, props: { string } = {}, {}, {}
	local dialogue: { Types.DialogueLine } = {}
	local seen: { [string]: boolean } = {}
	local function once(kind: string, id: string): boolean
		local key = `{kind}:{id}`
		if seen[key] then
			return false
		end
		seen[key] = true
		return true
	end
	local function each(value: any): { any }
		return if type(value) == "table" then value elseif value ~= nil then { value } else {}
	end
	local function addTool(id: string)
		local tool = Common.tools[id]
		if tool and once("tool", id) then
			table.insert(tools, {
				id = id,
				name = tool.name,
				hands = tool.hands == true,
				instant = tool.instant,
				moves = tool.moves == true,
			})
		end
	end
	local function addLine(id: string, line: any)
		if includes and line.only and not includes[line.only] then
			return
		end
		if not once("line", id) then
			return
		end
		table.insert(dialogue, {
			id = id,
			topic = line.topic,
			to = line.to,
			text = line.text,
			reply = (data.replies or {})[id] or line.reply,
			posture = line.posture,
			clothes = line.clothes,
		})
	end

	for _, entry in extraDialogue do
		if type(entry) == "string" then
			assert(Common.dialogue[entry], `dialogue "{entry}" is not in Common.luau`)
			addLine(entry, Common.dialogue[entry])
		else
			addLine(entry.id, entry)
		end
	end
	for _, step in steps do
		local action = step.action
		if action.type == "UseTool" then
			for _, target in each(action.target) do
				if action.tool == "Hand" then
					if once("prop", target) then
						table.insert(props, target)
					end
				elseif action.tool and not PROP_TOOLS[action.tool] and Common.tools[action.tool] then
					addTool(action.tool)
					if not Common.tools[action.tool].instant and once("place", target) then
						table.insert(places, target)
					end
				end
			end
		elseif action.type == "MoveJoint" then
			addTool("Active")
			addTool("Passive")
		elseif action.type == "Say" then
			for _, id in each(action.choice) do
				if Common.dialogue[id] then
					addLine(id, Common.dialogue[id])
				end
			end
		end
	end

	local titles = {}
	for _, section in sections do
		table.insert(titles, { id = section.id, title = section.title })
	end
	return {
		station = station,
		title = raw.title,
		timeLimit = raw.timeLimit,
		posture = raw.posture or "Stand",
		clothing = raw.clothing,
		noPatient = raw.noPatient == true,
		sections = titles,
		steps = steps,
		tools = tools,
		places = places,
		props = props,
		dialogue = dialogue,
		items = raw.items or {},
		rom = raw.rom or {},
		findings = findings,
		fields = fields,
	}
end

return ContentIndex
