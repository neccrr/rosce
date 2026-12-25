--!strict
-- What happens in the room when the player does something: findings, readings, the
-- patient's posture, and whether a typed answer is right. Uses no Roblox services,
-- and knows nothing about points.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Maths = require(Shared.Logic.Anthropometry)
local Reference = require(Shared.Content.Reference.Anthropometry)
local Types = require(Shared.Types)

export type Random = (min: number, max: number) -> number
export type Effect = { reading: Types.Reading?, message: Types.Text?, limited: boolean? }

export type State = {
	case: Types.Case,
	checklist: Types.Checklist,
	random: Random,
	posture: string,
	covered: boolean,
	worn: { string },
	glovesOpen: boolean,
	scaleError: { [string]: number },
	readings: { [string]: { number } },
}

type Site = {
	measure: string,
	dataKey: string,
	unit: string,
	variation: string,
	posture: string?, -- the patient must be here
	decimals: number?,
}

-- Equipment and tape positions that give a number.
local SITES: { [string]: Site } = {
	["Hand:ScaleDisplay"] = {
		measure = "weight",
		dataKey = "weightKg",
		unit = "kg",
		variation = "weight",
		posture = "OnScale",
	},
	["Hand:BabyScaleDisplay"] = {
		measure = "weight",
		dataKey = "weightKg",
		unit = "kg",
		variation = "babyWeight",
		posture = "OnBabyScale",
	},
	["Hand:HeadBar"] = {
		measure = "height",
		dataKey = "heightCm",
		unit = "cm",
		variation = "height",
		posture = "OnStadiometer",
	},
	["Hand:FootBoard"] = {
		measure = "height",
		dataKey = "heightCm",
		unit = "cm",
		variation = "height",
		posture = "OnInfantometer",
	},
	["TapeMeasure:WaistMidpoint"] = {
		measure = "waist",
		dataKey = "waistCm",
		unit = "cm",
		variation = "waist",
	},
	["TapeMeasure:HipWidest"] = { measure = "hip", dataKey = "hipCm", unit = "cm", variation = "hip" },
	["TapeMeasure:ArmMidpoint"] = { measure = "arm", dataKey = "armCm", unit = "cm", variation = "arm" },
}

local LABELS: { [string]: Types.Text } = {
	WaistMidpoint = { ID = "Lingkar pinggang", EN = "Waist" },
	HipWidest = { ID = "Lingkar panggul", EN = "Hips" },
	ArmMidpoint = { ID = "Lingkar lengan atas", EN = "Upper arm" },
}
for name, text in Reference.readingLabels :: { [string]: Types.Text } do
	LABELS[name] = text
end

local NOTHING: Types.Text = { ID = "Tidak ada temuan khusus di sini.", EN = "Nothing to note here." }

local Handler = {}

local function startError(random: Random, range: { min: number, max: number }): number
	local size = Maths.round(random(range.min, range.max), 1)
	return if random(0, 1) < 0.5 then -size else size
end

function Handler.newState(checklist: Types.Checklist, case: Types.Case, random: Random): State
	return {
		case = case,
		checklist = checklist,
		random = random,
		posture = if case.patient.kind == "baby" then "OnMother" else checklist.posture,
		covered = true,
		worn = {},
		glovesOpen = false,
		scaleError = {
			ScaleDisplay = startError(random, Config.anthropometry.scaleError),
			BabyScaleDisplay = startError(random, Config.anthropometry.babyScaleError),
		},
		readings = {},
	}
end

-- A reason why the action cannot happen at all, or nil. It then costs nothing.
function Handler.blocked(state: State, action: Types.Action): Types.Text?
	local site = if action.type == "UseTool" then SITES[`{action.tool}:{action.target}`] else nil
	if site and site.posture and state.posture ~= site.posture then
		return {
			ID = "Pasien belum berada di alat ini. Minta pasien pindah lewat Bicara > Posisi.",
			EN = "The patient is not on this yet. Ask them to move with Talk > Position.",
		}
	elseif action.type == "Equip" then
		if table.find(state.worn, action.item) then
			return { ID = "Sudah dipakai.", EN = "You are already wearing it." }
		elseif action.item == "Gloves" and not state.glovesOpen then
			return { ID = "Kemasan handscoon masih tertutup.", EN = "The glove pack is still closed." }
		end
	elseif action.type == "Remove" and not table.find(state.worn, action.item) then
		return { ID = "Tidak sedang dipakai.", EN = "You are not wearing it." }
	end
	return nil
end

local function findingFor(state: State, tool: string, target: string): Types.Text
	local key = `{tool}:{target}`
	local ofCase = state.case.data.findings or {}
	local usual = state.checklist.findings
	return ofCase[key] or usual[key] or usual[tool] or NOTHING
