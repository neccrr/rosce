--!strict
-- Finds the content of each station. A station counts as built once it has both a
-- checklist and a case file with its name.

local Shared = script.Parent.Parent
local Anthropometry = require(Shared.Logic.Anthropometry)
local Types = require(Shared.Types)

export type StationContent = { checklist: Types.Checklist, cases: { Types.Case } }

local ContentIndex = {}

-- Worksheet fields each station's checklist may ask for.
ContentIndex.answerFields = {
	Anthropometry = Anthropometry.fields,
} :: { [string]: { [string]: Types.AnswerField } }

-- Numbers each case of a station needs in `data`.
ContentIndex.caseNumbers = {
	Anthropometry = { "weightKg", "heightCm", "waistCm", "hipCm", "armCm" },
} :: { [string]: { string } }

-- Names of stations that have no checklist yet.
ContentIndex.plannedTitles = {
	MedicalInterview = { ID = "Anamnesis", EN = "Medical Interview" },
	PPE = { ID = "Alat Pelindung Diri", EN = "PPE" },
	PhysicalExam = { ID = "Pemeriksaan Fisik", EN = "Physical Exam" },
	LimbExam = { ID = "Pemeriksaan Ekstremitas", EN = "Limb Exam" },
	Integrated = { ID = "Stasiun Terpadu", EN = "Integrated Station" },
} :: { [string]: Types.Text }

function ContentIndex.get(station: string): StationContent?
	local checklist = Shared.Content.Checklists:FindFirstChild(station)
	local cases = Shared.Content.Cases:FindFirstChild(station)
	if not checklist or not cases then
		return nil
	end
	return { checklist = (require :: any)(checklist), cases = (require :: any)(cases) }
end

function ContentIndex.title(station: string): Types.Text
	local content = ContentIndex.get(station)
	return if content
		then content.checklist.title
		else ContentIndex.plannedTitles[station] or { ID = station, EN = station }
end

return ContentIndex
