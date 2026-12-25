--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Progress = require(Shared.Clinic.Progress)
local Theme = require(script.Parent.UITheme)
local Types = require(Shared.Types)

export type Actions = {
	practice: (station: string) -> (),
	exam: () -> (),
	shift: (id: string) -> (),
	toggleLanguage: () -> (),
	close: () -> (),
}

local SHIFT_COLORS = { Theme.accentSoft, Theme.badSoft, Theme.skySoft }
local OSCE_TOP = 192 -- below the shifts
local FOOTER = 26

local Lobby = {}

local function stationButton(index: number, station: any, state: Types.LobbyState, actions: Actions): any
	local best = state.best[station.id]
	local detail = if not station.available
		then Locale.get("comingSoon")
		elseif best then Locale.get("bestScore", best.percent)
		else Locale.get("noScore")
	local onActivated = if station.available
		then function()
			actions.practice(station.id)
		end
		else nil
	local button = Make.button("", nil, onActivated, {
		LayoutOrder = index,
		BackgroundColor3 = if station.available then Theme.surface else Theme.raised,
		Name = station.id,
	})
	Make.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = button }, {
		Make.padding(12, 6),
		Make.list({ Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center }),
		Make.text(`{index}. {Locale.pick(station.title)}`, {
			Font = Theme.bold,
			TextColor3 = if station.available then Theme.ink else Theme.muted,
			LayoutOrder = 1,
		}),
		Make.text(detail, { TextSize = Theme.small, TextColor3 = Theme.muted, LayoutOrder = 2 }),
	})
	return button
end

local function shiftButtons(parent: Instance, actions: Actions)
	Make.text(Locale.get("clinic"), {
		Font = Theme.bold,
		TextSize = Theme.heading,
		Position = UDim2.fromOffset(0, 76),
		Parent = parent,
	})
	local row = Make.new("Frame", {
		Name = "Shifts",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 104),
		Size = UDim2.new(1, 0, 0, 72),
		Parent = parent,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }) })
	for index, shift in ClinicConfig.shifts do
		local count = shift.patients or shift.maxLost or 0
		local button = Make.button("", nil, function()
			actions.shift(shift.id)
		end, {
			Name = shift.id,
			LayoutOrder = index,
			BackgroundColor3 = SHIFT_COLORS[index],
			Size = UDim2.new(1 / #ClinicConfig.shifts, -7, 1, 0),
			Parent = row,
		})
		Make.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = button }, {
			Make.padding(14, 9),
			Make.list({ Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center }),
			Make.text(Locale.get("shift_" .. shift.id), { Font = Theme.bold, LayoutOrder = 1 }),
			Make.text(Locale.get("shiftInfo_" .. shift.id, count), {
				TextSize = Theme.small,
				TextColor3 = Theme.muted,
				LayoutOrder = 2,
			}),
		})
	end
end

function Lobby.render(
	parent: Instance,
	state: Types.LobbyState?,
	profile: { xp: number, coins: number }?,
	actions: Actions
)
	local panel = Make.panel({
		Name = "Lobby",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -40, 1, -24),
		Parent = parent,
	}, {
		Make.new("UISizeConstraint", { MaxSize = Vector2.new(940, 660) }),
		Make.padding(24, 20),
	})

	Make.text(Locale.get("appTitle"), {
		Font = Theme.bold,
		TextSize = Theme.title,
		Size = UDim2.new(1, -310, 0, 40),
		AutomaticSize = Enum.AutomaticSize.None,
		Parent = panel,
	})
	local subtitle = Locale.get("appSubtitle")
	if profile then
		local rank = Progress.rank(profile.xp)
		subtitle =
			Locale.get("rankLine", Locale.pick(ClinicConfig.ranks[rank].title), profile.xp, profile.coins)
	end
	Make.text(subtitle, {
		TextColor3 = Theme.muted,
		Position = UDim2.fromOffset(0, 42),
		Size = UDim2.new(1, -310, 0, 22),
		AutomaticSize = Enum.AutomaticSize.None,
		Parent = panel,
	})
	Make.button(Locale.get("switchLanguage"), nil, actions.toggleLanguage, {
		Name = "Language",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(180, 44),
		Parent = panel,
	})
	Make.button(Locale.get("close"), nil, actions.close, {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -188, 0, 0),
		Size = UDim2.fromOffset(100, 44),
		Parent = panel,
	})

	if not state then
		Make.text(Locale.get("loading"), { Position = UDim2.fromOffset(0, 90), Parent = panel })
		return
	end

	shiftButtons(panel, actions)
	Make.text(Locale.get("disclaimer"), {
		Name = "Disclaimer",
		TextSize = 14,
		TextColor3 = Theme.muted,
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, FOOTER),
		Parent = panel,
	})

	-- Practice: one button per station.
	local practice = Make.scroll({
		Name = "Practice",
		Position = UDim2.fromOffset(0, OSCE_TOP),
		Size = UDim2.new(0.62, -12, 1, -OSCE_TOP - FOOTER),
		Parent = panel,
	}, {
		Make.text(Locale.get("osce"), { Font = Theme.bold, TextSize = Theme.heading, LayoutOrder = 1 }),
		Make.text(Locale.get("practiceInfo"), { TextColor3 = Theme.muted, LayoutOrder = 2 }),
	})
	local grid = Make.stack({ LayoutOrder = 3, Parent = practice }, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(0.5, -5, 0, 64),
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for index, station in state.stations do
		stationButton(index, station, state, actions).Parent = grid
	end

	-- Exam.
	Make.new("Frame", {
		Name = "Exam",
		BackgroundColor3 = Theme.accentSoft,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, OSCE_TOP),
		Size = UDim2.new(0.38, -12, 1, -OSCE_TOP - FOOTER),
		Parent = panel,
	}, {
		Make.corner(),
		Make.padding(18),
		Make.list({ Padding = UDim.new(0, 12) }),
		Make.text(Locale.get("exam"), { Font = Theme.bold, TextSize = Theme.heading, LayoutOrder = 1 }),
		Make.text(Locale.get("examInfo"), { LayoutOrder = 2 }),
		Make.button(
			Locale.get("startExam"),
			"primary",
			actions.exam,
			{ Name = "StartExam", LayoutOrder = 3 }
		),
		if state.savingAvailable
			then false
			else Make.text(Locale.get("savingOff"), {
				TextSize = Theme.small,
				TextColor3 = Theme.warnText,
				LayoutOrder = 4,
			}),
	})
end

return Lobby
