--!strict
-- The card after each clinic patient, and the report at the end of a shift.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Make = require(script.Parent.Make)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Theme = require(script.Parent.UITheme)
local Types = require(Shared.Types)

local ShiftResults = {}

local GRADE_COLORS: { [string]: Color3 } = { S = Theme.warn, A = Theme.good, B = Theme.sky, C = Theme.muted }

local function percent(share: number): string
	return `{math.floor(share * 100 + 0.5)}%`
end

local function bar(row: ShiftMachine.Row, order: number, animate: boolean): any
	local share = if row.possible > 0 then row.earned / row.possible else 0
	local color = if share >= 0.85 then Theme.good elseif share >= 0.5 then Theme.warn else Theme.bad
	local fill = Make.new("Frame", {
		BackgroundColor3 = color,
		Size = UDim2.fromScale(if animate then 0 else share, 1),
	}, { Make.corner(Theme.pill) })
	if animate then
		Theme.play(fill, Theme.motion.fill, { Size = UDim2.fromScale(share, 1) })
	end
	return Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = order,
	}, {
		Make.text(Locale.get("row_" .. row.key), { TextSize = Theme.small }),
		Make.text(percent(share), {
			TextSize = Theme.small,
			Font = Theme.bold,
			TextXAlignment = Enum.TextXAlignment.Right,
		}),
		Make.new("Frame", {
			BackgroundColor3 = Theme.line,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 10),
		}, { Make.corner(Theme.pill), fill }),
	})
end

local function stamp(text: string, color: Color3, order: number): any
	return Make.text(text, {
		Name = "Stamp",
		Font = Theme.bold,
		TextSize = 64,
		TextColor3 = color,
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = order,
	})
end

local function rewards(xp: number, coins: number, order: number): any
	return Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 28),
		LayoutOrder = order,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		Make.pill(`+{xp} XP`, Theme.skySoft, Theme.skyText, { Name = "Xp", LayoutOrder = 1 }),
		Make.pill(Locale.get("plusCoins", coins), Theme.warnSoft, Theme.warnText, { LayoutOrder = 2 }),
	})
end

local function lessonCard(title: string, lines: { Types.Text }, soft: Color3, order: number): any
	local card = Make.stack({ BackgroundTransparency = 0, BackgroundColor3 = soft, LayoutOrder = order }, {
		Make.corner(),
		Make.padding(14, 10),
		Make.list({ Padding = UDim.new(0, 4) }),
		Make.text(title, { Font = Theme.bold, LayoutOrder = 0 }),
	})
	for index, line in lines do
		local text = Locale.pick(line)
		Make.text(if #lines > 1 then `• {text}` else text, { LayoutOrder = index, Parent = card })
	end
	return card
end

local function columns(window: Instance): (any, any)
	local left = Make.scroll({
		Name = "Scores",
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(0.38, -10, 1, -108),
		Parent = window,
	}, {})
	local right = Make.scroll({
		Name = "Feedback",
		Position = UDim2.new(0.38, 6, 0, 48),
		Size = UDim2.new(0.62, -6, 1, -108),
		Parent = window,
	}, {})
	return left, right
end

local function header(window: Instance, text: string)
	Make.text(text, { Font = Theme.bold, TextSize = 26, Parent = window })
end

local function goOn(window: Instance, key: string, onActivated: (() -> ())?)
	Make.button(Locale.get(key), if onActivated then "primary" else nil, onActivated, {
		Name = "GoOn",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(240, 48),
		Parent = window,
	})
end

function ShiftResults.renderCard(
	parent: Instance,
	card: ShiftMachine.PatientCard,
	onNext: () -> (),
	waiting: boolean, -- for the rest of the team
	animate: boolean
)
	local window = Make.window(parent, "PatientCard", Vector2.new(860, 560), animate)
	header(window, `{card.name} · {Locale.pick(card.conditionName)}`)
	local left, right = columns(window)
	stamp(percent(card.accuracy), if card.cured then Theme.goodText else Theme.badText, 1).Parent = left
	Make.text(
		Locale.get(if card.lost then "patientLost" elseif card.cured then "patientWell" else "patientNot"),
		{
			Font = Theme.bold,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
			Parent = left,
		}
	)
	rewards(card.xp, card.coins, 3).Parent = left
	for index, row in card.rows do
		bar(row, 3 + index, animate).Parent = left
	end
	if #card.notes > 0 then
		lessonCard(Locale.get("toImprove"), card.notes, Theme.badSoft, 1).Parent = right
	end
	lessonCard(Locale.get("takeaway"), { card.lesson }, Theme.accentSoft, 2).Parent = right
	if #card.helpers > 1 then
		Make.pill(Locale.get("teamBonus", ClinicConfig.teamBonus * 100), Theme.accentSoft, Theme.accent, {
			Name = "TeamBonus",
			LayoutOrder = 20,
			Parent = left,
		})
	end
	goOn(window, if waiting then "waitingTeam" else "continue", if waiting then nil else onNext)
end

function ShiftResults.renderReport(
	parent: Instance,
	report: ShiftMachine.Report,
	onLeave: () -> (),
	animate: boolean
)
	local window = Make.window(parent, "ShiftReport", Vector2.new(860, 580), animate)
	header(window, `{Locale.get("shiftReport")} · {Locale.get("shift_" .. report.shift)}`)
	local left, right = columns(window)
	stamp(report.grade, GRADE_COLORS[report.grade], 1).Parent = left
	Make.text(Locale.get("reportFacts", report.cured, report.patients, report.bestStreak), {
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 2,
		Parent = left,
	})
	rewards(report.xp, report.coins, 3).Parent = left
	for index, row in report.rows do
		bar(row, 3 + index, animate).Parent = left
	end
	for index, card in report.cards do
		local lines: { Types.Text } = table.clone(card.notes)
		if #lines == 0 then
			lines = { { ID = "Tanpa kesalahan.", EN = "No mistakes." } }
		end
		lessonCard(
			`{index}. {card.name} · {Locale.pick(card.conditionName)} · {percent(card.accuracy)}`,
			lines,
			if card.cured then Theme.goodSoft else Theme.badSoft,
			index
		).Parent =
			right
	end
	goOn(window, "endShift", onLeave)
end

return ShiftResults
