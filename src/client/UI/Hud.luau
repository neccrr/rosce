--!strict
-- The interface on top of the 3D view: a bar with title and timer, the checklist,
-- the tools at the bottom, and one panel that opens on the right. It draws `View`
-- and never changes it, apart from scroll positions; every input goes to Actions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Icons = require(ReplicatedStorage.Shared.UI.Icons)
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.UITheme)
local Types = require(ReplicatedStorage.Shared.Types)

export type Panel = "talk" | "notes" | "answers" | "joint"
export type Note = { label: Types.Text, text: Types.Text?, reading: Types.Reading?, status: string }

export type View = {
	start: Types.StationStart,
	panel: Panel?,
	topic: string,
	joint: string?,
	checklistOpen: boolean,
	tool: string?,
	held: { [string]: boolean }, -- tools picked up from the trolley
	worn: { string },
	ticks: number,
	progress: { [string]: number },
	display: Types.Text?,
	notes: { Note },
	spoken: { [string]: boolean },
	drafts: { [string]: string },
	answerStatus: { [string]: string },
	toast: { text: () -> string, tone: string }?,
	confirming: string?, -- "finish" | "leave"
	scroll: { [string]: Vector2 },
}

export type Actions = {
	openPanel: (panel: Panel?) -> (),
	setTopic: (topic: string) -> (),
	toggleChecklist: () -> (),
	pickTool: (tool: Types.Tool) -> (),
	takeOff: (item: string) -> (),
	moveJoint: (movement: string) -> (),
	say: (choice: string) -> (),
	draft: (field: string, text: string) -> (),
	answer: (field: string, value: string | number) -> (),
	finish: () -> (),
	leave: () -> (),
	toggleLanguage: () -> (),
}

local TOPICS = {
	"opening",
	"identity",
	"illness",
	"past",
	"family",
	"social",
	"explain",
	"position",
	"wash",
	"closing",
}

local MARGIN = 10
local ROBLOX_BAR = 58 -- pixels; Roblox's own buttons sit in the top corners

-- The columns for a computer and for a phone, where they have to fit side by side. The
-- panels end above the thumbstick and the jump button.
type Columns = {
	bar: number,
	left: number,
	right: number,
	toast: number,
	checklist: number, -- share of the height
	panelTop: UDim,
	panel: number, -- share of the height
	tools: number, -- in one row
}
local WIDE: Columns = {
	bar = 600,
	left = 270,
	right = 330,
	toast = 470,
	checklist = 0.52,
	panelTop = UDim.new(0.25, 0),
	panel = 0.55,
	tools = 6,
}
local NARROW: Columns = {
	bar = 450,
	left = 250,
	right = 255,
	toast = 440,
	checklist = 0.4,
	panelTop = UDim.new(0, ROBLOX_BAR + 18),
	panel = 0.54,
	tools = 4,
}
local TOOL_WIDTH = 116

local function columns(): Columns
	return if Theme.compact then NARROW else WIDE
end

local function barTop(): number
	return if Theme.compact then ROBLOX_BAR + 18 else ROBLOX_BAR
end

local Hud = {}

Hud.topics = TOPICS

-- Keeps the scroll position when the panel is drawn again, once its content has a size.
local function restoreScroll(view: View, name: string, scroll: any)
	task.spawn(function()
		RunService.RenderStepped:Wait()
		if not scroll.Parent then
			return
		end
		if view.scroll[name] then
			scroll.CanvasPosition = view.scroll[name]
		end
		scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			view.scroll[name] = scroll.CanvasPosition
		end)
	end)
end

function Hud.isComplete(view: View, step: Types.Step): boolean
	return (view.progress[step.id] or 0) >= Hud.timesOf(step)
end

function Hud.timesOf(step: Types.Step): number
	for _, value in step.action :: any do
		if type(value) == "table" then
			return #value
		end
	end
	return step.times or 1
end

-- The first step that is not finished yet (Practice only).
function Hud.nextStep(view: View): Types.Step?
	for _, step in view.start.steps or {} do
		if not Hud.isComplete(view, step) then
			return step
		end
	end
	return nil
end

local function single(props: { [string]: any }): { [string]: any }
	props.TextWrapped = false
	props.TextTruncate = Enum.TextTruncate.AtEnd
	props.AutomaticSize = Enum.AutomaticSize.None
	return props
end

