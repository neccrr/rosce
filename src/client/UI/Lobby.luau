--!strict
-- The menu. Hospital shifts come first; the OSCE stations are behind their own tab.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Codex = require(Shared.Clinic.Codex)
local Icons = require(Shared.UI.Icons)
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Progress = require(Shared.Clinic.Progress)
local Theme = require(script.Parent.UITheme)
local Types = require(Shared.Types)

export type Actions = {
	practice: (station: string) -> (),
	exam: () -> (),
	choose: (key: string, value: string?) -> (), -- a field of the choice
	startShift: () -> (),
	toggleLanguage: () -> (),
	open: (panel: string) -> (), -- see PanelController
	close: () -> (),
}

-- `department` nil takes patients from every open department.
export type Extras = { codex: { [string]: number }, teams: number }
export type Choice = { page: "shift" | "academic", shift: string, department: string? }

local SHIFT_ICONS: { [string]: string } = { Morning = "sun", Emergency = "siren", Endless = "infinity" }
local CARD_ROWS = 3 -- two rows of departments and one of shifts
local HEADINGS = 90 -- the two headings and the gaps between the rows
local COMPACT_GAPS = 26 -- a phone has no room for the headings, only for the gaps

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

-- A card to choose: an icon, a title and a line below it.
local function choiceCard(
	icon: string,
	title: string,
	detail: string,
	chosen: boolean,
	onActivated: (() -> ())?,
	props: { [string]: any }
): any
	local open = onActivated ~= nil
	local color = if not open then Theme.muted elseif chosen then Theme.accent else Theme.sky
	local settings: { [string]: any } = {
		BackgroundColor3 = if not open
			then Theme.raised
			elseif chosen then Theme.accentSoft
			else Theme.surface,
	}
	for name, value in props do
		settings[name] = value
	end
	local button = Make.button("", nil, onActivated, settings)
	if chosen then
		local stroke = button:FindFirstChildOfClass("UIStroke")
		stroke.Color = Theme.accent
		stroke.Thickness = 2.5
	end
	Icons.new(if open then icon else "lock", 32, color, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0.5, 0),
		Parent = button,
	})
	Make.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(58, 0),
		Size = UDim2.new(1, -66, 1, 0),
		Parent = button,
	}, {
		Make.list({ Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center }),
		Make.text(title, {
			Font = Theme.bold,
			TextColor3 = if open then Theme.ink else Theme.muted,
			LayoutOrder = 1,
		}),
		Make.text(detail, { TextSize = 14, TextColor3 = Theme.muted, LayoutOrder = 2 }),
	})
	return button
end

