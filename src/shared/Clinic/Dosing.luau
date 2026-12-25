--!strict
-- Daily fixed-dose tablets by body weight, intensive phase.
-- Adult 4FDC (RHZE 150/75/400/275) and child 3FDC (RHZ 75/50/150).
-- Sources: README, "Clinical sources". Weights are whole kilograms.

export type Band = { from: number, to: number, tablets: number }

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

local Dosing = { bands = bands, maxTablets = 5 }

function Dosing.tablets(formula: string, weight: number): number?
	for _, band in bands[formula] or {} do
		if weight >= band.from and weight <= band.to then
			return band.tablets
		end
	end
	return nil
end

return Dosing
