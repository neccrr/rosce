--!strict

local Types = require(script.Parent.Parent.Types)

local BestScore = {}

-- A higher percentage wins; on a tie, less time wins.
function BestScore.isBetter(new: Types.BestScore, old: Types.BestScore?): boolean
	if not old then
		return true
	end
	return new.percent > old.percent or (new.percent == old.percent and new.timeUsed < old.timeUsed)
end

return BestScore