-- `rows` rows of cards. Together the grids fill the page, so there is no empty space and no
-- scrolling, also on a phone.
local function cardGrid(parent: Instance, name: string, rows: number, order: number): any
	local taken = if Theme.compact then COMPACT_GAPS else HEADINGS
	return Make.new("Frame", {
		Name = name,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, rows / CARD_ROWS, -taken * rows / CARD_ROWS),
		LayoutOrder = order,
		Parent = parent,
	}, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(1 / 3, -7, 1 / rows, -10 * (rows - 1) / rows),
			CellPadding = UDim2.fromOffset(10, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
end

local function shiftPage(
	page: Instance,
	departments: { string },
	choice: Choice,
	extras: Extras,
	actions: Actions
)
	local buttons = Theme.tap(58)
	local function heading(key: string, order: number): any
		return not Theme.compact
			and Make.text(Locale.get(key), {
				Font = Theme.bold,
				TextSize = Theme.heading,
				LayoutOrder = order,
			})
	end
	local list = Make.new("Frame", {
		Name = "ShiftPage",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -buttons - (if Theme.compact then 0 else 16)),
		Parent = page,
	}, {
		Make.list({ Padding = UDim.new(0, if Theme.compact then 16 else Theme.gap) }),
		heading("chooseDepartment", 1),
		heading("chooseShift", 3),
	})
	local cards = cardGrid(list, "Departments", 2, 2)
	choiceCard(
		"hospital",
		Locale.get("everyDepartment"),
		Locale.get("openDepartments", #departments, #Choices.departments),
		choice.department == nil,
		function()
			actions.choose("department", nil)
		end,
		{ Name = "department_All", LayoutOrder = 0 }
	).Parent =
		cards
	for index, department in Choices.departments do
		local open = table.find(departments, department.id) ~= nil
		local rank = ClinicConfig.ranks[(ClinicConfig.departmentRank :: any)[department.id]]
		choiceCard(
			department.icon,
			Locale.pick(department.name),
			if open
				then Locale.pick(department.info)
				else Locale.get("opensAt", Locale.pick(rank.title), rank.xp),
			choice.department == department.id,
			if open
				then function()
					actions.choose("department", department.id)
				end
				else nil,
			{ Name = "department_" .. department.id, LayoutOrder = index }
		).Parent =
			cards
	end
	local shifts = cardGrid(list, "Shifts", 1, 4)
	for index, shift in ClinicConfig.shifts do
		choiceCard(
			SHIFT_ICONS[shift.id],
			Locale.get("shift_" .. shift.id),
			Locale.get("shiftInfo_" .. shift.id, shift.patients or shift.maxLost or 0),
			choice.shift == shift.id,
			function()
				actions.choose("shift", shift.id)
			end,
			{ Name = shift.id, LayoutOrder = index }
		).Parent =
			shifts
	end
	Make.iconButton("play", Locale.get("startShift"), "primary", actions.startShift, {
		Name = "StartShift",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.new(0.34, 0, 0, buttons),
		TextSize = 22,
		Parent = page,
	})
	local panels = {
		{
			id = "codex",
			icon = "book",
			text = `{Locale.get("caseBook")} {Codex.count(extras.codex)}/{#Codex.pages}`,
		},
		{
			id = "teams",
			icon = "users",
			text = Locale.get("joinTeam") .. (if extras.teams > 0 then ` ({extras.teams})` else ""),
		},
		{ id = "room", icon = "door", text = Locale.get("myRoom") },
	}
	for index, panel in panels do
		Make.iconButton(panel.icon, panel.text, nil, function()
			actions.open(panel.id)
		end, {
			Name = "open_" .. panel.id,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale((index - 1) * 0.22, 1),
			Size = UDim2.new(0.22, -10, 0, buttons),
			TextSize = Theme.small,
			Parent = page,
		})
	end
end

local function academicPage(page: Instance, state: Types.LobbyState, actions: Actions)
	-- Practice: one button per station.
	local practice = Make.scroll({
		Name = "Practice",
		Size = UDim2.new(0.62, -12, 1, 0),
		Parent = page,
	}, {
		Make.text(Locale.get("osce"), { Font = Theme.bold, TextSize = Theme.heading, LayoutOrder = 1 }),
		Make.text(Locale.get("practiceInfo"), { TextColor3 = Theme.muted, LayoutOrder = 2 }),
	})
	local grid = Make.stack({ LayoutOrder = 3, Parent = practice }, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(0.5, -5, 0, Theme.tap(78)),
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
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.38, -12, 1, 0),
		Parent = page,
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

function Lobby.render(
	parent: Instance,
	state: Types.LobbyState?,
	profile: { xp: number, coins: number, codex: { [string]: number } }?,
	departments: { string }, -- the open ones
	choice: Choice,
	teams: number, -- shifts that can be joined
	actions: Actions,
	animate: boolean
)
	local panel = Make.window(parent, "Lobby", Vector2.new(940, 660), animate)

	-- From the right: close, the language, the settings and the academic mode.
	local side = Theme.touch
	local gap = Theme.gap
	local language, academic = 128, 212
	local taken = side * 2 + language + academic + gap * 4
	Make.text(Locale.get("appTitle"), {
		Font = Theme.bold,
		TextSize = if Theme.compact then 26 else Theme.title,
		Size = UDim2.new(1, -taken, 0, if Theme.compact then 32 else 40),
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
		TextSize = if Theme.compact then Theme.small else Theme.body,
		Position = UDim2.fromOffset(0, if Theme.compact then 32 else 42),
		Size = UDim2.new(1, -taken, 0, 22),
		AutomaticSize = Enum.AutomaticSize.None,
		Parent = panel,
	})
	-- The academic mode is one quiet button; everything else is about the shift.
	local isAcademic = choice.page == "academic"
	Make.iconButton(
		if isAcademic then "hospital" else "academic",
		Locale.get(if isAcademic then "clinic" else "academicMode"),
		nil,
		function()
			actions.choose("page", if isAcademic then "shift" else "academic")
		end,
		{
			Name = "SwitchPage",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -side * 2 - language - gap * 3, 0, 0),
			Size = UDim2.fromOffset(academic, side),
			TextSize = Theme.small,
			TextColor3 = Theme.muted,
			Parent = panel,
		}
	)
	Make.button(Locale.get("switchLanguage"), nil, actions.toggleLanguage, {
		Name = "Language",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -side - gap, 0, 0),
		Size = UDim2.fromOffset(language, side),
		TextSize = Theme.small,
		Parent = panel,
	})
	local gear = Make.button("", nil, function()
		actions.open("settings")
	end, {
		Name = "open_settings",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -side - language - gap * 2, 0, 0),
		Size = UDim2.fromOffset(side, side),
		Parent = panel,
	})
	Icons.new("settings", 22, Theme.ink, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = gear,
	})
	Make.closeButton(panel, actions.close).Name = "Close"

	if not state then
		Make.text(Locale.get("loading"), { Position = UDim2.fromOffset(0, 90), Parent = panel })
		return
	end

	local top = if Theme.compact then side + 8 else 80
	local footer = if Theme.compact then 22 else 26
	Make.text(Locale.get("disclaimer"), {
		Name = "Disclaimer",
		TextSize = 14,
		TextColor3 = Theme.muted,
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, footer),
		Parent = panel,
	})

	local page = Make.new("Frame", {
		Name = "Page",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 1, -top - footer - (if isAcademic then 8 else 0)),
		Parent = panel,
	})
	if isAcademic then
		academicPage(page, state, actions)
	else
		shiftPage(
			page,
			departments,
			choice,
			{ codex = if profile then profile.codex else {}, teams = teams },
			actions
		)
	end
	if animate then
		for _, name in { "Departments", "Shifts" } do
			local cards = page:FindFirstChild(name, true)
			if cards then
				Theme.stagger(cards, 0.1)
			end
		end
	end
end

return Lobby
