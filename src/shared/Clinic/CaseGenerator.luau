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

-- `recent` holds conditions to avoid, so the same one does not come twice in a row.
function CaseGenerator.condition(
	weights: { [string]: number },
	recent: { string },
	generator: Generator
): Conditions.Condition
	local sizes: { [string]: number } = {}
	local choices = {}
	for _, condition in Conditions do
		if (weights[condition.group] or 0) > 0 and not table.find(recent, condition.id) then
			table.insert(choices, condition)
			sizes[condition.group] = (sizes[condition.group] or 0) + 1
		end
	end
	assert(#choices > 0, "No condition fits this shift")
	-- A group's weight is shared by its conditions.
	local total = 0
	for _, condition in choices do
		total += weights[condition.group] / sizes[condition.group]
	end
	local roll = generator:NextNumber(0, total)
	for _, condition in choices do
		roll -= weights[condition.group] / sizes[condition.group]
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
	for id, text in Choices.defaultAnswers :: any do
		local own = condition.answers[id]
		answers[id] = if own then pick(generator, own) else text
	end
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
	}
end

function CaseGenerator.next(
	shift: ClinicConfig.Shift,
	recent: { string },
	generator: Generator,
	names: { string }?
): Case
	local condition = CaseGenerator.condition(shift.weights, recent, generator)
	return CaseGenerator.patient(condition, generator, names)
end

return CaseGenerator
