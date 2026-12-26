--!strict
-- The clinical tablet: a patient header that stays in place, and three tabs for the
-- history, the tests and the treatment. Also the window for protective equipment.
-- Both draw the server's snapshot plus the choices in `Draft`, and send every input to
-- Actions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Dosing = require(Shared.Clinic.Dosing)
local EkgView = require(script.Parent.EkgView)
local GraphicsController = require(Client.Controllers.GraphicsController)
local GearView = require(script.Parent.GearView)
local Icons = require(Shared.UI.Icons)
local Locale = require(Client.Controllers.Locale)
local Looks = require(Shared.Body.Looks)
local Make = require(script.Parent.Make)
local Rig = require(Shared.Body.Rig)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Theme = require(script.Parent.UITheme)
local Types = require(Shared.Types)
local XrayView = require(script.Parent.XrayView)

export type Tab = "profile" | "orders" | "treatment"

-- What the player has chosen but not confirmed yet.
export type Draft = {
	tab: Tab,
	lightbox: string?, -- the test whose picture fills the page
	filter: string?, -- a department, or "All"
	search: string,
	diagnosis: string?,
	therapy: string?,
	formula: string?,
	tablets: number?,
	dose: number?,
	steps: { string },
	-- What was drawn last, so that only a change moves.
	shownTab: Tab?,
	shownPlan: string?,
	hasVitals: boolean?,
}

export type Actions = {
	close: () -> (),
	change: (key: string, value: any) -> (), -- a field of the draft
	remember: (key: string, value: any) -> (), -- the same, without drawing again
	ask: (question: string) -> (),
	order: (order: string) -> (),
	treat: () -> (),
	wash: () -> (),
	equip: (item: string) -> (),
	remove: (item: string) -> (),
}

local TABS: { { id: Tab, icon: string } } = {
	{ id = "profile", icon = "message" },
	{ id = "orders", icon = "chart" },
	{ id = "treatment", icon = "pill" },
}
local SIZE = Vector2.new(1010, 690)
local UNDERLINE = 4
local VITALS_WIDTH = 428
local EVERY = "All"

local TabletUI = {}

function TabletUI.newDraft(): Draft
	return { tab = "profile", search = "", steps = {} }
end

local function headerHeight(): number
	return if Theme.compact then 58 else 76
end

local function entryOf(list: { any }, id: string?): any
	for _, item in list do
		if item.id == id then
			return item
		end
	end
	return nil
end

local function grid(columns: number, height: number, props: { [string]: any }): any
	return Make.stack(props, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(1 / columns, -Theme.gap, 0, height),
			CellPadding = UDim2.fromOffset(Theme.gap, Theme.gap),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
end

local function heading(text: string, order: number): any
	return Make.text(text, { Font = Theme.bold, TextSize = Theme.heading, LayoutOrder = order })
end

local function note(text: string, order: number, color: Color3?): any
	return Make.text(text, {
		TextSize = Theme.small,
		TextColor3 = color or Theme.muted,
		LayoutOrder = order,
	})
end

local function card(props: { [string]: any }, children: { any }): any
	local settings: { [string]: any } = { BackgroundTransparency = 0, BackgroundColor3 = Theme.raised }
	for name, value in props do
		settings[name] = value
	end
	local frame = Make.stack(settings, children)
	Theme.corner(frame)
	Make.padding(14, 10).Parent = frame
	Make.list({ Padding = UDim.new(0, 4) }).Parent = frame
	return frame
end

-- An icon and a sentence in the middle of an empty list, so that no area is left blank.
local function empty(parent: Instance, icon: string, text: string, order: number)
	Make.new("Frame", {
		Name = "Empty",
		BackgroundColor3 = Theme.raised,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 170),
		Parent = parent,
	}, {
		Make.corner(),
		Make.padding(24, 30),
		Make.list({
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 12),
		}),
		Icons.new(icon, 40, Theme.muted, { LayoutOrder = 1 }),
		Make.text(text, {
			TextColor3 = Theme.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = 2,
		}),
	})
end

-- The pinned header -----------------------------------------------------------

