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

-- The parts of a case that decide a class.
export type Subject = { sex: string, ageMonths: number?, growth: any }

local Anthropometry = {}

Anthropometry.fields = {
	avgWeight = { kind = "number", unit = "kg" },
	avgHeight = { kind = "number", unit = "cm" },
	avgWaist = { kind = "number", unit = "cm" },
	avgHip = { kind = "number", unit = "cm" },
	avgArm = { kind = "number", unit = "cm" },
	bmi = { kind = "number", unit = "kg/m²" },
	bmiClass = { options = Reference.bmiClasses },
	whr = { kind = "number" },
	whrRisk = { options = Reference.whrRisks },
	armRisk = { options = Reference.armRisks },
	ageMonths = { kind = "number" },
	heightForAge = { options = Reference.heightForAge },
	bmiForAge = { options = Reference.bmiForAge },
} :: { [string]: Types.Field }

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

-- WHO LMS method: how many standard deviations `value` is from the median.
function Anthropometry.zScore(value: number, lms: { l: number, m: number, s: number }): number
	if lms.l == 0 then
		return math.log(value / lms.m) / lms.s
	end
	return ((value / lms.m) ^ lms.l - 1) / (lms.l * lms.s)
end

-- Classes list `below` (value not included) or `upTo` (value included).
function Anthropometry.zClass(z: number, classes: { any }): string
	for _, class in classes do
		if class.below then
			if z < class.below then
				return class.id
			end
		elseif class.upTo == nil or z <= class.upTo then
			return class.id
		end
	end
	error("The last class must have no limit")
end

local function near(value: any, target: number, tolerance: number): boolean
	return type(value) == "number" and math.abs(value - target) <= tolerance + EPSILON
end

local function shown(value: number, decimals: number): Types.Text
	local text = string.format(`%.{decimals}f`, Anthropometry.round(value, decimals))
	return { ID = (string.gsub(text, "%.", ",")), EN = text }
end

local function optionText(options: { any }, id: any): Types.Text?
	for _, option in options do
		if option.id == id then
			return option.text
		end
	end
	return nil
end

export type Verdict = { correct: boolean, expected: Types.Text?, given: Types.Text? }

-- `answers` holds the player's other answers by field. A class is also right if it
-- fits the player's own ratio, when that was within tolerance: rounding near a
-- boundary should not cost points.
function Anthropometry.judge(
	field: string,
	value: string | number,
	averages: Averages,
	subject: Subject,
	answers: { [string]: string | number }
): Verdict
	local tolerance = Config.anthropometry.tolerance

	local function judgeClass(options: { any }, class: string, own: string?): Verdict
		return {
			correct = value == class or (own ~= nil and value == own),
			expected = optionText(options, class),
			given = optionText(options, value),
		}
	end

	local averageKey = AVERAGE_FIELDS[field]
	if averageKey then
		local target = (averages :: any)[averageKey] :: number?
		if not target then
			return { correct = false }
		end
		return { correct = near(value, target, tolerance.average), expected = shown(target, 1) }
	elseif field == "ageMonths" then
		local months = subject.ageMonths :: number
		return { correct = value == months, expected = shown(months, 0) }
	elseif field == "armRisk" then
		if not averages.arm then
			return { correct = false }
		end
		local class = if Anthropometry.round(averages.arm, 1) < Reference.armCutoff
			then "raised"
			else "normal"
		return judgeClass(Reference.armRisks, class)
	elseif field == "heightForAge" then
		if not averages.height then
			return { correct = false }
		end
		local z = Anthropometry.zScore(averages.height, subject.growth.height)
		return judgeClass(Reference.heightForAge, Anthropometry.zClass(z, Reference.heightForAge :: any))
	elseif field == "whr" or field == "whrRisk" then
		if not averages.waist or not averages.hip then
			return { correct = false }
		end
		local target = averages.waist / averages.hip
		if field == "whr" then
			return { correct = near(value, target, tolerance.whr), expected = shown(target, 2) }
		end
		local own = answers.whr
		return judgeClass(
			Reference.whrRisks,
			Anthropometry.whrRisk(target, subject.sex),
			if near(own, target, tolerance.whr)
				then Anthropometry.whrRisk(own :: number, subject.sex)
				else nil
		)
	end

	-- What is left needs the BMI.
	if not averages.weight or not averages.height then
		return { correct = false }
	end
	local target = Anthropometry.bmi(averages.weight, averages.height)
	if field == "bmi" then
		return { correct = near(value, target, tolerance.bmi), expected = shown(target, 1) }
	elseif field == "bmiClass" then
		local own = answers.bmi
		return judgeClass(
			Reference.bmiClasses,
			Anthropometry.bmiClass(target),
			if near(own, target, tolerance.bmi) then Anthropometry.bmiClass(own :: number) else nil
		)
	elseif field == "bmiForAge" then
		local z = Anthropometry.zScore(target, subject.growth.bmi)
		return judgeClass(Reference.bmiForAge, Anthropometry.zClass(z, Reference.bmiForAge :: any))
	end
	return { correct = false }
end

return Anthropometry
