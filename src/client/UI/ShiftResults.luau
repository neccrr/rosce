--!strict
-- The card after each clinic patient, and the report at the end of a shift.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local AudioController = require(script.Parent.Parent.Controllers.AudioController)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Icons = require(Shared.UI.Icons)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Make = require(script.Parent.Make)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Theme = require(script.Parent.UITheme)
local Types = require(Shared.Types)

local ShiftResults = {}

local GRADE_COLORS: { [string]: Color3 } = { S = Theme.warn, A = Theme.good, B = Theme.sky, C = Theme.muted }

local STAMP_DELAY = 0.35 -- seconds, once the window has arrived
local MAX_FLAMES = 5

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

-- The result in large letters, tilted like a stamp. It comes down with a thud.
local function stamp(parent: Instance, text: string, color: Color3, animate: boolean)
	local box = Make.new("Frame", {
		Name = "StampBox",
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, if Theme.compact then 72 else 96),
		Parent = parent,
	})
	local label = Make.new("TextLabel", {
		Name = "Stamp",
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Font = Theme.bold,
		Position = UDim2.fromScale(0.5, 0.5),
		Rotation = -7,
		Size = UDim2.fromOffset(84, if Theme.compact then 58 else 74),
		Text = text,
		TextColor3 = color,
		TextSize = if Theme.compact then 44 else 58,
		Parent = box,
	}, {
		Make.corner(14),
		Make.padding(16, 0),
		Make.new("UIStroke", {
			Color = color,
			Thickness = 5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
	})
	if animate then
		Theme.slam(label, STAMP_DELAY)
		task.delay(STAMP_DELAY + 0.1, function()
			if label.Parent then
				AudioController.play("stamp")
			end
		end)
	end
end

-- One flame for each patient in a row that went well. They light up one by one.
local function flames(parent: Instance, streak: number, animate: boolean)
	if streak < 2 then
		return
	end
	local row = Make.new("Frame", {
		Name = "Flames",
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 28),
		Parent = parent,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
		}),
	})
	for index = 1, math.min(streak, MAX_FLAMES) do
		local flame = Icons.new("flame", 22, Theme.warn, { LayoutOrder = index, Parent = row })
		if animate then
			Theme.pop(flame, 0, STAMP_DELAY + 0.25 + index * 0.09)
		end
	end
	Make.text(Locale.get("streakLine", streak), {
		AutomaticSize = Enum.AutomaticSize.X,
		Font = Theme.bold,
		LayoutOrder = MAX_FLAMES + 1,
		Size = UDim2.fromOffset(0, 20),
		TextColor3 = Theme.warnText,
		TextSize = Theme.small,
		TextWrapped = false,
		Parent = row,
	})
end

local function rewards(parent: Instance, xp: number, coins: number, animate: boolean)
	local row = Make.new("Frame", {
		Name = "Rewards",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 32),
		LayoutOrder = 4,
		Parent = parent,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	})
	local size = UDim2.fromOffset(0, 30)
	local props = { Name = "Xp", LayoutOrder = 1, Size = size, TextSize = Theme.body, Parent = row }
	local xpPill = Make.pill(`+{xp} XP`, Theme.skySoft, Theme.skyText, props)
	props.Name, props.LayoutOrder = "Coins", 2
	local coinPill = Make.pill(Locale.get("plusCoins", coins), Theme.warnSoft, Theme.warnText, props)
	if animate then
		local delay = STAMP_DELAY + 0.3
		Theme.count(row, 0, xp, function(value)
			xpPill.Text = `+{value} XP`
			coinPill.Text = Locale.get("plusCoins", if xp > 0 then math.round(coins * value / xp) else coins)
		end, delay)
		Theme.pop(xpPill, 1.25, delay + 0.7)
		Theme.pop(coinPill, 1.25, delay + 0.78)
	end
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
	local top = if Theme.compact then 38 else 48
	local bottom = Theme.tap(48) + 12
	local left = Make.scroll({
		Name = "Scores",
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(0.38, -10, 1, -top - bottom),
		Parent = window,
	}, {})
	local right = Make.scroll({
		Name = "Feedback",
		Position = UDim2.new(0.38, 6, 0, top),
		Size = UDim2.new(0.62, -6, 1, -top - bottom),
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
		Size = UDim2.fromOffset(240, Theme.tap(48)),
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
	stamp(left, percent(card.accuracy), if card.cured then Theme.goodText else Theme.badText, animate)
	Make.text(
		Locale.get(if card.lost then "patientLost" elseif card.cured then "patientWell" else "patientNot"),
		{
			Font = Theme.bold,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
			Parent = left,
		}
	)
	flames(left, if card.cured then card.streak else 0, animate)
	rewards(left, card.xp, card.coins, animate)
	for index, row in card.rows do
		bar(row, 4 + index, animate).Parent = left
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
	if animate then
		Theme.stagger(right, 0.15)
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
	stamp(left, report.grade, GRADE_COLORS[report.grade], animate)
	Make.text(Locale.get("reportFacts", report.cured, report.patients, report.bestStreak), {
		TextXAlignment = Enum.TextXAlignment.Center,
		LayoutOrder = 2,
		Parent = left,
	})
	flames(left, report.bestStreak, animate)
	rewards(left, report.xp, report.coins, animate)
	for index, row in report.rows do
		bar(row, 4 + index, animate).Parent = left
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
	if animate then
		Theme.stagger(right, 0.15)
	end
	goOn(window, "endShift", onLeave)
end

return ShiftResults