end

local function fill(text: Types.Text, patient: Types.Patient): Types.Text
	local function inLanguage(language: string): string
		local values = {
			name = patient.name,
			age = tostring(patient.age),
			job = (patient.job :: any)[language],
			address = patient.address,
			marital = (patient.marital :: any)[language],
		}
		return (string.gsub((text :: any)[language], "{(%w+)}", values))
	end
	return { ID = inLanguage("ID"), EN = inLanguage("EN") }
end

-- `status` is the scoring result, such as "correct" or "repeat".
function Handler.perform(state: State, action: Types.Action, status: string): Effect
	if action.type == "Say" then
		for _, line in state.checklist.dialogue do
			if line.id == action.choice then
				state.posture = line.posture or state.posture
				if line.clothes then
					state.covered = line.clothes == "on"
				end
				return { message = if line.reply then fill(line.reply, state.case.patient) else nil }
			end
		end
	elseif action.type == "Equip" then
		table.insert(state.worn, action.item)
	elseif action.type == "Remove" then
		local index = table.find(state.worn, action.item)
		if index then
			table.remove(state.worn, index)
		end
	elseif action.type == "MoveJoint" then
		local limited = (state.case.data.moves or {})[`{action.joint}:{action.movement}`]
		if limited then
			return { message = limited, limited = true }
		end
		for _, movement in state.checklist.rom[action.joint] do
			if movement.id == action.movement then
				return { message = movement.result }
			end
		end
	elseif action.type == "UseTool" then
		return Handler.useTool(state, action.tool, action.target, status)
	end
	return {}
end

function Handler.useTool(state: State, tool: string, target: string, status: string): Effect
	if target == "OwnHands" or target == "Warm" or target == "Cloth" then
		return {}
	elseif target == "GlovePack" then
		state.glovesOpen = true
		return {
			message = {
				ID = "Handscoon steril terbuka di area steril.",
				EN = "The sterile gloves lie open on the sterile field.",
			},
		}
	elseif target == "ZeroKnob" or target == "BabyZero" then
		state.scaleError[if target == "ZeroKnob" then "ScaleDisplay" else "BabyScaleDisplay"] = 0
		return { message = { ID = "Timbangan menunjuk 0,0 kg.", EN = "The scale reads 0.0 kg." } }
	end

	local site = SITES[`{tool}:{target}`]
	if not site or not state.case.data[site.dataKey] then
		return { message = findingFor(state, tool, target) }
	end
	-- Three readings are enough: a fourth would change the average being asked for.
	if status == "repeat" then
		return {}
	end
	local variation = (Config.anthropometry.variation :: any)[site.variation]
	local value = state.case.data[site.dataKey] + state.random(-variation, variation)
	value = Maths.round(value + (state.scaleError[target] or 0), 1)
	local list = state.readings[site.measure] or {}
	table.insert(list, value)
	state.readings[site.measure] = list
	return { reading = { label = LABELS[target], value = value, unit = site.unit } }
end

function Handler.judge(
	state: State,
	name: string,
	value: string | number,
	answers: { [string]: string | number }
): Maths.Verdict
	local field = state.checklist.fields[name]
	local expected = (state.case.data.answers or {})[name] or field.default
	if expected == nil then
		-- No fixed answer: it follows from the readings.
		local averages: any = {}
		for measure, list in state.readings do
			averages[measure] = Maths.average(list)
		end
		return Maths.judge(name, value, averages, {
			sex = state.case.patient.sex,
			ageMonths = state.case.data.ageMonths,
			growth = state.case.data.growth,
		}, answers)
	end
	if field.options then
		local given, right
		for _, option in field.options do
			if option.id == value then
				given = option.text
			end
			if option.id == expected then
				right = option.text
			end
		end
		return { correct = value == expected, given = given, expected = right }
	end
	local shown = tostring(expected)
	return {
		correct = type(value) == "number" and math.abs(value - expected) <= (field.tolerance or 0),
		expected = { ID = shown, EN = shown },
	}
end

-- What the scale shows before anyone stands on it.
function Handler.display(state: State): Types.Text?
	local which = if table.find(state.checklist.props, "ScaleDisplay")
		then "ScaleDisplay"
		elseif table.find(state.checklist.props, "BabyScaleDisplay") then "BabyScaleDisplay"
		else nil
	if not which then
		return nil
	end
	local shown = string.format("%.1f kg", state.scaleError[which])
	return {
		ID = `Timbangan kosong menunjuk {(string.gsub(shown, "%.", ","))}`,
		EN = `The empty scale reads {shown}`,
	}
end

return Handler
