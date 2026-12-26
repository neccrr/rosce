--!strict
-- The settings: a volume for each kind of sound, and the language.

local Client = script.Parent.Parent
local AudioController = require(Client.Controllers.AudioController)
local Icons = require(game:GetService("ReplicatedStorage").Shared.UI.Icons)
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Sounds = require(game:GetService("ReplicatedStorage").Shared.UI.Sounds)
local Theme = require(script.Parent.UITheme)

export type Actions = {
	close: () -> (),
	setVolume: (group: string, volume: number) -> (),
	toggleLanguage: () -> (),
}

local STEPS = 4
local ICONS: { [string]: string } = { master = "volume", effects = "hospital", ambience = "music" }

local SettingsUI = {}

local function volumeRow(group: string, order: number, actions: Actions): any
	local volume = AudioController.volume(group)
	local row = Make.new("Frame", {
		Name = "Volume_" .. group,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 52),
		LayoutOrder = order,
	})
	Icons.new(ICONS[group], 24, if volume > 0 then Theme.accent else Theme.muted, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Parent = row,
	})
	Make.text(Locale.get("volume_" .. group), {
		Font = Theme.bold,
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Center,
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(0.4, -36, 1, 0),
		Parent = row,
	})
	local steps = Make.new("Frame", {
		Name = "Steps",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.new(0.6, 0, 0, Theme.touch),
		Parent = row,
	}, {
		Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }),
	})
	for step = 0, STEPS do
		local value = step / STEPS
		local on = if step == 0 then volume == 0 else volume >= value
		Make.button(if step == 0 then Locale.get("off") else "", nil, function()
			actions.setVolume(group, value)
		end, {
			Name = `step_{step}`,
			LayoutOrder = step,
			TextSize = Theme.small,
			TextColor3 = if on then Theme.ink else Theme.muted,
			BackgroundColor3 = if not on then Theme.raised elseif step == 0 then Theme.line else Theme.accent,
			Size = UDim2.new(1 / (STEPS + 1), -5, 1, 0),
			Parent = steps,
		})
	end
	return row
end

function SettingsUI.render(parent: Instance, actions: Actions, animate: boolean)
	local window = Make.window(parent, "Settings", Vector2.new(620, 380), animate)
	Make.text(Locale.get("settings"), { Font = Theme.bold, TextSize = 26, Parent = window })
	Make.closeButton(window, actions.close)
	local list = Make.scroll({
		Name = "SettingsList",
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 1, -58),
		Parent = window,
	}, {})
	for index, group in Sounds.groups do
		volumeRow(group.id, index, actions).Parent = list
	end
	Make.iconButton("language", Locale.get("switchLanguage"), nil, actions.toggleLanguage, {
		Name = "SettingsLanguage",
		LayoutOrder = 10,
		Size = UDim2.new(1, 0, 0, 50),
		Parent = list,
	})
end

return SettingsUI
