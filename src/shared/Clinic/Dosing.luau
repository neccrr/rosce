--!strict
-- Doses by body weight. Sources: README, "Clinical sources".
-- Weights are whole kilograms.

export type Band = { from: number, to: number, tablets: number }

-- `perKg` is the correct range. `choices` are the rates offered to the player, of which
-- exactly one is correct; the player sees them only as amounts for this patient.
export type Plan = {
	perKg: { number },
	choices: { number },
	round: number,
	unit: { ID: string, EN: string },
	guide: { ID: string, EN: string },
}

local plans: { [string]: Plan } = {
	Crystalloid = {
		perKg = { 5, 7 },
		choices = { 2, 6, 12, 20 },
		round = 10,
		unit = { ID = "mL/jam", EN = "mL/hour" },
		guide = {
			ID = "DBD dengan tanda bahaya: 5-7 mL/kg/jam, 1-2 jam pertama",
			EN = "Dengue with warning signs: 5-7 mL/kg/hour, first 1-2 hours",
		},
	},
	Oralit = {
		perKg = { 75, 75 },
		choices = { 20, 40, 75, 150 },
		round = 25,
		unit = { ID = "mL dalam 3-4 jam", EN = "mL over 3-4 hours" },
		guide = {
			ID = "Dehidrasi ringan-sedang: 75 mL/kg dalam 3-4 jam",
			EN = "Some dehydration: 75 mL/kg over 3-4 hours",
		},
	},
	Paracetamol = {
		perKg = { 10, 15 },
		choices = { 5, 12.5, 25, 40 },
		round = 5,
		unit = { ID = "mg per dosis", EN = "mg per dose" },
		guide = { ID = "Parasetamol: 10-15 mg/kg per dosis", EN = "Paracetamol: 10-15 mg/kg per dose" },
	},
}

-- Daily fixed-dose tablets, intensive phase.
-- Adult 4FDC (RHZE 150/75/400/275) and child 3FDC (RHZ 75/50/150).
local bands: { [string]: { Band } } = {
	Adult = {
		{ from = 30, to = 37, tablets = 2 },
		{ from = 38, to = 54, tablets = 3 },
		{ from = 55, to = 70, tablets = 4 },
		{ from = 71, to = 200, tablets = 5 },
	},
	Child = {
		{ from = 5, to = 7, tablets = 1 },
		{ from = 8, to = 11, tablets = 2 },
		{ from = 12, to = 16, tablets = 3 },
		{ from = 17, to = 22, tablets = 4 },
		{ from = 23, to = 30, tablets = 5 },
	},
}

local Dosing = { bands = bands, maxTablets = 5, plans = plans }

function Dosing.tablets(formula: string, weight: number): number?
	for _, band in bands[formula] or {} do
		if weight >= band.from and weight <= band.to then
			return band.tablets
		end
	end
	return nil
end

-- What choice number `choice` of a plan comes to for this weight.
function Dosing.amount(plan: string, choice: number, weight: number): number
	local entry = plans[plan]
	return math.floor(entry.choices[choice] * weight / entry.round + 0.5) * entry.round
end

-- The number of the correct choice.
function Dosing.correct(plan: string): number
	local entry = plans[plan]
	for index, rate in entry.choices do
		if rate >= entry.perKg[1] and rate <= entry.perKg[2] then
			return index
		end
	end
	error(`No correct choice in the dose plan "{plan}"`)
end

return Dosing