local function topBar(parent: Instance, view: View): any
	local start = view.start
	local bar = Make.panel({
		Name = "TopBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, MARGIN),
		Size = UDim2.fromOffset(columns().bar, 44),
		Parent = parent,
	}, { Make.padding(14, 4) })
	local position = if start.total > 1 then `{start.position}/{start.total} · ` else ""
	Make.text(
		position .. Locale.pick(start.title),
		single({
			Font = Theme.bold,
			Size = UDim2.new(0.56, 0, 1, 0),
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = bar,
		})
	)
	Make.text(
		Locale.get("ticks", view.ticks),
		single({
			TextSize = Theme.small,
			TextColor3 = Theme.goodText,
			Font = Theme.medium,
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.22, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = bar,
		})
	)
	return Make.text(
		Locale.get("noTimer"),
		single({
			Name = "Timer",
			Font = Theme.bold,
			TextSize = if start.endsAt then 24 else Theme.small,
			TextColor3 = if start.endsAt then Theme.ink else Theme.muted,
			Position = UDim2.fromScale(0.57, 0),
			Size = UDim2.new(0.2, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = bar,
		})
	)
end

local function checkRow(view: View, step: Types.Step, isCurrent: boolean, order: number): any
	local complete = Hud.isComplete(view, step)
	local count, times = view.progress[step.id] or 0, Hud.timesOf(step)
	local label = Locale.pick(step.text)
	if times > 1 and not complete then
		label ..= ` ({count}/{times})`
	end
	if step.critical then
		label ..= ` · {Locale.get("critical")}`
	end
	return Make.stack({
		LayoutOrder = order,
		BackgroundTransparency = if isCurrent then 0 else 1,
		BackgroundColor3 = Theme.accentSoft,
	}, {
		Make.corner(6),
		Make.padding(6, 4),
		if complete
			then Icons.new("check", 16, Theme.goodText, { Position = UDim2.fromOffset(0, 1) })
			else Make.new("Frame", {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(2, 3),
				Size = UDim2.fromOffset(12, 12),
			}, { Make.corner(Theme.pill), Make.stroke(Theme.muted) }),
		Make.stack({ Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -22, 0, 0) }, {
			Make.list({ Padding = UDim.new(0, 2) }),
			Make.text(label, {
				TextSize = Theme.small,
				Font = if isCurrent then Theme.bold else Theme.regular,
				TextColor3 = if complete then Theme.muted else Theme.ink,
				LayoutOrder = 1,
			}),
			if isCurrent and step.hint
				then Make.text(`{Locale.get("nextHint")}: {Locale.pick(step.hint)}`, {
					Name = "Hint",
					TextSize = Theme.small,
					TextColor3 = Theme.accent,
					LayoutOrder = 2,
				})
				else false,
		}),
	})
end

-- One section of the checklist at a time keeps the view of the room open.
local function checklistPanel(parent: Instance, view: View, actions: Actions)
	local steps = view.start.steps
	if not steps then
		return
	end
	local done = 0
	for _, step in steps do
		if Hud.isComplete(view, step) then
			done += 1
		end
	end
	Make.iconButton(
		if view.checklistOpen then "opened" else "closed",
		`{Locale.get("checklist")} {done}/{#steps}`,
		nil,
		actions.toggleChecklist,
		{
			Name = "ChecklistToggle",
			Position = UDim2.fromOffset(MARGIN, barTop()),
			Size = UDim2.fromOffset(columns().left, Theme.tap(38)),
			TextSize = Theme.small,
			Font = Theme.bold,
			Parent = parent,
		}
	)
	if not view.checklistOpen then
		return
	end
	local panel = Make.panel({
		Name = "ChecklistPanel",
		BackgroundTransparency = 0.08,
		Position = UDim2.fromOffset(MARGIN, barTop() + Theme.tap(38) + 6),
		Size = UDim2.new(0, columns().left, columns().checklist, 0),
		Parent = parent,
	}, { Make.padding(8) })
	local scroll = Make.scroll({ Name = "ChecklistScroll", Size = UDim2.fromScale(1, 1) })
	local nextStep = Hud.nextStep(view)
	if not nextStep then
		Make.text(Locale.get("allDone"), { Font = Theme.bold, TextColor3 = Theme.goodText, Parent = scroll })
		scroll.Parent = panel
		return
	end
	for _, section in view.start.sections do
		if section.id == nextStep.section then
			Make.text(Locale.pick(section.title), { Font = Theme.bold, LayoutOrder = 0, Parent = scroll })
		end
	end
	-- Finished steps of the section go below, so the next one is always in sight.
	local order = 0
	for _, step in steps do
		if step.section == nextStep.section then
			order += 1
			local place = if Hud.isComplete(view, step) then order + 1000 else order
			checkRow(view, step, step == nextStep, place).Parent = scroll
		end
	end
	scroll.Parent = panel
	restoreScroll(view, `checklist {nextStep.id}`, scroll)
