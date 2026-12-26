--!strict
-- Short helpers for building interface elements.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Icons = require(ReplicatedStorage.Shared.UI.Icons)
local AudioController = require(script.Parent.Parent.Controllers.AudioController)
local Theme = require(script.Parent.UITheme)

type Props = { [string]: any }
type Children = { any }

local Make = {}

-- Sets properties; a function value is connected to the event of that name.
-- `children` may hold false or nil-free gaps, so optional elements read naturally.
function Make.new(className: string, props: Props?, children: Children?): any
	local instance: any = Instance.new(className :: any)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end
	for name, value in props or {} do
		if name == "Parent" then
			continue
		elseif type(value) == "function" then
			instance[name]:Connect(value)
		else
			instance[name] = value
		end
	end
	for _, child in children or {} do
		if child then
			child.Parent = instance
		end
	end
	if props and props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

function Make.corner(radius: number?): any
	return Make.new("UICorner", { CornerRadius = UDim.new(0, radius or Theme.radius) })
end

function Make.stroke(color: Color3?): any
	return Make.new("UIStroke", {
		Color = color or Theme.line,
		Thickness = 1.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function Make.padding(x: number, y: number?): any
	local vertical = y or x
	return Make.new("UIPadding", {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, vertical),
		PaddingBottom = UDim.new(0, vertical),
	})
end

function Make.list(props: Props?): any
	local settings: Props = {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, Theme.gap),
	}
	for name, value in props or {} do
		settings[name] = value
	end
	return Make.new("UIListLayout", settings)
end

local function merged(base: Props, props: Props): Props
	for name, value in props do
		base[name] = value
	end
	return base
end

-- Wrapping text that grows downwards with its content.
function Make.text(text: string, props: Props?): any
	return Make.new(
		"TextLabel",
		merged({
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = Theme.regular,
			Text = text,
			TextSize = Theme.body,
			TextColor3 = Theme.ink,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, props or {})
	)
end

-- `style`: "primary", "danger" or nil for a plain button.
function Make.button(text: string, style: string?, onActivated: (() -> ())?, props: Props?): any
	local fill = if style == "primary"
		then Theme.accent
		elseif style == "danger" then Theme.bad
		else Theme.surface
	local button = Make.new(
		"TextButton",
		merged({
			AutoButtonColor = onActivated ~= nil,
			Active = onActivated ~= nil,
			BackgroundColor3 = fill,
			Size = UDim2.new(1, 0, 0, Theme.touch),
			Font = if style then Theme.bold else Theme.medium,
			Text = text,
			TextSize = Theme.body,
			TextWrapped = true,
			TextColor3 = if style then Theme.onAccent else Theme.ink,
		}, props or {}),
		{ Make.corner(if style then Theme.pill else nil), if style then false else Make.stroke() }
	)
	if onActivated then
		Theme.bounce(button)
		button.MouseEnter:Connect(function()
			AudioController.play("hover")
		end)
		button.Activated:Connect(function()
			AudioController.play("click")
			onActivated()
		end)
	end
	return button
end

-- One line of an icon and a short text, as wide as its content.
function Make.tagged(icon: string, text: string, color: Color3, size: number, props: Props?): any
	return Make.new(
		"Frame",
		merged({
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
		}, props or {}),
		{
			Make.list({
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 6),
			}),
			Icons.new(icon, size + 4, color, { LayoutOrder = 1 }),
			Make.new("TextLabel", {
				Name = "Label",
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.new(0, 0, 1, 0),
				Font = Theme.bold,
				Text = text,
				TextSize = size,
				TextColor3 = color,
			}),
		}
	)
end

-- A button with an icon beside a centred text.
function Make.iconButton(
	icon: string,
	text: string,
	style: string?,
	onActivated: (() -> ())?,
	props: Props?
): any
	local button = Make.button("", style, onActivated, props)
	Make.tagged(icon, text, button.TextColor3, button.TextSize, {
		Name = "Face",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = button,
	})
	return button
end

-- A wide choice with its icon and text on the left.
function Make.choice(icon: string, text: string, chosen: boolean, onActivated: () -> (), props: Props?): any
	local color = if chosen then Theme.accent else Theme.muted
	local button = Make.button(
		text,
		nil,
		onActivated,
		merged({
			TextSize = Theme.small,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = if chosen then Theme.accentSoft else Theme.surface,
			Font = if chosen then Theme.bold else Theme.medium,
		}, props or {})
	)
	Make.new("UIPadding", {
		PaddingLeft = UDim.new(0, 40),
		PaddingRight = UDim.new(0, 8),
		Parent = button,
	})
	-- The padding also moves the icon, so it is put back.
	Icons.new(if chosen then "check" else icon, 20, color, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -29, 0.5, 0),
		Parent = button,
	})
	if chosen then
		button:FindFirstChildOfClass("UIStroke").Color = Theme.accent
	end
	return button
