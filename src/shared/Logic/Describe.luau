--!strict
-- Says in words what a step's action is, for hints and feedback.

local Shared = script.Parent.Parent
local Common = require(Shared.Content.Common) :: any
local Places = require(Shared.Content.Places) :: any
local Types = require(Shared.Types)

local LANGUAGES = { "ID", "EN" }

local Describe = {}

local function each(value: any): { any }
	return if type(value) == "table" then value else { value }
end

-- Joins texts, each looked up by id, in both languages.
local function join(ids: any, find: (any) -> any, separator: string): { [string]: string }
	local result = {}
	for _, language in LANGUAGES do
		local parts = {}
		for _, id in each(ids) do
			local text = find(id)
			table.insert(parts, if text then text[language] else tostring(id))
		end
		result[language] = table.concat(parts, separator)
	end
	return result
end

function Describe.action(
	action: any,
	lines: { [string]: any },
	items: { [string]: any },
	rom: { [string]: any }
): Types.Text
	if action.type == "Say" then
		local said = join(action.choice, function(id)
			return if lines[id] then lines[id].text else nil
		end, "” · “")
		return { ID = `Bicara: “{said.ID}”`, EN = `Say: “{said.EN}”` }
	elseif action.type == "UseTool" and action.target == "OwnHands" then
		return { ID = "Pergi ke wastafel atau handrub.", EN = "Go to the sink or the hand rub." }
	elseif action.type == "UseTool" then
		local places = join(action.target, function(id)
			return Places[id]
		end, ", ")
		local tool = Common.tools[action.tool]
		if not tool then
			return { ID = `Klik {places.ID}.`, EN = `Click {places.EN}.` }
		elseif tool.instant then
			return { ID = `Pilih {tool.name.ID}.`, EN = `Choose {tool.name.EN}.` }
		end
		return { ID = `{tool.name.ID}: {places.ID}.`, EN = `{tool.name.EN}: {places.EN}.` }
	elseif action.type == "Equip" or action.type == "Remove" then
		local names = join(action.item, function(id)
			return items[id]
		end, ", ")
		if action.type == "Equip" then
			return { ID = `Pasang {names.ID} dari meja.`, EN = `Put on from the table: {names.EN}.` }
		end
		return { ID = `Lepas {names.ID}.`, EN = `Take off: {names.EN}.` }
	elseif action.type == "MoveJoint" then
		local movements = join(action.movement, function(id)
			for _, movement in rom[action.joint] or {} do
				if movement.id == id then
					return movement.name
				end
			end
			return nil
		end, ", ")
		local tool = Common.tools[action.style]
		local name = if tool then tool.name else { ID = "ROM", EN = "ROM" }
		return {
			ID = `{name.ID}: klik sendi, lalu pilih {movements.ID}.`,
			EN = `{name.EN}: click the joint, then choose {movements.EN}.`,
		}
	end
	return { ID = "Isi di lembar jawaban.", EN = "Fill in the answer sheet." }
end

return Describe
