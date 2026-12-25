--!strict
-- The clinical tablet: who the patient is, which tests to order, and the treatment.
-- Also the window for protective equipment. Both draw the server's snapshot plus
-- the choices in `Draft`, and send every input to Actions.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Dosing = require(Shared.Clinic.Dosing)
local Figure = require(Shared.Body.Figure)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Looks = require(script.Parent.Parent.Controllers.Looks)
local Make = require(script.Parent.Make)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Theme = require(script.Parent.UITheme)
local Types = require(Shared.Types)
local XrayView = require(script.Parent.XrayView)

export type Tab = "profile" | "orders" | "treatment"

-- What the player has chosen but not confirmed yet.
export type Draft = {
	tab: Tab,
	lightbox: boolean,
	diagnosis: string?,
	therapy: string?,
	formula: string?,
	tablets: number?,
}

export type Actions = {
	close: () -> (),
	change: (key: string, value: any) -> (), -- a field of the draft
	ask: (question: string) -> (),
	order: (order: string) -> (),
	treat: () -> (),
	wash: () -> (),
	equip: (item: string) -> (),
	remove: (item: string) -> (),
}

local TABS: { Tab } = { "profile", "orders", "treatment" }
local SIZE = Vector2.new(940, 660)
local HEADER = 104

local PatientTabletUI = {}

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

local function closeButton(window: Instance, onClose: () -> ())
	Make.button("✕", nil, onClose, {
		Name = "CloseWindow",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(Theme.touch, Theme.touch),
		Parent = window,
	})
end

-- Tab 1 ----------------------------------------------------------------------

local function portrait(parent: Instance, patient: any)
	local view = Make.new("ViewportFrame", {
		Name = "Portrait",
		BackgroundColor3 = Theme.skySoft,
		Size = UDim2.new(1, 0, 0, 170),
		LayoutOrder = 1,
		Ambient = Color3.fromRGB(200, 205, 210),
		LightColor = Color3.new(1, 1, 1),
		Parent = parent,
	}, { Make.corner() })
	local figure = Figure.new(view, "Patient", Looks.of(patient))
	local head = figure:at("Head", Vector3.new(0, 0.45, 0)).Position
	local camera = Make.new("Camera", {
		CFrame = CFrame.lookAt(head + Vector3.new(0.9, 0.2, -3.2) * figure.scale, head),
		FieldOfView = 50,
		Parent = view,
	})
	view.CurrentCamera = camera
end

local function profileTab(page: Instance, snapshot: ShiftMachine.Snapshot, actions: Actions)
	local patient = snapshot.patient :: any
	local left = Make.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0.3, -8, 1, 0),
		Parent = page,
	}, { Make.list() })
	portrait(left, patient)
	card({ LayoutOrder = 2, Parent = left }, {
		Make.text(patient.name, { Name = "PatientName", Font = Theme.bold, LayoutOrder = 1 }),
		Make.text(Locale.get("ageSex", patient.age, Locale.get("sex" .. patient.sex)), {
			TextSize = Theme.small,
			TextColor3 = Theme.muted,
			LayoutOrder = 2,
		}),
		Make.text(Locale.pick(patient.complaint), { LayoutOrder = 3 }),
		if patient.airborne
			then Make.text(Locale.get("airborne"), {
				TextSize = Theme.small,
				Font = Theme.bold,
				TextColor3 = Theme.badText,
				LayoutOrder = 4,
			})
			else false,
	})

	local right = Make.scroll({
		Name = "Questions",
		Position = UDim2.fromScale(0.3, 0),
		Size = UDim2.fromScale(0.7, 1),
		Parent = page,
	}, { heading(Locale.get("askPatient"), 1) })
	local chips = grid(2, Theme.touch, { LayoutOrder = 2, Parent = right })
	local answers = snapshot.answers
	for index, question in Choices.questions do
		local answer = answers[question.id]
		local text = Locale.pick(question.text)
		if answer then
			card({ LayoutOrder = 10 + index, BackgroundColor3 = Theme.skySoft, Parent = right }, {
				Make.text(text, { TextSize = Theme.small, TextColor3 = Theme.muted, LayoutOrder = 1 }),
				Make.text(`“{Locale.pick(answer)}”`, { Font = Theme.medium, LayoutOrder = 2 }),
			})
		else
			Make.button(text, nil, function()
				actions.ask(question.id)
			end, {
				Name = "ask_" .. question.id,
				LayoutOrder = index,
				TextSize = Theme.small,
				Parent = chips,
			})
		end
	end
end

-- Tab 2 ----------------------------------------------------------------------

