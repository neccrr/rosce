--!strict
-- The station screen: top bar, checklist, tools, and the talk, readings and
-- worksheet tabs. It draws `View` and never changes it; every input goes to Actions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Locale = require(Client.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.Theme)
local Types = require(ReplicatedStorage.Shared.Types)

export type Tab = "talk" | "readings" | "worksheet"

export type View = {
	start: Types.StationStart,
	tab: Tab,
	tool: string?,
	closeUp: boolean,
	ticks: number,
	progress: { [string]: number },
	display: Types.Text?,
	readings: { { reading: Types.Reading, status: string } },
	spoken: { [string]: boolean },
	drafts: { [string]: string },
	answerStatus: { [string]: string },
	toast: { text: () -> string, tone: string }?,
	confirming: string?, -- "finish" | "leave"
	scroll: { [string]: Vector2 },
	shownStep: string?, -- the step the checklist last scrolled to
}

export type Actions = {
	setTab: (tab: Tab) -> (),
	pickTool: (tool: Types.Tool) -> (),
	setCloseUp: (closeUp: boolean) -> (),
	say: (choice: string) -> (),
	draft: (field: string, text: string) -> (),
	answer: (field: string, value: string | number) -> (),
	finish: () -> (),
	leave: () -> (),
	toggleLanguage: () -> (),
}

local LEFT_WIDTH = 290
local RIGHT_WIDTH = 330
local TOP = 76
local MARGIN = 10

local Hud = {}

-- Keeps the scroll position when the panel is drawn again. `reveal` is a row to
-- bring into view instead. Both wait one frame, until the content has its size.
local function restoreScroll(view: View, name: string, scroll: any, reveal: any)
	task.spawn(function()
		RunService.RenderStepped:Wait()
		if not scroll.Parent then
			return
		end
		if reveal then
			local offset = reveal.AbsolutePosition.Y - scroll.AbsolutePosition.Y
			scroll.CanvasPosition = Vector2.new(0, math.max(0, offset - scroll.AbsoluteSize.Y / 3))
		elseif view.scroll[name] then
			scroll.CanvasPosition = view.scroll[name]
		end
		view.scroll[name] = scroll.CanvasPosition
		scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			view.scroll[name] = scroll.CanvasPosition
		end)
	end)
end

local function topBar(parent: Instance, view: View, actions: Actions): any
	local start = view.start
	local patient = start.patient
	local bar = Make.panel({
		Name = "TopBar",
		Position = UDim2.fromOffset(MARGIN, MARGIN),
		Size = UDim2.new(1, -2 * MARGIN, 0, TOP - 2 * MARGIN + 2),
		Parent = parent,
	}, { Make.padding(14, 6) })

	local mode = Locale.get(if start.mode == "Exam" then "exam" else "practice")
	local position = if start.total > 1
		then ` · {Locale.get("stationCount", start.position, start.total)}`
		else ""
	Make.text(`{Locale.pick(start.title)} · {mode}{position}`, {
		Font = Theme.bold,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AutomaticSize = Enum.AutomaticSize.None,
		Size = UDim2.new(0.42, 0, 0, 22),
		Parent = bar,
	})
	Make.text(Locale.get("patientLine", patient.name, patient.age, Locale.get("sex" .. patient.sex)), {
		TextSize = Theme.small,
		TextColor3 = Theme.muted,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(0.42, 0, 0, 20),
		Parent = bar,
	})

	local timer = Make.text(Locale.get("noTimer"), {
		Name = "Timer",
		Font = Theme.bold,
		TextSize = if start.endsAt then 26 else Theme.small,
		TextColor3 = if start.endsAt then Theme.ink else Theme.muted,
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromScale(0.42, 0),
		Size = UDim2.new(0.13, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = bar,
	})
	Make.text(Locale.get("ticks", view.ticks), {
		TextSize = Theme.small,
		AutomaticSize = Enum.AutomaticSize.None,
		Position = UDim2.fromScale(0.55, 0),
		Size = UDim2.new(0.15, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = bar,
	})

	local finishing = view.confirming == "finish"
	local leaving = view.confirming == "leave"
	Make.new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.3, 0, 1, 0),
		Parent = bar,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		Make.button("ID/EN", nil, actions.toggleLanguage, {
			Name = "Language",
			Size = UDim2.new(0.22, -8, 1, 0),
			TextSize = Theme.small,
			LayoutOrder = 1,
		}),
		Make.button(
			Locale.get(if leaving then "confirmLeave" else "leave"),
			if leaving then "danger" else nil,
			actions.leave,
			{ Name = "Leave", Size = UDim2.new(0.36, -8, 1, 0), LayoutOrder = 2 }
		),
		Make.button(
			Locale.get(if finishing then "confirmFinish" else "finishStation"),
			"primary",
			actions.finish,
			{
				Name = "Finish",
				Size = UDim2.new(0.42, 0, 1, 0),
				LayoutOrder = 3,
			}
		),
	})
	return timer