local function portrait(parent: Instance, patient: any)
	local side = headerHeight()
	local view = Make.new("ViewportFrame", {
		Name = "Portrait",
		BackgroundColor3 = Theme.skySoft,
		Size = UDim2.fromOffset(side, side),
		Ambient = Color3.fromRGB(200, 205, 210),
		LightColor = Color3.new(1, 1, 1),
		Parent = parent,
	}, { Make.corner() })
	local look = Looks.of(patient)
	Rig.build("Patient", look).Parent = view
	local head = Vector3.new(0, Rig.headHeight * look.scale, 0)
	local camera = Make.new("Camera", {
		CFrame = CFrame.lookAt(head + Vector3.new(0.8, 0.1, -2.7) * look.scale, head),
		FieldOfView = 45,
		Parent = view,
	})
	view.CurrentCamera = camera
	-- The patient breathes: the camera sinks and rises a little.
	if not GraphicsController.isSaver() then
		Theme.loop(camera, Theme.motion.breathe, { CFrame = camera.CFrame * CFrame.new(0.03, 0.06, 0) })
	end
end

type Vital = { key: string, value: (any) -> string }

local VITALS: { Vital } = {
	{
		key = "pressure",
		value = function(readings)
			return `{readings.systolic}/{readings.diastolic}`
		end,
	},
	{
		key = "pulse",
		value = function(readings)
			return `{readings.pulse}`
		end,
	},
	{
		key = "breaths",
		value = function(readings)
			return `{readings.breaths}`
		end,
	},
	{
		key = "temperature",
		value = function(readings)
			return Locale.number(readings.temperature, 1)
		end,
	},
	{
		key = "oxygen",
		value = function(readings)
			return `{readings.oxygen}%`
		end,
	},
	{
		key = "weight",
		value = function(readings)
			return `{readings.weight} kg`
		end,
	},
}
local VITAL_WIDTHS = { 80, 60, 60, 60, 62, 66 }

local function vitalsStrip(parent: Instance, snapshot: ShiftMachine.Snapshot, draft: Draft)
	local vitals = snapshot.orders.Vitals
	local readings = if vitals then vitals.readings else nil
	local strip = Make.new("Frame", {
		Name = "Vitals",
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -Theme.touch - 12, 0, 0),
		Size = UDim2.new(0, VITALS_WIDTH, 1, -(if Theme.compact then 22 else 28)),
		Parent = parent,
	}, {
		Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }),
	})
	for index, vital in VITALS do
		Make.new("Frame", {
			Name = "vital_" .. vital.key,
			BackgroundColor3 = if readings then Theme.skySoft else Theme.raised,
			LayoutOrder = index,
			Size = UDim2.new(0, VITAL_WIDTHS[index], 1, 0),
			Parent = strip,
		}, {
			Make.corner(),
			Make.padding(0, if Theme.compact then 1 else 5),
			Make.text(Locale.get("vital_" .. vital.key), {
				TextSize = 13,
				TextColor3 = Theme.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
			}),
			Make.text(if readings then vital.value(readings) else "--", {
				Name = "Value",
				Font = Theme.bold,
				TextColor3 = if readings then Theme.ink else Theme.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 16),
			}),
		})
	end
	if readings and not draft.hasVitals then
		draft.hasVitals = true
		Theme.stagger(strip)
	end
end