local STATUS = {
	none = { key = "orderNone", fill = Theme.line, color = Theme.muted },
	ordered = { key = "orderGo", fill = Theme.skySoft, color = Theme.skyText },
	processing = { key = "orderWait", fill = Theme.warnSoft, color = Theme.warnText },
	done = { key = "orderDone", fill = Theme.goodSoft, color = Theme.goodText },
}

local function testCard(icon: string, name: string, info: string, status: string, order: number): any
	local look = (STATUS :: any)[status]
	return Make.new("Frame", { BackgroundColor3 = Theme.surface, LayoutOrder = order }, {
		Make.corner(),
		Make.stroke(if status == "none" then nil else look.color),
		Make.padding(12, 10),
		Make.text(icon, { TextSize = 26, Size = UDim2.fromOffset(34, 32) }),
		Make.pill(Locale.get(look.key), look.fill, look.color, {
			Name = "Status",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
		}),
		Make.text(name, { Font = Theme.bold, Position = UDim2.fromOffset(0, 36) }),
		Make.text(info, {
			TextSize = 14,
			TextColor3 = Theme.muted,
			Position = UDim2.fromOffset(0, 58),
		}),
	})
end

local READINGS = {
	{ id = "weight", format = "%s kg", decimals = 0 },
	{ id = "temperature", format = "%s °C", decimals = 1 },
	{ id = "breaths", format = "%s /min", decimals = 0 },
	{ id = "pulse", format = "%s /min", decimals = 0 },
	{ id = "oxygen", format = "%s %%", decimals = 0 },
}

local function readingGrid(readings: any, order: number): any
	local frame = grid(3, 46, { LayoutOrder = order })
	for index, reading in READINGS do
		local value = string.format(reading.format, Locale.number(readings[reading.id], reading.decimals))
		Make.new("Frame", { BackgroundTransparency = 1, LayoutOrder = index, Parent = frame }, {
			Make.text(Locale.get("reading_" .. reading.id), { TextSize = 14, TextColor3 = Theme.muted }),
			Make.text(value, { Font = Theme.bold, Position = UDim2.fromOffset(0, 18) }),
		})
	end
	return frame
end

local function ordersTab(page: Instance, snapshot: ShiftMachine.Snapshot, draft: Draft, actions: Actions)
	local orders = snapshot.orders
	local xray = orders.Xray
	if draft.lightbox and xray and xray.film then
		local film = Make.new("Frame", {
			Name = "LightboxView",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.35, 0),
			Size = UDim2.fromScale(0.7, 1),
			Parent = page,
		}, { Make.new("UIAspectRatioConstraint", { AspectRatio = 6 / 7 }) })
		XrayView.render(film, xray.film)
		local side = Make.stack({
			Position = UDim2.new(0.7, 8, 0, 0),
			Size = UDim2.new(0.3, -8, 0, 0),
			Parent = page,
		}, { Make.list(), heading(Locale.get("reading"), 1) })
		Make.text(Locale.pick(xray.text :: Types.Text), { LayoutOrder = 2, Parent = side })
		Make.button(Locale.get("back"), nil, function()
			actions.change("lightbox", false)
		end, { Name = "CloseLightbox", LayoutOrder = 3, Parent = side })
		return
	end

	local left = Make.scroll({ Name = "Orders", Size = UDim2.new(0.56, -8, 1, 0), Parent = page }, {
		heading(Locale.get("chooseTests"), 1),
		Make.text(Locale.get("chooseTestsInfo"), {
			TextSize = Theme.small,
			TextColor3 = Theme.muted,
			LayoutOrder = 2,
		}),
	})
	local cards = grid(2, 152, { LayoutOrder = 3, Parent = left })
	for index, order in Choices.orders do
		local state = orders[order.id]
		local status = if state then state.status else "none"
		local frame = testCard(order.icon, Locale.pick(order.name), Locale.pick(order.info), status, index)
		frame.Name = "card_" .. order.id
		frame.Parent = cards
		if status == "none" or status == "ordered" then
			Make.button(
				Locale.get(if status == "none" then "placeOrder" else "cancelOrder"),
				if status == "none" then "primary" else nil,
				function()
					actions.order(order.id)
				end,
				{
					Name = "order_" .. order.id,
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0, 1),
					Size = UDim2.new(1, 0, 0, 34),
					TextSize = Theme.small,
					Parent = frame,
				}
			)
		end
	end
	local patient = snapshot.patient :: any
	testCard(
		"😷",
		Locale.get("gearProtocol"),
		Locale.get(if patient.airborne then "gearNeeded" else "gearNotNeeded"),
		if #snapshot.worn > 0 then "done" else "none",
		9
	).Parent =
		cards

	local right = Make.scroll({
		Name = "OrderResults",
		Position = UDim2.fromScale(0.56, 0),
		Size = UDim2.fromScale(0.44, 1),
		Parent = page,
	}, { heading(Locale.get("results"), 1) })
	local shown = 0
	for index, order in Choices.orders do
		local state = orders[order.id]
		if not state then
			continue
		end
		shown += 1
		local name = Make.text(Locale.pick(order.name), { Font = Theme.bold, LayoutOrder = 1 })
		if state.status ~= "done" then
			local key = if state.status == "processing" then "labWorking" else "goTo"
			local room = ""
			for _, entry in Choices.rooms do
				if entry.id == order.room then
					room = Locale.pick(entry.name)
				end
			end
			card({ LayoutOrder = 1 + index, BackgroundColor3 = Theme.warnSoft, Parent = right }, {
				name,
				Make.text(Locale.get(key, room), { TextSize = Theme.small, LayoutOrder = 2 }),
			})
			continue
		end
		card({ Name = "result_" .. order.id, LayoutOrder = 1 + index, Parent = right }, {
			name,
			if state.readings then readingGrid(state.readings, 2) else false,
			Make.text(Locale.pick(state.text :: Types.Text), { LayoutOrder = 3 }),
			if state.film
				then Make.button(Locale.get("openFilm"), "primary", function()
					actions.change("lightbox", true)
				end, { Name = "OpenFilm", LayoutOrder = 4 })
				else false,
		})
	end
	if shown == 0 then
		Make.text(Locale.get("noResults"), { TextColor3 = Theme.muted, LayoutOrder = 2, Parent = right })
	end
