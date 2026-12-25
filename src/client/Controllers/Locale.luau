--!strict
-- The player's chosen language.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Localization = require(ReplicatedStorage.Shared.Localization)
local Types = require(ReplicatedStorage.Shared.Types)

local Locale = {}

local language: string = Config.defaultLanguage

function Locale.toggle()
	language = if language == "ID" then "EN" else "ID"
end

function Locale.get(key: string, ...: any): string
	return Localization.get(key, language, ...)
end

function Locale.pick(text: Types.Text): string
	return Localization.pick(text, language)
end

-- Indonesian writes decimals with a comma.
function Locale.number(value: number, decimals: number): string
	local text = string.format(`%.{decimals}f`, value)
	return if language == "ID" then (string.gsub(text, "%.", ",")) else text
end

return Locale