local function header(window: Instance, snapshot: ShiftMachine.Snapshot, draft: Draft)
	local patient = snapshot.patient :: any
	local bar = Make.new("Frame", {
		Name = "PatientHeader",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, headerHeight()),
		Parent = window,
	})
	local left = headerHeight() + 14
	local right = Theme.touch + 12
	portrait(bar, patient)
	local facts = Make.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(left, 0),
		Size = UDim2.new(1, -(left + right + VITALS_WIDTH + 14), 1, 0),
		Parent = bar,
	}, {
		Make.list({
			Padding = UDim.new(0, if Theme.compact then 0 else 3),
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
	})
	local function line(name: string, text: string, order: number, props: { [string]: any })
		local label = Make.text(text, {
			Name = name,
			LayoutOrder = order,
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = facts,
		})
		for key, value in props do
			label[key] = value
		end
	end
	line("PatientName", patient.name, 1, { Font = Theme.bold, TextSize = if Theme.compact then 19 else 24 })
	line("Complaint", Locale.pick(patient.complaint), 2, { Font = Theme.medium, TextSize = Theme.small })
	local department = entryOf(Choices.departments, patient.department)
	line(
		"Person",
		`{Locale.get("ageSex", patient.age, Locale.get("sex" .. patient.sex))} · {Locale.pick(
			department.short
		)}`,
		3,
		{ TextSize = Theme.small, TextColor3 = Theme.muted }
	)
	vitalsStrip(bar, snapshot, draft)

	-- Protective equipment is a safety rule, not a test, so it stands on its own.
	local danger = patient.airborne
	local color = if danger then Theme.badText else Theme.goodText
	local safety = Make.new("Frame", {
		Name = "Safety",
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = if danger then Theme.badSoft else Theme.goodSoft,
		Position = UDim2.new(1, -right, 1, 0),
		Size = UDim2.fromOffset(VITALS_WIDTH, if Theme.compact then 19 else 22),
		Parent = bar,
	}, { Make.corner(Theme.pill) })
	Make.tagged(
		if danger then "shieldAlert" else "shieldCheck",
		Locale.get(if danger then "gearNeeded" else "gearNotNeeded"),
		color,
		14,
		{ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Parent = safety }
	)
end

-- Tab 1 ----------------------------------------------------------------------

local function profileTab(page: Instance, snapshot: ShiftMachine.Snapshot, actions: Actions)
	local patient = snapshot.patient :: any
	local department = entryOf(Choices.departments, patient.department)
	local answers = snapshot.answers
	local left = Make.scroll({
		Name = "Questions",
		Size = UDim2.new(0.46, -6, 1, 0),
		Parent = page,
	}, { heading(Locale.get("askPatient"), 1) })
	local right = Make.scroll({
		Name = "Answers",
		Position = UDim2.new(0.46, 6, 0, 0),
		Size = UDim2.new(0.54, -6, 1, 0),
		Parent = page,
	}, { heading(Locale.get("patientAnswers"), 1) })
	local count = 0
	for index, id in department.questions do
		local text = Locale.pick(Choices.questions[id])
		local answer = answers[id]
		if not answer then
			Make.choice("message", text, false, function()
				actions.ask(id)
			end, {
				Name = "ask_" .. id,
				LayoutOrder = 1 + index,
				Size = UDim2.new(1, 0, 0, Theme.tap(42)),
				Parent = left,
			})
		else
			count += 1
			card({ LayoutOrder = 1 + index, BackgroundColor3 = Theme.skySoft, Parent = right }, {
				Make.text(text, { TextSize = Theme.small, TextColor3 = Theme.muted, LayoutOrder = 1 }),
				Make.text(`“{Locale.pick(answer)}”`, { Font = Theme.medium, LayoutOrder = 2 }),
			})
		end
	end
	if count == 0 then
		empty(right, "message", Locale.get("noneAsked", ClinicConfig.minQuestions), 2)
	elseif count == #department.questions then
		note(Locale.get("allAsked"), 2).Parent = left
	end
end

-- Tab 2 ----------------------------------------------------------------------

local STATUS = {
	ordered = { key = "orderGo", fill = Theme.skySoft, color = Theme.skyText },
	processing = { key = "orderWait", fill = Theme.warnSoft, color = Theme.warnText },
	done = { key = "orderDone", fill = Theme.goodSoft, color = Theme.goodText },
}

local function roomName(id: string): string
	return Locale.pick(entryOf(Choices.rooms, id).name)
end

local function testCard(order: Choices.Order, status: string?, index: number, actions: Actions): any
	local look = if status then (STATUS :: any)[status] else nil
	local frame = Make.new("Frame", {
		Name = "card_" .. order.id,
		BackgroundColor3 = Theme.surface,
		LayoutOrder = index,
	}, {
		Make.corner(),
		Make.stroke(if look then look.color else nil),
		Make.padding(12, 9),
		Icons.new(order.icon, 26, if look then look.color else Theme.accent, {}),
		Make.text(Locale.pick(order.name), {
			Font = Theme.bold,
			TextSize = Theme.small,
			Position = UDim2.fromOffset(36, 0),
			Size = UDim2.new(1, -36, 0, 0),
		}),
	})
	if status ~= "ordered" then
		Make.text(Locale.pick(order.info), {
			TextSize = 14,
			TextColor3 = Theme.muted,
			Position = UDim2.fromOffset(0, 36),
			Parent = frame,
		})
	end
	if status == nil or status == "ordered" then
		Make.button(
			Locale.get(if status then "cancelOrder" else "placeOrder"),
			if status then nil else "primary",
			function()
				actions.order(order.id)
			end,
			{
				Name = "order_" .. order.id,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, Theme.tap(36)),
				TextSize = Theme.small,
				Parent = frame,
			}
		)
	end
	if look then
		Make.pill(Locale.get(look.key), look.fill, look.color, {
			Name = "Status",
			AnchorPoint = if status == "ordered" then Vector2.new(0, 0) else Vector2.new(0, 1),
			Position = if status == "ordered" then UDim2.fromOffset(36, 21) else UDim2.fromScale(0, 1),
			Size = UDim2.fromOffset(0, if status == "ordered" then 20 else 26),
			Parent = frame,
		})
	end
	return frame