end

-- Tab 3 ----------------------------------------------------------------------

-- Large choices to tap, with the chosen one filled in.
local function picker(
	list: { any },
	field: string,
	draft: any,
	actions: Actions,
	columns: number,
	order: number
): any
	local frame = grid(columns, Theme.touch, { LayoutOrder = order })
	for index, entry in list do
		local chosen = draft[field] == entry.id
		local button = Make.button(Locale.pick(entry.text), nil, function()
			actions.change(field, entry.id)
		end, {
			Name = `{field}_{entry.id}`,
			LayoutOrder = index,
			TextSize = Theme.small,
			BackgroundColor3 = if chosen then Theme.accentSoft else Theme.surface,
			Font = if chosen then Theme.bold else Theme.medium,
			Parent = frame,
		})
		if chosen then
			button:FindFirstChildOfClass("UIStroke").Color = Theme.accent
		end
	end
	return frame
end

local function dosePanel(snapshot: ShiftMachine.Snapshot, draft: Draft, actions: Actions, order: number): any
	local vitals = snapshot.orders.Vitals
	local readings = if vitals then vitals.readings else nil
	local tablets = draft.tablets or 0
	local row = Make.new("Frame", {
		Name = "Tablets",
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 56),
		LayoutOrder = 5,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal }) })
	for count = 1, Dosing.maxTablets do
		local filled = count <= tablets
		Make.button(tostring(count), if filled then "primary" else nil, function()
			actions.change("tablets", count)
		end, {
			Name = `tablets_{count}`,
			LayoutOrder = count,
			Size = UDim2.new(1 / Dosing.maxTablets, -Theme.gap, 1, 0),
			TextSize = Theme.heading,
			Parent = row,
		})
	end
	return card({ LayoutOrder = order, BackgroundColor3 = Theme.skySoft }, {
		Make.text(
			if readings
				then Locale.get("weightIs", Locale.number(readings.weight, 0))
				else Locale.get("weightUnknown"),
			{
				Font = Theme.bold,
				TextColor3 = if readings then Theme.ink else Theme.warnText,
				LayoutOrder = 1,
			}
		),
		picker(Choices.formulas, "formula", draft, actions, 2, 2),
		Make.text(Locale.get("tabletsADay", tablets), { Name = "TabletCount", LayoutOrder = 4 }),
		row,
	})
end