end

-- Everything to press sits in the middle: Roblox's own buttons and chat are on the
-- left, and its player list is on the right.
local function menuRow(parent: Instance, view: View, actions: Actions)
	local row = Make.new("Frame", {
		Name = "Menu",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, MARGIN + 50),
		Size = UDim2.fromOffset(columns().bar, Theme.tap(38)),
		Parent = parent,
	}, {
		Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }),
	})
	local order = 0
	local function add(name: string, text: string, width: number, style: string?, act: () -> ())
		order += 1
		Make.button(text, style, act, {
			Name = name,
			Size = UDim2.new(width, -5, 1, 0),
			TextSize = Theme.small,
			LayoutOrder = order,
			Parent = row,
		})
	end
	local names: { Panel } = { "talk", "notes", "answers" }
	for _, name in names do
		local open = view.panel == name
		add(name, Locale.get(name), 0.17, if open then "primary" else nil, function()
			actions.openPanel(if open then nil else name)
		end)
	end
	local finishing, leaving = view.confirming == "finish", view.confirming == "leave"
	add("Language", "ID/EN", 0.11, nil, actions.toggleLanguage)
	local leave = Locale.get(if leaving then "confirmLeave" else "leave")
	add("Leave", leave, 0.18, if leaving then "danger" else nil, actions.leave)
	local finish = Locale.get(if finishing then "confirmFinish" else "finishStation")
	add("Finish", finish, 0.2, "primary", actions.finish)
end

local function talkPanel(scroll: Instance, view: View, actions: Actions)
	Make.text(Locale.pick(view.start.intro), {
		TextSize = Theme.small,
		TextColor3 = Theme.muted,
		LayoutOrder = 0,
		Parent = scroll,
	})
	local present: { [string]: boolean } = {}
	for _, line in view.start.dialogue do
		present[line.topic] = true
	end
	local grid = Make.stack({ Name = "Topics", LayoutOrder = 1, Parent = scroll }, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(if Theme.compact then 1 / 2 else 1 / 3, -4, 0, Theme.tap(34)),
			CellPadding = UDim2.fromOffset(6, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for index, topic in TOPICS do
		if present[topic] then
			Make.button(
				Locale.get("topic_" .. topic),
				if view.topic == topic then "primary" else nil,
				function()
					actions.setTopic(topic)
				end,
				{ Name = "topic_" .. topic, TextSize = 14, LayoutOrder = index, Parent = grid }
			)
		end
	end
	for index, line in view.start.dialogue do
		if line.topic ~= view.topic then
			continue
		end
		local spoken = view.spoken[line.id] == true
		local text = Locale.pick(line.text)
		if line.to then
			text = `[{Locale.get("toExaminer")}] {text}`
		end
		local button = Make.button(text, nil, function()
			actions.say(line.id)
		end, {
			Name = line.id,
			LayoutOrder = index + 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextSize = Theme.small,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = if spoken then Theme.raised else Theme.surface,
			TextColor3 = if spoken then Theme.muted else Theme.ink,
			Parent = scroll,
		})
		Make.padding(12, 9).Parent = button
	end
end

local function notesPanel(scroll: Instance, view: View)
	if view.display then
		Make.text(Locale.pick(view.display), { Font = Theme.bold, LayoutOrder = 0, Parent = scroll })
	end
	if #view.notes == 0 then
		Make.text(Locale.get("noReadings"), { TextColor3 = Theme.muted, LayoutOrder = 1, Parent = scroll })
	end
	for index, note in view.notes do
		local reading = note.reading
		local isWrong = note.status == "wrong"
		Make.stack({
			LayoutOrder = index,
			BackgroundTransparency = 0,
			BackgroundColor3 = if isWrong then Theme.badSoft else Theme.raised,
			Parent = scroll,
		}, {
			Make.corner(6),
			Make.padding(10, 6),
			Make.list({ Padding = UDim.new(0, 2) }),
			Make.text(Locale.pick(note.label), {
				TextSize = 14,
				TextColor3 = Theme.muted,
				LayoutOrder = 1,
			}),
			Make.text(
				if reading
					then `{Locale.number(reading.value, 1)} {reading.unit}`
					else (if note.text then Locale.pick(note.text) else ""),
				{
					TextSize = if reading then Theme.body else Theme.small,
					Font = if reading then Theme.bold else Theme.regular,
					TextColor3 = if isWrong then Theme.badText else Theme.ink,
					LayoutOrder = 2,
				}
			),
		})
	end
end

local ANSWER_NOTES: { [string]: { key: string, color: Color3 } } = {
	correct = { key = "statusCorrect", color = Theme.goodText },
	wrong = { key = "rowIncorrect", color = Theme.badText },
	noted = { key = "saved", color = Theme.muted },
	notNumber = { key = "notNumber", color = Theme.badText },
}

local function numberInput(input: Types.AnswerInput, view: View, actions: Actions): any
	local box = Make.new("TextBox", {
		Name = "Input",
		BackgroundColor3 = Theme.raised,
		Size = UDim2.new(1, -92, 1, 0),
		Font = Theme.regular,
		TextSize = Theme.body,
		TextColor3 = Theme.ink,
		Text = view.drafts[input.field] or "",
		PlaceholderText = "0",
		PlaceholderColor3 = Theme.muted,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, { Make.corner(), Make.stroke(), Make.padding(10, 0) })
	local function submit()
		actions.draft(input.field, box.Text)
		-- Both 21,9 and 21.9 are accepted.
		local value = tonumber((string.gsub(box.Text, ",", ".")))
		actions.answer(input.field, value or "")
	end
	box:GetPropertyChangedSignal("Text"):Connect(function()
		actions.draft(input.field, box.Text)
	end)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			submit()
		end
	end)
	return Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, Theme.tap(38)),
		LayoutOrder = 2,
	}, {
		box,
		Make.button(Locale.get("save"), nil, submit, {
			Name = "Save",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, 84, 1, 0),
			TextSize = Theme.small,
		}),
	})