end

local function readingLines(readings: any): string
	local parts = {}
	for _, vital in VITALS do
		table.insert(parts, `{Locale.get("vital_" .. vital.key)} {vital.value(readings)}`)
	end
	return table.concat(parts, " · ")
end

-- A film or an ECG, as large as the page.
local function lightbox(page: Instance, id: string, state: any, pulse: number, actions: Actions)
	local picture = Make.new("Frame", {
		Name = "LightboxView",
		BackgroundTransparency = 1,
		Size = UDim2.new(0.68, -8, 1, 0),
		Parent = page,
	})
	if state.film then
		local film = Make.new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 1),
			Parent = picture,
		}, { Make.new("UIAspectRatioConstraint", { AspectRatio = 6 / 7 }) })
		XrayView.render(film, state.film)
	else
		EkgView.render(picture, state.rhythm, pulse)
	end
	local side = Make.stack({
		Position = UDim2.new(0.68, 8, 0, 0),
		Size = UDim2.new(0.32, -8, 0, 0),
		Parent = page,
	}, { Make.list(), heading(Locale.pick(entryOf(Choices.orders, id).name), 1) })
	Make.text(Locale.pick(state.text :: Types.Text), { LayoutOrder = 2, Parent = side })
	Make.iconButton("back", Locale.get("back"), nil, function()
		actions.change("lightbox", nil)
	end, { Name = "CloseLightbox", LayoutOrder = 3, Parent = side })
end

local function resultCard(
	order: Choices.Order,
	state: any,
	pulse: number,
	index: number,
	actions: Actions
): any
	local text = if state.text then Locale.pick(state.text) else ""
	if state.glucose then
		text = `{state.glucose} mg/dL`
	end
	local frame = card({ Name = "result_" .. order.id, LayoutOrder = index }, {
		Make.text(Locale.pick(order.name), { Font = Theme.bold, LayoutOrder = 1 }),
		if state.readings then note(readingLines(state.readings), 2, Theme.ink) else false,
		Make.text(text, { Name = "Finding", LayoutOrder = 4 }),
	})
	if state.film or state.rhythm then
		if state.rhythm then
			local strip = EkgView.strip(frame, state.rhythm, pulse, 340)
			strip.LayoutOrder = 3
		end
		Make.iconButton(
			"search",
			Locale.get(if state.film then "openFilm" else "openEcg"),
			"primary",
			function()
				actions.change("lightbox", order.id)
			end,
			{
				Name = "open_" .. order.id,
				LayoutOrder = 5,
				Size = UDim2.new(1, 0, 0, Theme.tap(40)),
				Parent = frame,
			}
		)
	end
	return frame
end

local function ordersTab(page: Instance, snapshot: ShiftMachine.Snapshot, draft: Draft, actions: Actions)
	local orders = snapshot.orders
	-- The ECG beats at the measured pulse. Without one, at an ordinary speed.
	local vitals = orders.Vitals
	local readings = if vitals then vitals.readings else nil
	local pulse = if readings then readings.pulse else 84
	local open = draft.lightbox
	if open and orders[open] and orders[open].status == "done" then
		lightbox(page, open, orders[open], pulse, actions)
		return
	end

	local left = Make.scroll({ Name = "Orders", Size = UDim2.new(0.58, -6, 1, 0), Parent = page }, {
		heading(Locale.get("chooseTests"), 1),
		note(Locale.get("chooseTestsInfo"), 2),
	})
	-- Room for the name, two lines about the test and the button.
	local cards = grid(2, 18 + 58 + Theme.tap(36), { Name = "Cards", LayoutOrder = 3, Parent = left })
	local right = Make.scroll({
		Name = "OrderResults",
		Position = UDim2.new(0.58, 6, 0, 0),
		Size = UDim2.new(0.42, -6, 1, 0),
		Parent = page,
	}, { heading(Locale.get("results"), 1) })
	local shown = 0
	for index, order in Choices.orders do
		local state = orders[order.id]
		testCard(order, if state then state.status else nil, index, actions).Parent = cards
		if not state then
			continue
		end
		shown += 1
		if state.status == "done" then
			resultCard(order, state, pulse, 1 + index, actions).Parent = right
		else
			local key = if state.status == "processing" then "labWorking" else "goTo"
			card({ LayoutOrder = 1 + index, BackgroundColor3 = Theme.warnSoft, Parent = right }, {
				Make.text(Locale.pick(order.name), { Font = Theme.bold, LayoutOrder = 1 }),
				note(Locale.get(key, roomName(state.room)), 2, Theme.ink),
			})
		end
	end
	if shown == 0 then
		empty(right, "chart", Locale.get("noResults"), 2)
	end
