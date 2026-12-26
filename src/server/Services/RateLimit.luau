--!strict
-- Turns down players who send requests faster than anyone can click.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)

local RateLimit = {}

local budgets: { [number]: { tokens: number, at: number } } = {}

function RateLimit.allow(player: Player): boolean
	local limits = Config.limits
	local time = os.clock()
	local budget = budgets[player.UserId] or { tokens = limits.actionBurst, at = time }
	budget.tokens = math.min(limits.actionBurst, budget.tokens + (time - budget.at) * limits.actionsPerSecond)
	budget.at = time
	budgets[player.UserId] = budget
	if budget.tokens < 1 then
		return false
	end
	budget.tokens -= 1
	return true
end

function RateLimit.forget(player: Player)
	budgets[player.UserId] = nil
end

return RateLimit
