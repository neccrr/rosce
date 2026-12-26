--!strict
-- The settings: a slider for each kind of sound, the graphics, the path on the floor and
-- the language. Every change works at once; only the language draws the window again.

local Client = script.Parent.Parent
local Icons = require(game:GetService("ReplicatedStorage").Shared.UI.Icons)
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Sounds = require(game:GetService("ReplicatedStorage").Shared.UI.Sounds)
local Theme = require(script.Parent.UITheme)

export type Actions = {
	close: () -> (),
	value: (name: string) -> number, -- 0 to 1, see Shared.UI.Settings
	try: (name: string, value: number) -> (), -- while a slider moves
	choose: (name: string, value: number) -> (), -- and save
}

local ICONS: { [string]: string } = { master = "volume", effects = "hospital", ambience = "music" }
local TITLE = 0.42 -- of the width
local PERCENT = 50

local SettingsUI = {}

local function row(list: Instance, name: string, icon: string, order: number): any
	local frame = Make.new("Frame", {
		Name = "Setting_" .. name,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Theme.touch + 8),
		LayoutOrder = order,
		Parent = list,
	})
	Icons.new(icon, 24, Theme.accent, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Parent = frame,
	})
	Make.text(Locale.get("setting_" .. name), {
		Font = Theme.bold,
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Center,
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(TITLE, -44, 1, 0),
		Parent = frame,
	})
	return frame
end

local function volumeRow(list: Instance, group: string, order: number, actions: Actions)
	local frame = row(list, group, ICONS[group], order)
	local volume = actions.value(group)
	local percent = Make.text(`{math.round(volume * 100)}%`, {
		Name = "Percent",
		Font = Theme.bold,
		TextColor3 = Theme.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.None,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, PERCENT, 1, 0),
		Parent = frame,
	})
	Make.slider(volume, function(value)
		percent.Text = `{math.round(value * 100)}%`
		actions.try(group, value)
	end, function(value)
		actions.choose(group, value)
	end, {
		Name = "Slider",
		Position = UDim2.fromScale(TITLE, 0),
		Size = UDim2.new(1 - TITLE, -PERCENT - 6, 1, 0),
		Parent = frame,
	})
end

-- A choice between 0 and 1. `first` is the value of the option on the left.
local function switchRow(
	list: Instance,
	name: string,
	icon: string,
	order: number,
	texts: { string },
	first: number,
	actions: Actions
)
	local frame = row(list, name, icon, order)
	Make.segments(texts, if actions.value(name) == first then 1 else 2, function(index)
		actions.choose(name, if index == 1 then first else 1 - first)
	end, {
		Name = "Options",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(TITLE, 0.5),
		Size = UDim2.new(1 - TITLE, 0, 0, Theme.touch),
		Parent = frame,
	})
end

function SettingsUI.render(parent: Instance, actions: Actions, animate: boolean)
	local top = Theme.touch + 10
	local rows = #Sounds.groups + 3
	local height = 32 + top + rows * (Theme.touch + 8 + Theme.gap) + 4
	local window = Make.window(parent, "Settings", Vector2.new(640, height), animate)
	Make.text(Locale.get("settings"), { Font = Theme.bold, TextSize = 26, Parent = window })
	Make.closeButton(window, actions.close)
	local list = Make.scroll({
		Name = "SettingsList",
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 1, -top),
		Parent = window,
	}, {})
	for index, group in Sounds.groups do
		volumeRow(list, group.id, index, actions)
	end
	local get = Locale.get
	switchRow(list, "saver", "picture", 10, { get("graphicsHigh"), get("graphicsSaver") }, 0, actions)
	switchRow(list, "path", "walk", 11, { get("on"), get("off") }, 1, actions)
	switchRow(list, "language", "language", 12, { "Indonesia", "English" }, 0, actions)
	if animate then
		Theme.stagger(list, 0.08)
	end
end

return SettingsUI
