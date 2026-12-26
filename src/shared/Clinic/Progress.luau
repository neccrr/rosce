--!strict
-- Ranks from experience points, and what they open.

local Choices = require(script.Parent.Parent.Content.Clinic.Choices)
local ClinicConfig = require(script.Parent.ClinicConfig)

local Progress = {}

-- The rank for an amount of XP, and how far it is towards the next one (0 to 1).
function Progress.rank(xp: number): (number, number)
	local ranks = ClinicConfig.ranks
	local index = 1
	for position, rank in ranks do
		if xp >= rank.xp then
			index = position
		end
	end
	local following = ranks[index + 1]
	if not following then
		return index, 1
	end
	local from = ranks[index].xp
	return index, (xp - from) / (following.xp - from)
end

-- The departments open to someone with this much XP, in the order of Choices.
function Progress.departments(xp: number, openAll: boolean): { string }
	local rank = Progress.rank(xp)
	local open = {}
	for _, department in Choices.departments do
		if openAll or rank >= (ClinicConfig.departmentRank :: any)[department.id] then
			table.insert(open, department.id)
		end
	end
	return open
end

return Progress
