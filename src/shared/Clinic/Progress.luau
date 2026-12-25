--!strict
-- Ranks from experience points.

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

return Progress