end

function Make.closeButton(window: Instance, onClose: () -> ()): any
	local button = Make.button("", nil, onClose, {
		Name = "CloseWindow",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromOffset(Theme.touch, Theme.touch),
		Parent = window,
	})
	Icons.new("close", 22, Theme.ink, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = button,
	})
	return button
end

function Make.panel(props: Props, children: Children?): any
	local panel = Make.new("Frame", merged({ BackgroundColor3 = Theme.surface }, props), children)
	Theme.corner(panel, Theme.panelRadius)
	Theme.stroke(panel)
	Theme.shadow(panel)
	return panel
end

-- A small rounded label, such as a status.
function Make.pill(text: string, fill: Color3, color: Color3, props: Props?): any
	return Make.new(
		"TextLabel",
		merged({
			BackgroundColor3 = fill,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 24),
			Font = Theme.bold,
			Text = text,
			TextSize = 14,
			TextColor3 = color,
		}, props or {}),
		{ Make.corner(Theme.pill), Make.padding(10, 0) }
	)
end

type Layer = { root: any, scale: UIScale }

local layers: { Layer } = {}
local listeners: { () -> () } = {}

local function fitLayer(layer: Layer)
	layer.scale.Scale = Theme.scale
	layer.root.Size = UDim2.fromScale(1 / Theme.scale, 1 / Theme.scale)
end

local function fit()
	local camera = Workspace.CurrentCamera
	if not camera or camera.ViewportSize.Y <= 1 then
		return
	end
	local isDifferent = Theme.fit(camera.ViewportSize, UserInputService.TouchEnabled)
	for _, layer in layers do
		fitLayer(layer)
	end
	if isDifferent then
		for _, listener in listeners do
			listener()
		end
	end
end

local watching: RBXScriptConnection? = nil
local function watchCamera()
	if watching then
		watching:Disconnect()
		watching = nil
	end
	local camera = Workspace.CurrentCamera
	if camera then
		watching = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end
	fit()
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()

-- Calls back when the screen has changed so much that windows must be drawn again, for
-- example after a tablet is turned.
function Make.whenResized(callback: () -> ())
	table.insert(listeners, callback)
end

-- A layer over the 3D view.
function Make.layer(name: string, props: Props): any
	local gui = Make.new(
		"ScreenGui",
		merged({ Name = name, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, props)
	)
	local scale = Make.new("UIScale")
	local root = Make.new("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Parent = gui,
	}, { scale })
	local layer = { root = root, scale = scale }
	table.insert(layers, layer)
	fitLayer(layer)
	return root
end

-- Removes everything a screen drew on a layer. With `isLeaving` its window fades out.
function Make.clear(root: Instance, isLeaving: boolean?)
	for _, child in root:GetChildren() do
		if child:IsA("CanvasGroup") and isLeaving and child.Name ~= "Leaving" then
			Theme.close(child)
		elseif not child:IsA("UIScale") then
			child:Destroy()
		end
	end
end

local PLAYER_LIST = 180 -- pixels at the right edge

-- How far a wide window moves to the left, so that Roblox's player list does not cover
-- its close button on a small screen.
function Make.shift(layer: Instance, width: number): number
	local gui = layer:FindFirstAncestorWhichIsA("ScreenGui")
	if not gui or gui.AbsoluteSize.X <= 0 then
		return 0
	end
	local free = (gui.AbsoluteSize.X / Theme.scale - width) / 2
	return -math.clamp(PLAYER_LIST / Theme.scale - free, 0, math.max(0, free - 12))
end

local DIM = 0.6 -- on top of the blur, see GraphicsController

-- A window in the middle of the screen, over a dimmed view. Returns its content frame.
function Make.window(parent: Instance, name: string, size: Vector2, animate: boolean): any
	local backdrop = Make.new("Frame", {
		Name = "Backdrop",
		Active = true, -- keeps clicks away from the room behind it
		BackgroundColor3 = Theme.shade,
		BackgroundTransparency = DIM,
		Size = UDim2.new(1, 400, 1, 400),
		Position = UDim2.fromOffset(-200, -200),
		Parent = parent,
	})
	local group = Make.new("CanvasGroup", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, Make.shift(parent, size.X), 0.5, 0),
		Size = if Theme.compact then UDim2.new(1, -12, 1, -8) else UDim2.new(1, -24, 1, -16),
		BackgroundColor3 = Theme.surface,
		Parent = parent,
	}, {
		Make.new("UISizeConstraint", { MaxSize = size }),
		Make.corner(Theme.panelRadius),
		if Theme.compact then Make.padding(16, 10) else Make.padding(20, 16),
	})
	Theme.stroke(group)
	if animate then
		backdrop.BackgroundTransparency = 1
		Theme.play(backdrop, Theme.motion.window, { BackgroundTransparency = DIM })
		Theme.open(group)
	end
	return group