end

local function checklistPanel(parent: Instance, view: View)
	local steps = view.start.steps
	if not steps then
		return
	end
	local panel = Make.panel({
		Name = "ChecklistPanel",
		Position = UDim2.fromOffset(MARGIN, TOP),
		Size = UDim2.new(0, LEFT_WIDTH, 1, -TOP - MARGIN),
		Parent = parent,
	}, { Make.padding(12) })

	local scroll = Make.scroll({ Name = "ChecklistScroll", Size = UDim2.fromScale(1, 1) })
	local current: Types.Step? = nil
	local currentRow: any = nil
	for index, step in steps do
		local count = view.progress[step.id] or 0
		local times = step.times or 1
		local complete = count >= times
		if not complete and not current then
			current = step
		end
		local isCurrent = current == step
		local label = Locale.pick(step.text)
		if times > 1 and count > 0 and not complete then
			label ..= ` ({count}/{times})`
		end
		local row = Make.stack({
			LayoutOrder = index + 10,
			BackgroundTransparency = if isCurrent then 0 else 1,
			BackgroundColor3 = Theme.accentSoft,
			Parent = scroll,
		}, {
			Make.corner(6),
			Make.padding(6, 5),
			Make.new("Frame", {
				Size = UDim2.fromOffset(18, 18),
				Position = UDim2.fromOffset(0, 1),
				BackgroundColor3 = if complete then Theme.good else Theme.surface,
			}, {
				Make.corner(4),
				Make.stroke(if complete then Theme.good else Theme.muted),
				if complete
					then Make.text("✓", {
						Size = UDim2.fromScale(1, 1),
						AutomaticSize = Enum.AutomaticSize.None,
						Font = Theme.bold,
						TextSize = 15,
						TextColor3 = Theme.onAccent,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextYAlignment = Enum.TextYAlignment.Center,
					})
					else false,
			}),
			Make.stack({ Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -26, 0, 0) }, {
				Make.list({ Padding = UDim.new(0, 1) }),
				Make.text(label, {
					TextSize = Theme.small,
					Font = if isCurrent then Theme.bold else Theme.regular,
					TextColor3 = if complete then Theme.muted else Theme.ink,
					LayoutOrder = 1,
				}),
				if step.critical
					then Make.text(Locale.get("critical"), {
						TextSize = 13,
						Font = Theme.bold,
						TextColor3 = Theme.bad,
						LayoutOrder = 2,
					})
					else false,
				if isCurrent and step.hint
					then Make.text(`{Locale.get("nextHint")}: {Locale.pick(step.hint)}`, {
						Name = "Hint",
						TextSize = Theme.small,
						TextColor3 = Theme.accent,
						LayoutOrder = 3,
					})
					else false,
			}),
		})
		if isCurrent then
			currentRow = row
		end
	end
	Make.text(Locale.get("checklist"), {
		Font = Theme.bold,
		TextSize = Theme.heading,
		LayoutOrder = 1,
		Parent = scroll,
	})
	scroll.Parent = panel
	-- Follow the next step, but leave the player's own scrolling alone otherwise.
	local currentId = if current then current.id else nil
	local moved = currentId ~= view.shownStep
	view.shownStep = currentId
	restoreScroll(view, "checklist", scroll, if moved then currentRow else nil)
