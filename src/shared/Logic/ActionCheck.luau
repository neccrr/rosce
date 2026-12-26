--!strict
-- Turns whatever a client sent into a well-formed action, or nil.

local Types = require(script.Parent.Parent.Types)

local MAX_LENGTH = 40

local FIELDS: { [string]: { string } } = {
	UseTool = { "tool", "target" },
	Say = { "choice" },
	Equip = { "item" },
	Remove = { "item" },
	MoveJoint = { "joint", "movement", "style" },
	Answer = { "field" },
}

local ActionCheck = {}

ActionCheck.types = FIELDS

local function isShortString(value: any): boolean
	return type(value) == "string" and #value > 0 and #value <= MAX_LENGTH
end

function ActionCheck.clean(raw: any): Types.Action?
	if type(raw) ~= "table" or type(raw.type) ~= "string" then
		return nil
	end
	local fields = FIELDS[raw.type]
	if not fields then
		return nil
	end
	local action: any = { type = raw.type }
	for _, field in fields do
		if not isShortString(raw[field]) then
			return nil
		end
		action[field] = raw[field]
	end
	if raw.type == "Answer" then
		local value = raw.value
		local isRealNumber = type(value) == "number" and value == value and math.abs(value) < 1e6
		if not isRealNumber and not isShortString(value) then
			return nil
		end
		action.value = value
	end
	return action
end

-- True if the station offers this action at all: the tool, place or line exists.
function ActionCheck.isOffered(checklist: Types.Checklist, action: Types.Action): boolean
	if action.type == "UseTool" then
		if action.target == "OwnHands" then
			return action.tool == "Sink" or action.tool == "HandRub"
		elseif action.tool == "Hand" then
			return table.find(checklist.props, action.target) ~= nil
		end
		for _, tool in checklist.tools do
			if tool.id == action.tool and not tool.moves then
				return if tool.instant
					then tool.instant == action.target
					else table.find(checklist.places, action.target) ~= nil
			end
		end
		return false
	elseif action.type == "Say" then
		for _, line in checklist.dialogue do
			if line.id == action.choice then
				return true
			end
		end
		return false
	elseif action.type == "Equip" or action.type == "Remove" then
		return checklist.items[action.item] ~= nil
	elseif action.type == "MoveJoint" then
		if action.style ~= "Active" and action.style ~= "Passive" then
			return false
		end
		for _, movement in checklist.rom[action.joint] or {} do
			if movement.id == action.movement then
				return true
			end
		end
		return false
	elseif action.type == "Answer" then
		return checklist.fields[action.field] ~= nil
	end
	return false
end

return ActionCheck