end

-- Tab 3 ----------------------------------------------------------------------

type Filtered = { button: any, text: string, departments: { string } }

local function contains(text: string, wanted: string): boolean
	return string.find(string.lower(text), string.lower(wanted), 1, true) ~= nil
end

-- One column of choices. `items` collects them, so that a search can hide some.
local function pickList(
	page: Instance,
	list: { any },
	field: string,
	draft: any,
	actions: Actions,
	items: { Filtered },
	props: { [string]: any }
)
	local scroll = Make.scroll(props, { heading(Locale.get(field), 0) })
	for index, item in list do
		local departments = item.departments or { item.department }
		local icon = item.icon or entryOf(Choices.departments, departments[1]).icon
		local button = Make.choice(icon, Locale.pick(item.text), draft[field] == item.id, function()
			actions.change(field, item.id)
		end, {
			Name = `{field}_{item.id}`,
			LayoutOrder = index,
			Size = UDim2.new(1, 0, 0, Theme.tap(44)),
			Parent = scroll,
		})
		table.insert(items, {
			button = button,
			-- Both languages, because medical terms are often known in only one of them.
			text = `{item.text.ID} {item.text.EN}`,
			departments = departments,
		})
	end
	scroll.Parent = page
end

local function weightLine(readings: any, order: number): any
	return Make.text(
		if readings
			then Locale.get("weightIs", Locale.number(readings.weight, 0))
			else Locale.get("weightUnknown"),
		{
			Name = "WeightLine",
			Font = Theme.bold,
			TextColor3 = if readings then Theme.ink else Theme.warnText,
			LayoutOrder = order,
		}
	)
end

local function option(text: string, chosen: boolean, onActivated: () -> (), props: { [string]: any }): any
	local button = Make.button(text, if chosen then "primary" else nil, onActivated, props)
	return button
end

-- One panel for each widget. They return true once the plan is complete.
local WIDGETS: { [string]: (any, any, any, Draft, Actions) -> boolean } = {
	-- TB tablets by weight.
	Tablets = function(parent, _, readings, draft, actions)
		weightLine(readings, 2).Parent = parent
		local formulas = grid(2, Theme.tap(42), { LayoutOrder = 3, Parent = parent })
		for index, formula in Choices.formulas do
			option(Locale.pick(formula.text), draft.formula == formula.id, function()
				actions.change("formula", formula.id)
			end, {
				Name = "formula_" .. formula.id,
				LayoutOrder = index,
				TextSize = Theme.small,
				Parent = formulas,
			})
		end
		local tablets = draft.tablets or 0
		Make.text(
			Locale.get("tabletsADay", tablets),
			{ Name = "TabletCount", LayoutOrder = 4, Parent = parent }
		)
		local row =
			grid(Dosing.maxTablets, Theme.tap(48), { Name = "Tablets", LayoutOrder = 5, Parent = parent })
		for count = 1, Dosing.maxTablets do
			option(tostring(count), count <= tablets, function()
				actions.change("tablets", count)
			end, {
				Name = `tablets_{count}`,
				LayoutOrder = count,
				TextSize = Theme.heading,
				Parent = row,
			})
		end
		return readings ~= nil and draft.formula ~= nil and draft.tablets ~= nil
	end,
	-- A fluid or a medicine by weight.
	Dose = function(parent, therapy, readings, draft, actions)
		local plan = Dosing.plans[therapy.plan]
		weightLine(readings, 2).Parent = parent
		if not readings then
			return false
		end
		note(Locale.pick(plan.guide), 3).Parent = parent
		local options = grid(2, Theme.tap(56), { LayoutOrder = 4, Parent = parent })
		for index in plan.choices do
			local amount = Dosing.amount(therapy.plan, index, readings.weight)
			option(`{amount} {Locale.pick(plan.unit)}`, draft.dose == index, function()
				actions.change("dose", index)
			end, { Name = `dose_{index}`, LayoutOrder = index, TextSize = Theme.small, Parent = options })
		end
		return draft.dose ~= nil
	end,
	-- What to do first in an emergency.
	Checklist = function(parent, _, _, draft, actions)
		note(Locale.get("checklistInfo"), 2).Parent = parent
		local steps = grid(2, Theme.tap(48), { LayoutOrder = 3, Parent = parent })
		for index, step in Choices.steps do
			local position = table.find(draft.steps, step.id)
			option(Locale.pick(step.text), position ~= nil, function()
				local chosen = table.clone(draft.steps)
				if position then
					table.remove(chosen, position)
				else
					table.insert(chosen, step.id)
				end
				actions.change("steps", chosen)
			end, { Name = "step_" .. step.id, LayoutOrder = index, TextSize = 14, Parent = steps })
		end
		return #draft.steps > 0
	end,
}

