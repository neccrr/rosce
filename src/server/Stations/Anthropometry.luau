--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Handler = require(script.Parent.Handler)
local Maths = require(Shared.Logic.Anthropometry)
local Reference = require(Shared.Content.Reference.Anthropometry)
local Types = require(Shared.Types)

type State = {
	case: Types.Case,
	random: Handler.Random,
	scaleError: number,
	readings: { [string]: { number } },
}

type Site = { measure: string, dataKey: string, unit: string, offset: number?, factor: number? }

-- What each target measures. `offset` and `factor` make a wrong site give a
-- believable but wrong value; only sites without them count toward the averages.
local SITES: { [string]: Site } = {
	ScalePlatform = { measure = "weight", dataKey = "weightKg", unit = "kg" },
	HeadBar = { measure = "height", dataKey = "heightCm", unit = "cm" },
	WaistMidpoint = { measure = "waist", dataKey = "waistCm", unit = "cm" },
	LowestRib = { measure = "waist", dataKey = "waistCm", unit = "cm", offset = -3 },
	Navel = { measure = "waist", dataKey = "waistCm", unit = "cm", offset = 2.5 },
	IliacCrest = { measure = "waist", dataKey = "waistCm", unit = "cm", offset = 5 },
	HipWidest = { measure = "hip", dataKey = "hipCm", unit = "cm" },
	UpperThigh = { measure = "hip", dataKey = "hipCm", unit = "cm", factor = 0.58 },
	ArmMidpoint = { measure = "arm", dataKey = "armCm", unit = "cm" },
	ArmNearShoulder = { measure = "arm", dataKey = "armCm", unit = "cm", offset = 2.5 },
	ArmNearElbow = { measure = "arm", dataKey = "armCm", unit = "cm", offset = -2.5 },
}

local handler = {} :: Handler.Handler

function handler.newState(case: Types.Case, random: Handler.Random): State
	local range = Config.anthropometry.scaleError
	local size = Maths.round(random(range.min, range.max), 1)
	return {
		case = case,
		random = random,
		scaleError = if random(0, 1) < 0.5 then -size else size,
		readings = {},
	}
end

function handler.perform(state: State, action: Types.Action, status: string): Handler.Effect
	if action.type == "Examine" then
		return { message = (Reference.palpation :: any)[action.target :: string] }
	end
	if action.type ~= "UseTool" then
		return {}
	end

	if action.target == "ZeroKnob" then
		state.scaleError = 0
		return { message = { ID = "Timbangan menunjuk 0,0 kg.", EN = "The scale reads 0.0 kg." } }
	end

	local site = SITES[action.target :: string]
	-- Three readings are enough: a fourth would change the average being asked for.
	if not site or status == "repeat" then
		return {}
	end

	local variation = (Config.anthropometry.variation :: any)[site.measure]
	local value = state.case.data[site.dataKey] * (site.factor or 1) + (site.offset or 0)
	value += state.random(-variation, variation)
	if site.measure == "weight" then
		value += state.scaleError
	end
	value = Maths.round(value, 1)

	if not site.offset and not site.factor then
		local list = state.readings[site.measure] or {}
		table.insert(list, value)
		state.readings[site.measure] = list
	end
	return {
		reading = {
			label = (Reference.readingLabels :: any)[action.target :: string],
			value = value,
			unit = site.unit,
		},
	}
end

function handler.judge(
	state: State,
	field: string,
	value: string | number,
	answers: { [string]: string | number }
): Handler.Verdict
	local averages: Maths.Averages = {
		weight = Maths.average(state.readings.weight or {}),
		height = Maths.average(state.readings.height or {}),
		waist = Maths.average(state.readings.waist or {}),
		hip = Maths.average(state.readings.hip or {}),
		arm = Maths.average(state.readings.arm or {}),
	}
	return Maths.judge(field, value, averages, state.case.patient.sex, answers)
end

function handler.display(state: State): Types.Text?
	local shown = string.format("%.1f kg", state.scaleError)
	return { ID = `Layar timbangan: {(string.gsub(shown, "%.", ","))}`, EN = `Scale display: {shown}` }
end

return handler
