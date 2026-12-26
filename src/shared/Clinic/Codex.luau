--!strict
-- The case book: every kind of patient once. A page opens when the player has helped to
-- treat that patient correctly.

local Shared = script.Parent.Parent
local CaseTypes = require(Shared.Content.Clinic.CaseTypes)
local Conditions = require(Shared.Content.Clinic.Conditions)

export type Page = {
	id: string,
	name: CaseTypes.Text,
	department: string,
	conditions: { CaseTypes.Condition }, -- the ankle injury has two versions
}

-- Conditions that share a page.
local TOGETHER: { [string]: { id: string, name: CaseTypes.Text } } = {}
for _, id in { "ankle_fracture", "ankle_sprain" } do
	TOGETHER[id] = {
		id = "ankle",
		name = { ID = "Fraktur atau keseleo pergelangan kaki", EN = "Ankle fracture or sprain" },
	}
end

local Codex = {}

Codex.pages = {} :: { Page }
for _, condition in Conditions do
	local shared = TOGETHER[condition.id]
	local id = if shared then shared.id else condition.id
	local page: Page? = nil
	for _, known in Codex.pages do
		if known.id == id then
			page = known
		end
	end
	if page then
		table.insert(page.conditions, condition)
	else
		table.insert(Codex.pages, {
			id = id,
			name = if shared then shared.name else condition.name,
			department = condition.department,
			conditions = { condition },
		})
	end
end

-- The best result for a page, or nil while it is closed. `solved` is Profile.codex.
function Codex.best(page: Page, solved: { [string]: number }): number?
	local best: number? = nil
	for _, condition in page.conditions do
		local percent = solved[condition.id]
		if percent then
			best = math.max(best or 0, percent)
		end
	end
	return best
end

function Codex.count(solved: { [string]: number }): number
	local count = 0
	for _, page in Codex.pages do
		if Codex.best(page, solved) then
			count += 1
		end
	end
	return count
end

return Codex
