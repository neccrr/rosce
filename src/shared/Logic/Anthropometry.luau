--!strict
-- Anthropometry maths and the list of worksheet fields.

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Reference = require(Shared.Content.Reference.Anthropometry)
local Types = require(Shared.Types)

local EPSILON = 1e-6

export type Averages = {
	weight: number?,
	height: number?,
	waist: number?,
	hip: number?,
	arm: number?,
}

local Anthropometry = {}

Anthropometry.fields = {
	avgWeight = { kind = "number", unit = "kg" },
	avgHeight = { kind = "number", unit = "cm" },
	avgWaist = { kind = "number", unit = "cm" },
	avgHip = { kind = "number", unit = "cm" },
	avgArm = { kind = "number", unit = "cm" },
	bmi = { kind = "number", unit = "kg/m²" },
	bmiClass = { kind = "choice", options = Reference.bmiClasses },
	whr = { kind = "number" },
	whrRisk = { kind = "choice", options = Reference.whrRisks },
} :: { [string]: Types.AnswerField }

local AVERAGE_FIELDS: { [string]: string } = {
	avgWeight = "weight",
	avgHeight = "height",
	avgWaist = "waist",
	avgHip = "hip",
	avgArm = "arm",
}

function Anthropometry.round(value: number, decimals: number): number
	local scale = 10 ^ decimals
	return math.floor(value * scale + 0.5 + EPSILON) / scale
end

function Anthropometry.average(values: { number }): number?
	if #values == 0 then
		return nil
	end
	local sum = 0
	for _, value in values do
		sum += value
	end
	return sum / #values
end

function Anthropometry.bmi(weightKg: number, heightCm: number): number
	local metres = heightCm / 100
	return weightKg / (metres * metres)
end

function Anthropometry.bmiClass(bmi: number): string
	local rounded = Anthropometry.round(bmi, 1)
	for _, class in Reference.bmiClasses :: { any } do
		if class.below == nil or rounded < class.below then
			return class.id
		end
	end
	error("The last BMI class must have no `below`")
end

function Anthropometry.whrRisk(ratio: number, sex: string): string
	local cutoff = if sex == "M" then Reference.whrCutoff.M else Reference.whrCutoff.F
	return if Anthropometry.round(ratio, 2) >= cutoff then "raised" else "normal"
end

local function near(value: any, target: number, tolerance: number): boolean
	return type(value) == "number" and math.abs(value - target) <= tolerance + EPSILON
end

local function optionText(options: { any }, id: string | number): string
	for _, option in options do
		if option.id == id then
			return `{option.text.ID} / {option.text.EN}`
		end
	end
	return tostring(id)
end

-- `answers` holds the player's other answers by field. A class is also right if it
-- fits the player's own ratio, when that was within tolerance: rounding near a
-- boundary should not cost points.
function Anthropometry.judge(
	field: string,
	value: string | number,
	averages: Averages,
	sex: string,
	answers: { [string]: string | number }
): { correct: boolean, expected: string?, given: string? }
	local tolerance = Config.anthropometry.tolerance
	local averageKey = AVERAGE_FIELDS[field]
	if averageKey then
		local target = (averages :: any)[averageKey] :: number?
		if not target then
			return { correct = false }
		end
		return {
			correct = near(value, target, tolerance.average),
			expected = string.format("%.1f", Anthropometry.round(target, 1)),
		}
	end

	if field == "bmi" or field == "bmiClass" then
		if not averages.weight or not averages.height then
			return { correct = false }
		end
		local target = Anthropometry.bmi(averages.weight, averages.height)
		if field == "bmi" then
			return {
				correct = near(value, target, tolerance.bmi),
				expected = string.format("%.1f", Anthropometry.round(target, 1)),
			}
		end
		local class = Anthropometry.bmiClass(target)
		local own = answers.bmi
		local fitsOwn = near(own, target, tolerance.bmi) and Anthropometry.bmiClass(own :: number) == value
		return {
			correct = value == class or fitsOwn,
			expected = optionText(Reference.bmiClasses, class),
			given = optionText(Reference.bmiClasses, value),
		}
	end

	if field == "whr" or field == "whrRisk" then
		if not averages.waist or not averages.hip then
			return { correct = false }
		end
		local target = averages.waist / averages.hip
		if field == "whr" then
			return {
				correct = near(value, target, tolerance.whr),
				expected = string.format("%.2f", Anthropometry.round(target, 2)),
			}
		end
		local risk = Anthropometry.whrRisk(target, sex)
		local own = answers.whr
		local fitsOwn = near(own, target, tolerance.whr)
			and Anthropometry.whrRisk(own :: number, sex) == value
		return {
			correct = value == risk or fitsOwn,
			expected = optionText(Reference.whrRisks, risk),
			given = optionText(Reference.whrRisks, value),
		}
	end

	return { correct = false }
end

return Anthropometry
