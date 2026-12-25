--!strict
-- The score card after each station and the full report after an exam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent.Parent
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.UITheme)
local Types = require(ReplicatedStorage.Shared.Types)

export type Button = { text: string, style: string?, name: string, onActivated: () -> () }

local PASS_COLOR_FROM = 70 -- only colours the number; it is not a pass mark

local Results = {}

local function frame(parent: Instance, title: string, subtitle: string, buttons: { Button }): any
	local panel = Make.panel({
		Name = "Results",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -40, 1, -24),
		Parent = parent,
	}, {
		Make.new("UISizeConstraint", { MaxSize = Vector2.new(940, 660) }),
		Make.padding(24, 18),
	})
	Make.text(title, {
		Font = Theme.bold,
		TextSize = 26,
		AutomaticSize = Enum.AutomaticSize.None,
		Size = UDim2.new(1, 0, 0, 30),
		Parent = panel,
	})
	Make.text(subtitle, {
		TextColor3 = Theme.muted,
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromOffset(0, 32),
		Size = UDim2.new(1, 0, 0, 20),
		Parent = panel,
	})
	local row = Make.new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 44),
		Parent = panel,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),
	})
	for index, button in buttons do
		Make.button(button.text, button.style, button.onActivated, {
			Name = button.name,
			Size = UDim2.fromOffset(210, 44),
			LayoutOrder = index,
			Parent = row,
		})
	end
	return panel
end

local function fact(label: string, value: string, order: number, color: Color3?): any
	return Make.stack({ LayoutOrder = order }, {
		Make.text(
			label,
			{ TextSize = Theme.small, TextColor3 = Theme.muted, Size = UDim2.new(1, -90, 0, 0) }
		),
		Make.text(value, {
			Font = Theme.bold,
			TextColor3 = color or Theme.ink,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.fromOffset(88, 20),
			TextXAlignment = Enum.TextXAlignment.Right,
		}),
	})
end

local function percentColor(percent: number): Color3
	return if percent >= PASS_COLOR_FROM then Theme.goodText else Theme.warnText
end

local function summary(panel: Instance, percent: number, children: { any })
	local box = Make.new("Frame", {
		Name = "Summary",
		BackgroundColor3 = Theme.raised,
		Position = UDim2.fromOffset(0, 66),
		Size = UDim2.new(0.3, -10, 1, -124),
		Parent = panel,
	}, {
		Make.corner(),
		Make.padding(16),
		Make.list({ Padding = UDim.new(0, 10) }),
		Make.text(`{percent}%`, {
			Name = "Percent",
			Font = Theme.bold,
			TextSize = 52,
			TextColor3 = percentColor(percent),
			LayoutOrder = 0,
		}),
	})
	for _, child in children do
		if child then
			child.Parent = box
		end
	end
end

local function statusText(row: Types.ScoreRow): (string, Color3)
	if row.status == "outOfOrder" then
		return Locale.get("rowOutOfOrder"), Theme.warnText
	elseif row.status == "partial" then
		return Locale.get("rowPartial", row.count, row.times), Theme.warnText
	elseif row.status == "incorrect" then
		return Locale.get("rowIncorrect"), Theme.badText
	elseif row.status == "missed" then
		return Locale.get("rowMissed"), Theme.badText
	elseif row.flagged then
		return Locale.get("rowLate"), Theme.warnText
	end
	return Locale.get("rowDone"), Theme.goodText
end

local function points(value: number): string
	return if value % 1 == 0 then tostring(value) else Locale.number(value, 1)
end

