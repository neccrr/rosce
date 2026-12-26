--!strict
-- What one kind of patient is made of. The patients are in Cases, one file for each
-- department. Anything left out uses the normal finding from Choices.
-- Ranges are { lowest, highest }, and `answers` may hold several versions to pick from.

export type Text = { ID: string, EN: string }

export type Condition = {
	id: string,
	department: string,
	urgent: boolean, -- comes to the emergency room
	share: number?, -- how often it comes compared with the others, normally 1
	name: Text,
	child: boolean?,
	airborne: boolean?, -- N95, face shield and gloves are required
	complaints: { Text },
	ages: { number },
	weights: { number }?, -- a child without it gets a usual weight for the age
	temperature: { number },
	breaths: { number },
	pulse: { number },
	oxygen: { number },
	pressure: { { number } }?, -- systolic, diastolic
	lungs: Text?,
	answers: { [string]: { Text } },
	key: { string }, -- the questions that point to the diagnosis
	needs: { string }, -- tests
	useful: { string }, -- fine to order, but not required
	film: string?, -- a drawing in UI/XrayView
	filmText: Text?,
	sputum: Text?,
	blood: Text?,
	glucose: { number }?,
	rhythm: string?, -- a drawing in UI/EkgView
	ecgText: Text?,
	exam: Text?,
	scan: string?, -- the examination is a CT with this drawing in UI/XrayView
	diagnosis: string,
	therapy: string,
	formula: string?,
	steps: { string }?, -- the emergency steps this patient must get
	fine: { string }?, -- emergency steps that are acceptable too
	lesson: Text,
}

return {}
