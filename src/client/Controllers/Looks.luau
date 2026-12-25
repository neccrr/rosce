--!strict
-- How a clinic patient looks. The same name always gives the same person.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Figure = require(ReplicatedStorage.Shared.Body.Figure)

local rgb = Color3.fromRGB
local TOPS =
	{ rgb(222, 122, 90), rgb(90, 140, 200), rgb(120, 160, 90), rgb(180, 120, 180), rgb(230, 180, 80) }
local SKINS = { rgb(214, 170, 136), rgb(190, 140, 105), rgb(150, 104, 76), rgb(226, 188, 156) }
local OLD_AGE = 60

local Looks = {}

function Looks.of(patient: { name: string, age: number, sex: string, child: boolean }): Figure.Look
	local sum = 0
	for index = 1, #patient.name do
		sum += string.byte(patient.name, index) * index
	end
	return {
		top = TOPS[sum % #TOPS + 1],
		bottom = rgb(70, 88, 110),
		skin = SKINS[sum % #SKINS + 1],
		hair = if patient.age >= OLD_AGE then rgb(190, 190, 190) else rgb(45, 36, 32),
		female = patient.sex == "F",
		scale = if patient.child then 0.5 + patient.age * 0.03 else 1,
		bigHead = patient.child,
	}
end

return Looks