end

local function talkTab(scroll: Instance, view: View, actions: Actions)
	Make.text(Locale.pick(view.start.intro), { TextColor3 = Theme.muted, LayoutOrder = 0, Parent = scroll })
	for index, line in view.start.dialogue do
		local spoken = view.spoken[line.id] == true
		Make.button(Locale.pick(line.text), nil, function()
			actions.say(line.id)
		end, {
			Name = line.id,
			LayoutOrder = index,
			AutomaticSize = Enum.AutomaticSize.Y,
			TextSize = Theme.small,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = if spoken then Theme.raised else Theme.surface,
			TextColor3 = if spoken then Theme.muted else Theme.ink,
			Parent = scroll,
		})
		Make.padding(12, 9).Parent = scroll:FindFirstChild(line.id)
	end
end

local function readingsTab(scroll: Instance, view: View)
	if view.display then
		Make.text(Locale.pick(view.display), { Font = Theme.bold, LayoutOrder = 0, Parent = scroll })
	end
	if #view.readings == 0 then
		Make.text(Locale.get("noReadings"), { TextColor3 = Theme.muted, LayoutOrder = 1, Parent = scroll })
	end
	for index, entry in view.readings do
		local reading = entry.reading
		local isWrong = entry.status == "wrong"
		Make.stack({
			LayoutOrder = index,
			BackgroundTransparency = 0,
			BackgroundColor3 = if isWrong then Theme.badSoft else Theme.raised,
			Parent = scroll,
		}, {
			Make.corner(6),
			Make.padding(10, 7),
			Make.text(Locale.pick(reading.label), { TextSize = Theme.small, Size = UDim2.new(1, -96, 0, 0) }),
			Make.text(`{Locale.number(reading.value, 1)} {reading.unit}`, {
				Font = Theme.bold,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(92, 20),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = if isWrong then Theme.bad else Theme.ink,
			}),
		})
	end
end

local function worksheetTab(scroll: Instance, view: View, actions: Actions)
	for index, input in view.start.answers do
		local status = view.answerStatus[input.field]
		local label = Locale.pick(input.label) .. (if input.unit then ` ({input.unit})` else "")
		local note, noteColor = "", Theme.muted
		if status == "correct" then
			note, noteColor = Locale.get("statusCorrect"), Theme.good
		elseif status == "wrong" then
			note, noteColor = Locale.get("rowIncorrect"), Theme.bad
		elseif status == "noted" then
			note, noteColor = Locale.get("saved"), Theme.muted
		elseif status == "notNumber" then
			note, noteColor = Locale.get("notNumber"), Theme.bad
		end
		local group = Make.stack({ Name = input.field, LayoutOrder = index, Parent = scroll }, {
			Make.list({ Padding = UDim.new(0, 4) }),
			Make.text(label, { TextSize = Theme.small, Font = Theme.medium, LayoutOrder = 1 }),
			if note ~= ""
				then Make.text(note, { TextSize = Theme.small, TextColor3 = noteColor, LayoutOrder = 50 })
				else false,
		})

		if input.kind == "choice" then
			for optionIndex, option in input.options or {} do
				local chosen = view.drafts[input.field] == option.id
				Make.button(Locale.pick(option.text), if chosen then "primary" else nil, function()
					actions.draft(input.field, option.id)
					actions.answer(input.field, option.id)
				end, {
					Name = option.id,
					Size = UDim2.new(1, 0, 0, 36),
					TextSize = Theme.small,
					LayoutOrder = optionIndex + 1,
					Parent = group,
				})
			end
			continue
		end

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
		Make.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 40),
			LayoutOrder = 2,
			Parent = group,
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
end