local function planDrawer(
	page: Instance,
	snapshot: ShiftMachine.Snapshot,
	draft: Draft,
	actions: Actions,
	top: number
)
	local button = Theme.tap(46)
	local drawer = Make.new("Frame", {
		Name = "Plan",
		BackgroundColor3 = Theme.raised,
		Position = UDim2.new(0.61, 6, 0, top),
		Size = UDim2.new(0.39, -6, 1, -top),
		Parent = page,
	}, { Make.corner(), Make.padding(14, 12) })
	local list = Make.scroll({
		Name = "PlanWidget",
		Size = UDim2.new(1, 0, 1, -button - 38),
		Parent = drawer,
	}, { not Theme.compact and heading(Locale.get("plan"), 1) })

	local vitals = snapshot.orders.Vitals
	local therapy = entryOf(Choices.therapies, draft.therapy)
	local complete = false
	if not therapy then
		note(Locale.get("planEmpty"), 2).Parent = list
	elseif therapy.widget then
		list.Name = "PlanWidget_" .. therapy.widget
		local readings = if vitals then vitals.readings else nil
		complete = WIDGETS[therapy.widget](list, therapy, readings, draft, actions)
	else
		complete = true
		Make.text(Locale.pick(therapy.text), { Font = Theme.bold, LayoutOrder = 2, Parent = list })
		note(Locale.get("planSimple"), 3).Parent = list
	end

	-- The fields of a new treatment spring into place.
	if draft.shownPlan ~= draft.therapy then
		draft.shownPlan = draft.therapy
		Theme.stagger(list)
	end

	local waiting = false
	for _, order in snapshot.orders do
		waiting = waiting or order.status ~= "done"
	end
	local isDoctor = snapshot.role == "Doctor"
	local ready = isDoctor and complete and draft.diagnosis ~= nil and not waiting
	Make.text(
		Locale.get(
			if not isDoctor
				then "doctorDecides"
				elseif waiting then "openTests"
				elseif ready then "readyToTreat"
				elseif draft.diagnosis and therapy then "completePlan"
				else "pickBoth"
		),
		{
			Name = "PlanStatus",
			TextSize = 14,
			TextColor3 = if waiting then Theme.warnText else Theme.muted,
			AutomaticSize = Enum.AutomaticSize.None,
			TextYAlignment = Enum.TextYAlignment.Center,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, -button - 4),
			Size = UDim2.new(1, 0, 0, 30),
			Parent = drawer,
		}
	)
	Make.iconButton(
		"check",
		Locale.get("confirmTreat"),
		if ready then "primary" else nil,
		if ready then actions.treat else nil,
		{
			Name = "Treat",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, button),
			Parent = drawer,
			TextColor3 = if ready then Theme.onAccent else Theme.muted,
		}
	)
end

