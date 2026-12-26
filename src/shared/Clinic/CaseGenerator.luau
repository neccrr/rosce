--!strict
-- Makes a random patient: first a condition, then a person who has it.

local ClinicConfig = require(script.Parent.ClinicConfig)
local Choices = require(script.Parent.Parent.Content.Clinic.Choices)
local Conditions = require(script.Parent.Parent.Content.Clinic.Conditions)

type Text = { ID: string, EN: string }

-- The part of Roblox's Random that is used, so tests can pass a fixed one.
export type Generator = {
	NextInteger: (any, number, number) -> number,
	NextNumber: (any, number, number) -> number,
}

export type Case = {
	condition: Conditions.Condition,
	name: string,
	age: number,
	sex: string,
	weight: number,
	complaint: Text,
	answers: { [string]: Text },
	temperature: number,
	breaths: number,
	pulse: number,
	oxygen: number,
	systolic: number,
	diastolic: number,
	glucose: number,
}

local NAMES: { [string]: { string } } = {
	M = {
		"Budi Santoso",
		"Agus Wibowo",
		"Rizky Pratama",
		"Yohanes Tukan",
		"Hendra Lim",
		"Made Suardana",
		"Asep Hidayat",
		"Togar Siregar",
	},
	F = {
		"Siti Aminah",
		"Dewi Lestari",
		"Maria Rumbiak",
		"Ayu Pertiwi",
		"Nur Hasanah",
		"Lina Halim",
		"Ratna Sari",
		"Butet Harahap",
	},
}

local CaseGenerator = {}

local function pick<T>(generator: Generator, list: { T }): T
	return list[generator:NextInteger(1, #list)]
end

local function whole(generator: Generator, range: { number }): number
	return generator:NextInteger(range[1], range[2])
end

-- `recent` holds conditions to avoid, oldest first, so the same one does not come twice in
-- a row. If a small department runs out, older ones are allowed again, and after that the
-- other urgency. The very last condition never repeats.
function CaseGenerator.condition(
	urgent: number,
	departments: { string },
	recent: { string },
	generator: Generator
): Conditions.Condition
	local wantUrgent = generator:NextNumber(0, 1) < urgent
	local function matching(from: number, anyUrgency: boolean): { Conditions.Condition }
		local list = {}
		for _, condition in Conditions do
			local position = table.find(recent, condition.id)
			if
				table.find(departments, condition.department)
				and (anyUrgency or condition.urgent == wantUrgent)
				and not (position and position >= from)
			then
				table.insert(list, condition)
			end
		end
		return list
	end
	local choices: { Conditions.Condition } = {}
	for _, anyUrgency in { false, true } do
		for from = 1, math.max(1, #recent) do
			if #choices == 0 then
				choices = matching(from, anyUrgency)
			end
		end
	end
	assert(#choices > 0, "No condition fits this shift")

	-- Every department comes equally often, whatever its number of conditions.
	local shares: { [string]: number } = {}
	for _, condition in choices do
		shares[condition.department] = (shares[condition.department] or 0) + (condition.share or 1)
	end
	local total = 0
	for _ in shares do
		total += 1
	end
	local roll = generator:NextNumber(0, total)
	for _, condition in choices do
		roll -= (condition.share or 1) / shares[condition.department]
		if roll <= 0 then
			return condition
		end
	end
	return choices[#choices]
end

-- `names` holds the names of recent patients, so two in a row are never called the same.
function CaseGenerator.patient(
	condition: Conditions.Condition,
	generator: Generator,
	names: { string }?
): Case
	local sex = pick(generator, { "M", "F" })
	local free: { string } = {}
	for _, name in NAMES[sex] do
		if not names or not table.find(names, name) then
			table.insert(free, name)
		end
	end
	local age = whole(generator, condition.ages)
	local weight
	if condition.weights then
		weight = whole(generator, condition.weights)
	else
		-- Roughly the usual weight for the age, or a little less.
		weight = math.clamp(age * 2 + 8 - generator:NextInteger(0, 3), 5, 29)
	end
	local answers = {}
	for id, text in Choices.defaultAnswers do
		local own = condition.answers[id]
		answers[id] = if own then pick(generator, own) else text
	end
	local normal = Choices.normal
	local pressure = condition.pressure or if condition.child then normal.childPressure else normal.pressure
	return {
		condition = condition,
		name = pick(generator, free),
		age = age,
		sex = sex,
		weight = weight,
		complaint = pick(generator, condition.complaints),
		answers = answers,
		temperature = math.floor(
			generator:NextNumber(condition.temperature[1], condition.temperature[2]) * 10 + 0.5
		) / 10,
		breaths = whole(generator, condition.breaths),
		pulse = whole(generator, condition.pulse),
		oxygen = whole(generator, condition.oxygen),
		systolic = whole(generator, pressure[1]),
		diastolic = whole(generator, pressure[2]),
		glucose = whole(generator, condition.glucose or normal.glucose),
	}
end

function CaseGenerator.next(
	shift: ClinicConfig.Shift,
	departments: { string },
	recent: { string },
	generator: Generator,
	names: { string }?
): Case
	local condition = CaseGenerator.condition(shift.urgent, departments, recent, generator)
	return CaseGenerator.patient(condition, generator, names)
end

return CaseGenerator
