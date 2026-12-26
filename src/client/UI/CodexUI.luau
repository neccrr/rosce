--!strict
-- The case book: a page for every kind of patient, open once treated correctly.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local CaseTypes = require(Shared.Content.Clinic.CaseTypes)
local Choices = require(Shared.Content.Clinic.Choices)
local Codex = require(Shared.Clinic.Codex)
local Icons = require(Shared.UI.Icons)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.UITheme)

export type State = { department: string?, page: string? }
export type Actions = {
	close: () -> (),
	filter: (department: string?) -> (),
	open: (page: string) -> (),
}

local CodexUI = {}

local function lines(texts: { CaseTypes.Text }): string
	local found = {}
	for _, text in texts do
		table.insert(found, `• {Locale.pick(text)}`)
	end
	return table.concat(found, "\n")
end

local function questions(condition: CaseTypes.Condition): string
	local texts = {}
	for _, id in condition.key do
		table.insert(texts, Choices.questions[id])
	end
	return lines(texts)
end

local function tests(condition: CaseTypes.Condition): string
	local texts = {}
	for _, order in Choices.orders do
		if table.find(condition.needs, order.id) then
			table.insert(texts, order.name)
		end
	end
	return lines(texts)
end

local function treatment(condition: CaseTypes.Condition): string
	local texts = {}
	for _, therapy in Choices.therapies do
		if therapy.id == condition.therapy then
			table.insert(texts, therapy.text)
		end
	end
	for _, step in Choices.steps do
		if condition.steps and table.find(condition.steps, step.id) then
			table.insert(texts, step.text)
		end
	end
	return lines(texts)
end

local function section(title: string, text: string, order: number): any
	return Make.stack({ LayoutOrder = order }, {
		Make.list({ Padding = UDim.new(0, 2) }),
		Make.text(title, {
			Font = Theme.bold,
			TextSize = Theme.small,
			TextColor3 = Theme.accent,
			LayoutOrder = 1,
		}),
		Make.text(text, { TextSize = Theme.small, LayoutOrder = 2 }),
	})
end

local function conditionPage(
	parent: Instance,
	condition: CaseTypes.Condition,
	percent: number?,
	order: number
)
	local at = order * 10
	Make.text(Locale.pick(condition.name), {
		Font = Theme.bold,
		TextSize = Theme.heading,
		LayoutOrder = at,
		Parent = parent,
	})
	if not percent then
		Make.text(Locale.get("pageHalf"), {
			TextSize = Theme.small,
			TextColor3 = Theme.muted,
			LayoutOrder = at + 1,
			Parent = parent,
		})
		return
	end
	local pills = Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = at + 1,
		Parent = parent,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal }) })
	Make.pill(Locale.get("bestResult", percent), Theme.goodSoft, Theme.goodText, { Parent = pills })
	if condition.airborne then
		Make.pill(Locale.get("row_protection"), Theme.warnSoft, Theme.warnText, { Parent = pills })
	end
	section(Locale.get("keyQuestions"), questions(condition), at + 2).Parent = parent
	section(Locale.get("neededTests"), tests(condition), at + 3).Parent = parent
	section(Locale.get("therapy"), treatment(condition), at + 4).Parent = parent
	section(Locale.get("takeaway"), Locale.pick(condition.lesson), at + 5).Parent = parent
end

local function pageCard(page: Codex.Page, best: number?, chosen: boolean, order: number, open: () -> ()): any
	local icon = "lock"
	for _, department in Choices.departments do
		if best and department.id == page.department then
			icon = department.icon
		end
	end
	local card = Make.button("", nil, if best then open else nil, {
		Name = "page_" .. page.id,
		LayoutOrder = order,
		BackgroundColor3 = if not best
			then Theme.raised
			elseif chosen then Theme.accentSoft
			else Theme.surface,
	})
	if chosen then
		card:FindFirstChildOfClass("UIStroke").Color = Theme.accent
	end
	Icons.new(icon, 26, if best then Theme.accent else Theme.muted, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 12, 0.5, 0),
		Parent = card,
	})
	Make.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(48, 0),
		Size = UDim2.new(1, -54, 1, 0),
		Parent = card,
	}, {
		Make.list({ Padding = UDim.new(0, 1), VerticalAlignment = Enum.VerticalAlignment.Center }),
		Make.text(if best then Locale.pick(page.name) else Locale.get("pageClosed"), {
			Font = Theme.bold,
			TextSize = Theme.small,
			TextColor3 = if best then Theme.ink else Theme.muted,
			LayoutOrder = 1,
		}),
		if best
			then Make.text(Locale.get("bestResult", best), {
				TextSize = 14,
				TextColor3 = Theme.goodText,
				LayoutOrder = 2,
			})
			else false,
	})
	return card
end

function CodexUI.render(
	parent: Instance,
	solved: { [string]: number },
	state: State,
	actions: Actions,
	animate: boolean
)
	local window = Make.window(parent, "Codex", Vector2.new(1000, 620), animate)
	Make.text(`{Locale.get("caseBook")} · {Codex.count(solved)}/{#Codex.pages}`, {
		Name = "Title",
		Font = Theme.bold,
		TextSize = 26,
		Parent = window,
	})
	Make.closeButton(window, actions.close)

	local filters = Make.new("Frame", {
		Name = "Filters",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, Theme.touch + 8),
		Size = UDim2.new(1, 0, 0, Theme.touch),
		Parent = window,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal }) })
	local function filter(id: string?, text: string, order: number)
		Make.button(text, if state.department == id then "primary" else nil, function()
			actions.filter(id)
		end, {
			Name = "codex_" .. (id or "All"),
			LayoutOrder = order,
			TextSize = 14,
			Size = UDim2.new(1 / (#Choices.departments + 1), -7, 1, 0),
			Parent = filters,
		})
	end
	filter(nil, Locale.get("everyDepartment"), 0)
	for index, department in Choices.departments do
		filter(department.id, Locale.pick(department.short), index)
	end

	local top = Theme.touch * 2 + 20
	local pages = Make.scroll({
		Name = "Pages",
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(0.56, -8, 1, -top),
		Parent = window,
	}, {})
	local grid = Make.stack({ Parent = pages }, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(0.5, -5, 0, Theme.tap(66)),
			CellPadding = UDim2.fromOffset(8, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local detail = Make.new("Frame", {
		Name = "Detail",
		BackgroundColor3 = Theme.raised,
		Position = UDim2.new(0.56, 8, 0, top),
		Size = UDim2.new(0.44, -8, 1, -top),
		Parent = window,
	}, { Make.corner(), Make.padding(14, 12) })
	local text = Make.scroll({ Name = "PageText", Size = UDim2.fromScale(1, 1), Parent = detail }, {})
	local shown = false
	for index, page in Codex.pages do
		if state.department and state.department ~= page.department then
			continue
		end
		local best = Codex.best(page, solved)
		local chosen = best ~= nil and state.page == page.id
		pageCard(page, best, chosen, index, function()
			actions.open(page.id)
		end).Parent = grid
		if chosen then
			shown = true
			for order, condition in page.conditions do
				conditionPage(text, condition, solved[condition.id], order)
			end
		end
	end
	if animate then
		Theme.stagger(grid, 0.1)
	end
	if not shown then
		Make.text(Locale.get("codexInfo"), { TextColor3 = Theme.muted, Parent = text })
	end
end

return CodexUI