end

local function answersPanel(scroll: Instance, view: View, actions: Actions)
	if #view.start.answers == 0 then
		Make.text(Locale.get("noAnswers"), { TextColor3 = Theme.muted, Parent = scroll })
		return
	end
	for index, card in view.start.cards do
		Make.stack({
			LayoutOrder = index,
			BackgroundTransparency = 0,
			BackgroundColor3 = Theme.accentSoft,
			Parent = scroll,
		}, {
			Make.corner(6),
			Make.padding(10, 6),
			Make.text(Locale.pick(card), { TextSize = 14 }),
		})
	end
	for index, input in view.start.answers do
		local group = Make.stack({ Name = input.field, LayoutOrder = index + 10, Parent = scroll }, {
			Make.list({ Padding = UDim.new(0, 4) }),
			Make.text(Locale.pick(input.label) .. (if input.unit then ` ({input.unit})` else ""), {
				TextSize = Theme.small,
				Font = Theme.bold,
				LayoutOrder = 1,
			}),
		})
		local note = ANSWER_NOTES[view.answerStatus[input.field] or ""]
		if note then
			Make.text(Locale.get(note.key), {
				TextSize = Theme.small,
				TextColor3 = note.color,
				LayoutOrder = 50,
				Parent = group,
			})
		end
		if not input.options then
			numberInput(input, view, actions).Parent = group
			continue
		end
		for optionIndex, option in input.options do
			local chosen = view.drafts[input.field] == option.id
			local button = Make.button(Locale.pick(option.text), if chosen then "primary" else nil, function()
				actions.draft(input.field, option.id)
				actions.answer(input.field, option.id)
			end, {
				Name = option.id,
				Size = UDim2.new(1, 0, 0, Theme.tap(36)),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextSize = Theme.small,
				LayoutOrder = optionIndex + 1,
				Parent = group,
			})
			Make.padding(10, 6).Parent = button
		end
	end
end

local function jointPanel(scroll: Instance, view: View, actions: Actions)
	Make.text(Locale.get("joint"), { Font = Theme.bold, LayoutOrder = 0, Parent = scroll })
	for index, movement in view.start.rom[view.joint or ""] or {} do
		Make.button(Locale.pick(movement.name), nil, function()
			actions.moveJoint(movement.id)
		end, { Name = "move_" .. movement.id, LayoutOrder = index, Parent = scroll })
	end
end