local function treatmentTab(page: Instance, snapshot: ShiftMachine.Snapshot, draft: Draft, actions: Actions)
	local patient = snapshot.patient :: any
	local filter = draft.filter or patient.department
	local items: { Filtered } = {}
	local barHeight = Theme.tap(38)

	local bar = Make.new("Frame", {
		Name = "Filters",
		BackgroundTransparency = 1,
		-- On a phone the plan needs the whole height, so the row ends beside it.
		Size = UDim2.new(if Theme.compact then 0.61 else 1, 0, 0, barHeight),
		Parent = page,
	})
	local search = Make.new("TextBox", {
		Name = "Search",
		BackgroundColor3 = Theme.raised,
		ClearTextOnFocus = false,
		Font = Theme.medium,
		PlaceholderColor3 = Theme.muted,
		PlaceholderText = Locale.get("searchTreatment"),
		Size = UDim2.new(0, 222, 1, 0),
		Text = draft.search,
		TextColor3 = Theme.ink,
		TextSize = Theme.small,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = bar,
	}, {
		Make.corner(Theme.pill),
		Make.stroke(),
		Make.new("UIPadding", { PaddingLeft = UDim.new(0, 40), PaddingRight = UDim.new(0, 12) }),
	})
	Icons.new("search", 18, Theme.muted, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -27, 0.5, 0),
		Parent = search,
	})
	-- All chips share the rest of the row, so that none is cut off.
	local chips = Make.new("Frame", {
		Name = "Chips",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(230, 0),
		Size = UDim2.new(1, -224, 1, 0),
		Parent = bar,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }) })
	local share = 1 / (#Choices.departments + 1)
	local function chip(id: string, text: string, icon: string, order: number)
		local chosen = filter == id
		local button = Make.button(
			if Theme.compact then "" else text,
			if chosen then "primary" else nil,
			function()
				actions.remember("search", "")
				actions.change("filter", id)
			end,
			{
				Name = "filter_" .. id,
				LayoutOrder = order,
				Size = UDim2.new(share, -6, 1, 0),
				TextSize = 14,
				Parent = chips,
			}
		)
		if Theme.compact then
			Icons.new(icon, 22, button.TextColor3, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Parent = button,
			})
		end
	end
	chip(EVERY, Locale.get("everyDepartment"), "hospital", 0)
	for index, department in Choices.departments do
		chip(department.id, Locale.pick(department.short), department.icon, index)
	end

	local top = barHeight + 10
	pickList(page, Choices.diagnoses, "diagnosis", draft, actions, items, {
		Name = "Diagnoses",
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(0.3, -4, 1, -top),
	})
	pickList(page, Choices.therapies, "therapy", draft, actions, items, {
		Name = "Therapies",
		Position = UDim2.new(0.3, 4, 0, top),
		Size = UDim2.new(0.31, -4, 1, -top),
	})
	planDrawer(page, snapshot, draft, actions, if Theme.compact then 0 else top)

	-- Searching looks through every department. Hiding buttons instead of drawing the page
	-- again keeps the cursor in the search box.
	local function apply()
		local wanted = search.Text
		for _, item in items do
			item.button.Visible = if wanted ~= ""
				then contains(item.text, wanted)
				else filter == EVERY or table.find(item.departments, filter) ~= nil
		end
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		actions.remember("search", search.Text)
		apply()
	end)
	apply()
end

function TabletUI.render(
	parent: Instance,
	snapshot: ShiftMachine.Snapshot,
	draft: Draft,
	actions: Actions,
	animate: boolean
)
	local window = Make.window(parent, "Tablet", SIZE, animate)
	header(window, snapshot, draft)
	Make.closeButton(window, actions.close)

	local gap = if Theme.compact then 4 else 8
	local barTop = headerHeight() + gap
	local bar = Make.new("Frame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, barTop),
		Size = UDim2.new(1, 0, 0, Theme.touch),
		Parent = window,
	}, {
		Make.new("Frame", {
			Name = "Line",
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Theme.line,
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.new(1, 0, 0, 2),
		}),
	})
	local width = 1 / #TABS
	local at, from = 1, 1
	for index, tab in TABS do
		local chosen = draft.tab == tab.id
		if chosen then
			at = index
		end
		if (draft.shownTab or draft.tab) == tab.id then
			from = index
		end
		local button = Make.iconButton(tab.icon, Locale.get("tab_" .. tab.id), nil, function()
			actions.change("tab", tab.id)
		end, {
			Name = "tab_" .. tab.id,
			BackgroundTransparency = 1,
			Font = Theme.bold,
			Position = UDim2.fromScale((index - 1) * width, 0),
			Size = UDim2.fromScale(width, 1),
			TextColor3 = if chosen then Theme.accent else Theme.muted,
			Parent = bar,
		})
		button:FindFirstChildOfClass("UIStroke"):Destroy()
	end
	local underline = Make.new("Frame", {
		Name = "Underline",
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = Theme.accent,
		Position = UDim2.fromScale((from - 1) * width, 1),
		Size = UDim2.new(width, 0, 0, UNDERLINE),
		Parent = bar,
	}, { Make.corner(Theme.pill) })

	local pageTop = barTop + Theme.touch + gap + 2
	local page = Make.new("Frame", {
		Name = "Page",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, pageTop),
		Size = UDim2.new(1, 0, 1, -pageTop),
		Parent = window,
	})
	if draft.tab == "orders" then
		ordersTab(page, snapshot, draft, actions)
	elseif draft.tab == "treatment" then
		treatmentTab(page, snapshot, draft, actions)
	else
		profileTab(page, snapshot, actions)
	end

	if at ~= from then
		Theme.play(underline, Theme.motion.spring, { Position = UDim2.fromScale((at - 1) * width, 1) })
	end
	if animate or at ~= from then
		for _, list in page:GetChildren() do
			if list:IsA("ScrollingFrame") then
				Theme.stagger(list:FindFirstChild("Cards") or list, if animate then 0.1 else 0)
			end
		end
	end
	draft.shownTab = draft.tab