end

-- A vertical list that scrolls when its content is too tall.
function Make.scroll(props: Props, children: Children?): any
	local scroll = Make.new(
		"ScrollingFrame",
		merged({
			BackgroundTransparency = 1,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 6,
			ScrollBarImageColor3 = Theme.muted,
		}, props),
		children
	)
	Make.list().Parent = scroll
	-- Keeps outlines and the scroll bar clear of the content.
	Make.new("UIPadding", {
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 12),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		Parent = scroll,
	})
	return scroll
end

local KNOB = 24
local SLIDER_STEP = 0.05

-- A slider from 0 to 1. `onMove` hears every change, `onDone` only the last one.
function Make.slider(value: number, onMove: (number) -> (), onDone: (number) -> (), props: Props): any
	local bar = Make.new("Frame", merged({ BackgroundTransparency = 1, Active = true }, props))
	-- The knob stays inside the bar, so the track is shorter by one knob.
	local track = Make.new("Frame", {
		Name = "Track",
		BackgroundColor3 = Theme.line,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -KNOB, 0, 8),
		Parent = bar,
	}, { Make.corner(Theme.pill) })
	local fill = Make.new("Frame", {
		Name = "Fill",
		BackgroundColor3 = Theme.accent,
		Parent = track,
	}, { Make.corner(Theme.pill) })
	local knob = Make.new("Frame", {
		Name = "Knob",
		BackgroundColor3 = Theme.surface,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(KNOB, KNOB),
		ZIndex = 2,
		Parent = track,
	}, {
		Make.corner(Theme.pill),
		Make.new("UIStroke", { Color = Theme.accent, Thickness = 3 }),
		Make.new("UIScale"),
	})
	local function show()
		fill.Size = UDim2.fromScale(value, 1)
		knob.Position = UDim2.fromScale(value, 0.5)
	end
	show()

	local connections: { RBXScriptConnection } = {}
	local function letGo()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
	end
	local function follow(input: InputObject)
		local share = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
		local new = math.clamp(math.round(share / SLIDER_STEP) * SLIDER_STEP, 0, 1)
		if new ~= value then
			value = new
			show()
			onMove(value)
		end
	end
	bar.InputBegan:Connect(function(input: InputObject)
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isTouch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		letGo()
		Theme.play(knob.UIScale, Theme.motion.release, { Scale = 1.25 })
		follow(input)
		table.insert(
			connections,
			UserInputService.InputChanged:Connect(function(moved)
				-- A mouse moves as another input than its button. A finger stays the same one.
				if
					moved == input
					or (not isTouch and moved.UserInputType == Enum.UserInputType.MouseMovement)
				then
					follow(moved)
				end
			end)
		)
		table.insert(
			connections,
			UserInputService.InputEnded:Connect(function(ended)
				if ended == input then
					letGo()
					Theme.play(knob.UIScale, Theme.motion.release, { Scale = 1 })
					onDone(value)
				end
			end)
		)
	end)
	bar.Destroying:Connect(letGo)
	return bar
end

-- Two or more choices in one pill. The highlight slides to the chosen one.
function Make.segments(texts: { string }, chosen: number, onChosen: (number) -> (), props: Props): any
	local bar = Make.new(
		"Frame",
		merged({ BackgroundColor3 = Theme.raised }, props),
		{ Make.corner(Theme.pill), Make.stroke() }
	)
	local width = 1 / #texts
	local highlight = Make.new("Frame", {
		Name = "Highlight",
		BackgroundColor3 = Theme.accent,
		Position = UDim2.fromScale((chosen - 1) * width, 0),
		Size = UDim2.fromScale(width, 1),
		Parent = bar,
	}, { Make.corner(Theme.pill) })
	local buttons = {}
	for index, text in texts do
		buttons[index] = Make.new("TextButton", {
			Name = `option_{index}`,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale((index - 1) * width, 0),
			Size = UDim2.fromScale(width, 1),
			Font = Theme.bold,
			Text = text,
			TextSize = Theme.small,
			TextColor3 = if index == chosen then Theme.onAccent else Theme.muted,
			ZIndex = 2,
			Parent = bar,
			Activated = function()
				if index == chosen then
					return
				end
				buttons[chosen].TextColor3 = Theme.muted
				buttons[index].TextColor3 = Theme.onAccent
				chosen = index
				Theme.play(
					highlight,
					Theme.motion.spring,
					{ Position = UDim2.fromScale((index - 1) * width, 0) }
				)
				AudioController.play("tab")
				onChosen(index)
			end,
		})
	end
	return bar
end

-- A frame as tall as its content.
function Make.stack(props: Props, children: Children?): any
	return Make.new(
		"Frame",
		merged({
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, props),
		children
	)
end

function Make.clock(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

return Make
