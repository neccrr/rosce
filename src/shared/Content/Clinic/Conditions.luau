--!strict
-- Every kind of patient, from all departments. All of them are made up.
-- 28 cases: the ankle injury comes in two versions, a fracture and a sprain.

local CaseTypes = require(script.Parent.CaseTypes)
local Cases = script.Parent.Cases

export type Condition = CaseTypes.Condition

local conditions: { Condition } = {}
local departments: { { Condition } } = {
	require(Cases.Lung),
	require(Cases.Tropical),
	require(Cases.Internal),
	require(Cases.OrthoChild),
	require(Cases.Neuro),
}
for _, list in departments do
	for _, condition in list do
		table.insert(conditions, condition)
	end
end

return conditions