local function sidePanel(parent: Instance, view: View, actions: Actions)
	if not view.panel then
		return
	end
	local panel = Make.panel({
		Name = "SidePanel",
		BackgroundTransparency = 0.04,
		AnchorPoint = Vector2.new(1, 0),
		-- Below the player list, and above the jump button on phones.
		Position = UDim2.new(UDim.new(1, -MARGIN), columns().panelTop),
		Size = UDim2.new(0, columns().right, columns().panel, 0),
		Parent = parent,
	}, { Make.padding(10) })
	local scroll = Make.scroll({ Name = "PanelScroll", Size = UDim2.fromScale(1, 1) })
	if view.panel == "talk" then
		talkPanel(scroll, view, actions)
	elseif view.panel == "notes" then
		notesPanel(scroll, view)
	elseif view.panel == "answers" then
		answersPanel(scroll, view, actions)
	else
		jointPanel(scroll, view, actions)
	end
	scroll.Parent = panel
	restoreScroll(view, `{view.panel} {view.topic}`, scroll)
end

-- The tools that can be used now, in the order of their number keys.
function Hud.tools(view: View): { Types.Tool }
	local list = {}
	for _, tool in view.start.tools do
		if tool.hands or view.held[tool.id] then
			table.insert(list, tool)
		end
	end
	return list
end

local function hotbar(parent: Instance, view: View, actions: Actions)
	local tools = Hud.tools(view)
	local missing = false
	for _, tool in view.start.tools do
		missing = missing or not (tool.hands or view.held[tool.id])
	end
	local perRow = columns().tools
	local bar = Make.new("Frame", {
		Name = "Hotbar",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -MARGIN),
		Size = UDim2.fromOffset(perRow * (TOOL_WIDTH + 8), 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		Make.list({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 6),
		}),
	})
	if missing then
		Make.text(
			Locale.get("findTools"),
			single({
				Name = "FindTools",
				BackgroundTransparency = 0.1,
				BackgroundColor3 = Theme.surface,
				TextSize = Theme.small,
				TextColor3 = Theme.warnText,
				Font = Theme.medium,
				Size = UDim2.fromOffset(270, 26),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				LayoutOrder = 0,
				Parent = bar,
			})
		)
	end
	local row: any = nil
	local count = 0
	local function add(text: string, name: string, style: string?, act: () -> ())
		if count % perRow == 0 then
			row = Make.new("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, Theme.tap(46)),
				LayoutOrder = count + 1,
				Parent = bar,
			}, {
				Make.list({
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 6),
				}),
			})
		end
		count += 1
		Make.button(text, style, act, {
			Name = name,
			Size = UDim2.fromOffset(TOOL_WIDTH, Theme.tap(46)),
			TextSize = 14,
			LayoutOrder = count,
			Parent = row,
		})
	end
	for index, tool in tools do
		local key = if index <= 9 then `{index} ` else ""
		add(
			key .. Locale.pick(tool.name),
			tool.id,
			if view.tool == tool.id then "primary" else nil,
			function()
				actions.pickTool(tool)
			end
		)
	end
	for _, item in view.worn do
		local name = view.start.items[item]
		add(Locale.get("takeOff", if name then Locale.pick(name) else item), "Off_" .. item, nil, function()
			actions.takeOff(item)
		end)
	end
end

local TONES: { [string]: Color3 } =
	{ good = Theme.goodText, warn = Theme.warnText, bad = Theme.badText, info = Theme.ink }

function Hud.toast(parent: Instance, text: string, tone: string, top: number)
	Make.panel({
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, top),
		Size = UDim2.fromOffset(columns().toast, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 0.04,
		Parent = parent,
	}, {
		Make.padding(14, 8),
		Make.text(text, {
			TextSize = Theme.small,
			Font = Theme.medium,
			TextColor3 = TONES[tone] or Theme.ink,
			TextXAlignment = Enum.TextXAlignment.Center,
		}),
	})
end

-- Returns the timer label, which Main updates every moment.
function Hud.render(parent: Instance, view: View, actions: Actions): any
	local timer = topBar(parent, view)
	checklistPanel(parent, view, actions)
	menuRow(parent, view, actions)
	sidePanel(parent, view, actions)
	hotbar(parent, view, actions)
	if view.toast then
		Hud.toast(parent, view.toast.text(), view.toast.tone, MARGIN + 56 + Theme.tap(38))
	end
	return timer
end

return Hud