local function scoreRow(row: Types.ScoreRow, order: number): any
	local status, color = statusText(row)
	local isPlain = row.status == "done" and not row.flagged
	local heading = `{status} · {points(row.earned)}/{points(row.points)}`
	if row.critical then
		heading = `{Locale.get("critical")} · {heading}`
	end
	return Make.stack({
		LayoutOrder = order,
		BackgroundTransparency = 0,
		BackgroundColor3 = if row.flagged then Theme.badSoft else Theme.raised,
	}, {
		Make.corner(6),
		Make.padding(12, 8),
		Make.list({ Padding = UDim.new(0, 2) }),
		Make.text(
			heading,
			{ TextSize = Theme.small, Font = Theme.bold, TextColor3 = color, LayoutOrder = 1 }
		),
		Make.text(Locale.pick(row.text), { Font = Theme.medium, LayoutOrder = 2 }),
		if row.given
				and row.expected
				and not isPlain
			then Make.text(
				Locale.get("yourAnswer", Locale.pick(row.given), Locale.pick(row.expected)),
				{ TextSize = Theme.small, LayoutOrder = 3 }
			)
			else false,
		if row.feedback and not isPlain
			then Make.text(Locale.pick(row.feedback), {
				TextSize = Theme.small,
				TextColor3 = Theme.muted,
				LayoutOrder = 4,
			})
			else false,
	})
end

local function addRows(scroll: Instance, card: Types.ScoreCard, base: number)
	local groups = { needsWork = {}, doneWell = {} } :: { [string]: { Types.ScoreRow } }
	for _, row in card.rows do
		local group = if row.status == "done" and not row.flagged then "doneWell" else "needsWork"
		table.insert(groups[group], row)
	end
	for groupIndex, key in { "needsWork", "doneWell" } do
		local rows = groups[key]
		if #rows == 0 then
			continue
		end
		local order = base + groupIndex * 100
		Make.text(`{Locale.get(key)} ({#rows})`, { Font = Theme.bold, LayoutOrder = order, Parent = scroll })
		for index, row in rows do
			scoreRow(row, order + index).Parent = scroll
		end
	end
end

local function rowsScroll(panel: Instance): any
	return Make.scroll({
		Name = "Rows",
		Position = UDim2.new(0.3, 8, 0, 66),
		Size = UDim2.new(0.7, -8, 1, -124),
		Parent = panel,
	})
end

local function flaggedColor(flagged: number): Color3?
	return if flagged > 0 then Theme.badText else nil
end

function Results.renderCard(parent: Instance, card: Types.ScoreCard, buttons: { Button })
	local title = Locale.get("scoreCard") .. (if card.timedOut then ` · {Locale.get("timeUp")}` else "")
	local panel = frame(parent, title, Locale.pick(card.title), buttons)
	local time = Make.clock(card.timeUsed)
		.. (if card.timeLimit then ` / {Make.clock(card.timeLimit)}` else "")
	summary(panel, card.percent, {
		if card.newBest
			then Make.text(
				Locale.get("newBest"),
				{ Font = Theme.bold, TextColor3 = Theme.goodText, LayoutOrder = 1 }
			)
			else false,
		fact(Locale.get("stepsDone"), `{card.done}/{#card.rows}`, 2),
		fact(Locale.get("stepsMissed"), tostring(card.missed), 3),
		fact(Locale.get("criticalFlags"), tostring(card.flagged), 4, flaggedColor(card.flagged)),
		fact(Locale.get("timeUsed"), time, 5),
	})
	addRows(rowsScroll(panel), card, 0)
end

function Results.renderReport(parent: Instance, report: Types.ExamReport, buttons: { Button })
	local panel = frame(parent, Locale.get("examReport"), Locale.get("overall"), buttons)
	local facts =
		{ fact(Locale.get("criticalFlags"), tostring(report.flagged), 1, flaggedColor(report.flagged)) }
	for index, card in report.cards do
		table.insert(
			facts,
			fact(Locale.pick(card.title), `{card.percent}%`, index + 1, percentColor(card.percent))
		)
	end
	summary(panel, report.percent, facts)
	local scroll = rowsScroll(panel)
	for index, card in report.cards do
		local base = index * 1000
		Make.text(`{Locale.pick(card.title)} · {card.percent}% · {Make.clock(card.timeUsed)}`, {
			Font = Theme.bold,
			TextSize = Theme.heading,
			LayoutOrder = base,
			Parent = scroll,
		})
		addRows(scroll, card, base)
	end
end

return Results