local function sidePanel(parent: Instance, view: View, actions: Actions)
	local panel = Make.panel({
		Name = "SidePanel",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -MARGIN, 0, TOP),
		Size = UDim2.new(0, RIGHT_WIDTH, 1, -TOP - MARGIN),
		Parent = parent,
	}, { Make.padding(12) })

	local tabs = Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 40),
		Parent = panel,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }) })
	for index, tab in { "talk", "readings", "worksheet" } do
		Make.button(Locale.get(tab), if view.tab == tab then "primary" else nil, function()
			actions.setTab(tab :: Tab)
		end, {
			Name = tab,
			Size = UDim2.new(1 / 3, -4, 1, 0),
			TextSize = Theme.small,
			LayoutOrder = index,
			Parent = tabs,
		})
	end

	local scroll = Make.scroll({
		Name = "TabScroll",
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 1, -52),
	})
	if view.tab == "talk" then
		talkTab(scroll, view, actions)
	elseif view.tab == "readings" then
		readingsTab(scroll, view)
	else
		worksheetTab(scroll, view, actions)
	end
	scroll.Parent = panel
	restoreScroll(view, view.tab, scroll, nil)
end

local function toolBar(parent: Instance, view: View, actions: Actions)
	local left = if view.start.steps then LEFT_WIDTH + 2 * MARGIN else MARGIN
	local area = Make.new("Frame", {
		Name = "ToolArea",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, left, 1, -MARGIN),
		Size = UDim2.new(1, -left - RIGHT_WIDTH - 2 * MARGIN, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = parent,
	}, { Make.list({ HorizontalAlignment = Enum.HorizontalAlignment.Center }) })

	local toast = view.toast
	if toast then
		local color = if toast.tone == "good"
			then Theme.good
			elseif toast.tone == "warn" then Theme.warn
			elseif toast.tone == "bad" then Theme.bad
			else Theme.ink
		Make.stack({
			Name = "Toast",
			BackgroundTransparency = 0,
			BackgroundColor3 = Theme.surface,
			LayoutOrder = 1,
			Parent = area,
		}, {
			Make.corner(),
			Make.stroke(color),
			Make.padding(14, 9),
			Make.text(toast.text(), {
				Font = Theme.medium,
				TextColor3 = color,
				TextXAlignment = Enum.TextXAlignment.Center,
			}),
		})
	end

	local views = Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 36),
		LayoutOrder = 2,
		Parent = area,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	})
	for index, key in { "viewWhole", "viewTorso" } do
		local closeUp = key == "viewTorso"
		Make.button(Locale.get(key), if view.closeUp == closeUp then "primary" else nil, function()
			actions.setCloseUp(closeUp)
		end, {
			Name = key,
			Size = UDim2.fromOffset(130, 36),
			TextSize = Theme.small,
			LayoutOrder = index,
			Parent = views,
		})
	end

	local tools = Make.panel({
		Name = "Tools",
		Size = UDim2.new(1, 0, 0, 64),
		LayoutOrder = 3,
		Parent = area,
	}, {
		Make.padding(8),
		Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }),
	})
	local count = #view.start.tools
	for index, tool in view.start.tools do
		Make.button(Locale.pick(tool.name), if view.tool == tool.id then "primary" else nil, function()
			actions.pickTool(tool)
		end, {
			Name = tool.id,
			Size = UDim2.new(1 / count, -6 * (count - 1) / count, 1, 0),
			TextSize = Theme.small,
			LayoutOrder = index,
			Parent = tools,
		})
	end
end

-- Returns the timer label, which the caller updates every second.
function Hud.render(parent: Instance, view: View, actions: Actions): any
	local timer = topBar(parent, view, actions)
	checklistPanel(parent, view)
	sidePanel(parent, view, actions)
	toolBar(parent, view, actions)
	return timer
end

return Hud