local function treatmentTab(page: Instance, snapshot: ShiftMachine.Snapshot, draft: Draft, actions: Actions)
	local waiting = false
	for _, order in snapshot.orders do
		waiting = waiting or order.status ~= "done"
	end
	local ready = draft.diagnosis ~= nil and draft.therapy ~= nil and not waiting
	if draft.therapy == "OAT" then
		ready = ready and draft.formula ~= nil and draft.tablets ~= nil
	end

	Make.scroll({ Name = "Treatment", Size = UDim2.new(1, 0, 1, -60), Parent = page }, {
		heading(Locale.get("diagnosis"), 1),
		picker(Choices.diagnoses, "diagnosis", draft, actions, 4, 2),
		heading(Locale.get("therapy"), 3),
		picker(Choices.therapies, "therapy", draft, actions, 4, 4),
		if draft.therapy == "OAT" then dosePanel(snapshot, draft, actions, 5) else false,
	})
	Make.text(Locale.get(if waiting then "openTests" elseif ready then "readyToTreat" else "pickBoth"), {
		TextSize = Theme.small,
		TextColor3 = if waiting then Theme.warnText else Theme.muted,
		TextYAlignment = Enum.TextYAlignment.Center,
		AutomaticSize = Enum.AutomaticSize.None,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(0.6, 0, 0, 48),
		Parent = page,
	})
	Make.button(Locale.get("confirmTreat"), "primary", if ready then actions.treat else nil, {
		Name = "Treat",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.new(0.38, 0, 0, 48),
		BackgroundColor3 = if ready then Theme.accent else Theme.line,
		TextColor3 = if ready then Theme.onAccent else Theme.muted,
		Parent = page,
	})
end

function PatientTabletUI.render(
	parent: Instance,
	snapshot: ShiftMachine.Snapshot,
	draft: Draft,
	actions: Actions,
	animate: boolean
)
	local patient = snapshot.patient :: any
	local window = Make.window(parent, "Tablet", SIZE, animate)
	Make.text(`{patient.name}`, {
		Font = Theme.bold,
		TextSize = 24,
		Size = UDim2.new(1, -60, 0, 28),
		Parent = window,
	})
	Make.text(Locale.pick(patient.complaint), {
		TextSize = Theme.small,
		TextColor3 = Theme.muted,
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, -60, 0, 18),
		Parent = window,
	})
	closeButton(window, actions.close)

	local bar = Make.new("Frame", {
		Name = "Tabs",
		BackgroundColor3 = Theme.raised,
		Position = UDim2.fromOffset(0, 52),
		Size = UDim2.new(1, 0, 0, Theme.touch),
		Parent = window,
	}, { Make.corner(Theme.pill), Make.list({ FillDirection = Enum.FillDirection.Horizontal }) })
	for index, tab in TABS do
		local chosen = draft.tab == tab
		Make.button(`{index}. {Locale.get("tab_" .. tab)}`, if chosen then "primary" else nil, function()
			actions.change("tab", tab)
		end, {
			Name = "tab_" .. tab,
			LayoutOrder = index,
			Size = UDim2.new(1 / #TABS, -Theme.gap, 1, 0),
			Parent = bar,
		})
	end

	local page = Make.new("Frame", {
		Name = "Page",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, HEADER),
		Size = UDim2.new(1, 0, 1, -HEADER),
		Parent = window,
	})
	if draft.tab == "orders" then
		ordersTab(page, snapshot, draft, actions)
	elseif draft.tab == "treatment" then
		treatmentTab(page, snapshot, draft, actions)
	else
		profileTab(page, snapshot, actions)
	end
end

-- Protective equipment --------------------------------------------------------

local GEAR_ICONS = { Wash = "🧼", N95 = "😷", FaceShield = "🛡", Gloves = "🧤" }
-- Not in the right order, so the player has to know it.
local TILES = { "Gloves", "N95", "Wash", "FaceShield" }

local function gearName(id: string): string
	return if id == "Wash" then Locale.get("washHands") else Locale.pick((Choices.gear :: any)[id])
end

function PatientTabletUI.renderGear(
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
	closeButton(window, actions.close)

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
			Make.text(if id then (GEAR_ICONS :: any)[id] else tostring(index), {
				TextSize = 38,
				TextColor3 = if id then Theme.ink else Theme.muted,
				TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 20),
			}),
			Make.text(if id then `✓ {gearName(id)}` else "", {
				TextSize = Theme.small,
				Font = Theme.bold,
				TextColor3 = Theme.goodText,
				TextXAlignment = Enum.TextXAlignment.Center,
				Position = UDim2.fromOffset(0, 80),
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
		Make.text((GEAR_ICONS :: any)[id], {
			TextSize = 46,
			TextTransparency = if used then 0.6 else 0,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(0, 26),
			Parent = tile,
		})
		Make.text(gearName(id), {
			Font = Theme.bold,
			TextColor3 = if used then Theme.muted else Theme.ink,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.fromOffset(0, 98),
			Parent = tile,
		})
	end
end

return PatientTabletUI