end

-- Protective equipment --------------------------------------------------------

-- Not in the right order, so the player has to know it.
local TILES = { "Gloves", "N95", "Wash", "FaceShield" }

local function gearName(id: string): string
	return if id == "Wash" then Locale.get("washHands") else Locale.pick((Choices.gear :: any)[id])
end

-- The equipment itself in 3D, or an icon for washing hands.
local function gearPicture(id: string, size: number, y: number, faded: boolean): any
	local props = {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, y),
		Size = UDim2.fromOffset(size, size),
	}
	if id == "Wash" then
		props.Size = UDim2.fromOffset(size * 0.6, size * 0.6)
		props.Position = UDim2.new(0.5, 0, 0, y + size * 0.2)
		return Icons.new("droplets", size * 0.6, if faded then Theme.muted else Theme.sky, props)
	end
	local view = GearView.render(Instance.new("Folder"), id, props)
	view.ImageTransparency = if faded then 0.6 else 0
	return view
end

function TabletUI.renderGear(
	parent: Instance,
	snapshot: ShiftMachine.Snapshot,
	actions: Actions,
	animate: boolean
)
	local removing = snapshot.stage == "Decontamination"
	local worn = snapshot.worn
	-- What has been done so far, in order.
	local done: { string } = {}
	if removing then
		for _, item in ClinicConfig.doffing do
			if not table.find(worn, item) then
				table.insert(done, item)
			end
		end
	else
		if snapshot.washed then
			table.insert(done, "Wash")
		end
		for _, item in worn do
			table.insert(done, item)
		end
	end

	local window = Make.window(parent, "Gear", Vector2.new(760, 430), animate)
	Make.text(Locale.get(if removing then "gearOff" else "gearOn"), {
		Font = Theme.bold,
		TextSize = 24,
		Size = UDim2.new(1, -60, 0, 28),
		Parent = window,
	})
	Make.text(Locale.get(if removing then "gearOffInfo" else "gearOnInfo"), {
		TextColor3 = Theme.muted,
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, -60, 0, 20),
		Parent = window,
	})
	Make.closeButton(window, actions.close)

	local function row(name: string, y: number, height: number): any
		return Make.new("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.new(1, 0, 0, height),
			Parent = window,
		}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal }) })
	end
	local slots = row("Slots", 72, 120)
	for index = 1, #TILES do
		local id = done[index]
		Make.new("Frame", {
			LayoutOrder = index,
			BackgroundColor3 = if id then Theme.goodSoft else Theme.raised,
			Size = UDim2.new(1 / #TILES, -Theme.gap, 1, 0),
			Parent = slots,
		}, {
			Make.corner(),
			Make.stroke(if id then Theme.good else nil),
			if id
				then gearPicture(id, 72, 6, false)
				else Make.text(tostring(index), {
					TextSize = 38,
					TextColor3 = Theme.muted,
					TextXAlignment = Enum.TextXAlignment.Center,
					Position = UDim2.fromOffset(0, 38),
				}),
			Make.text(if id then gearName(id) else "", {
				TextSize = Theme.small,
				Font = Theme.bold,
				TextColor3 = Theme.goodText,
				TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 88),
			}),
		})
	end
	local tiles = row("Tiles", 216, 150)
	for index, id in TILES do
		local used = table.find(done, id) ~= nil
		local tile = Make.button(
			"",
			nil,
			if used
				then nil
				else function()
					if id == "Wash" then
						actions.wash()
					elseif removing then
						actions.remove(id)
					else
						actions.equip(id)
					end
				end,
			{
				Name = "gear_" .. id,
				LayoutOrder = index,
				Size = UDim2.new(1 / #TILES, -Theme.gap, 1, 0),
				BackgroundTransparency = if used then 0.5 else 0,
				Parent = tiles,
			}
		)
		gearPicture(id, 92, 8, used).Parent = tile
		Make.text(gearName(id), {
			Font = Theme.bold,
			TextColor3 = if used then Theme.muted else Theme.ink,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(0, 110),
			Parent = tile,
		})
	end
end

return TabletUI
