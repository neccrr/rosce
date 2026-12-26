--!strict
-- Short helpers for building interface elements.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

local DESIGN_SIZE = Vector2.new(1280, 720)

-- A layer over the 3D view. Small screens get a smaller interface, but never so small
-- that text is unreadable.
function Make.layer(name: string, props: Props): any
	local gui = Make.new(
		"ScreenGui",
		merged({ Name = name, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, props)
	)
	local uiScale = Make.new("UIScale")
	local root = Make.new("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	}, { uiScale })
	local function update()
		local size = gui.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return
		end
		local scale = math.clamp(math.min(size.X / DESIGN_SIZE.X, size.Y / DESIGN_SIZE.Y), 0.65, 1.5)
		uiScale.Scale = scale
		root.Size = UDim2.fromScale(1 / scale, 1 / scale)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
	return root
end

-- Removes everything a screen drew on a layer.
function Make.clear(root: Instance)
	for _, child in root:GetChildren() do
		if not child:IsA("UIScale") then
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
	local scale = (gui:FindFirstChildWhichIsA("UIScale", true) :: UIScale).Scale
	local free = (gui.AbsoluteSize.X / scale - width) / 2
	return -math.clamp(PLAYER_LIST / scale - free, 0, math.max(0, free - 12))
end

-- A window in the middle of the screen, over a dimmed view. Returns its content frame.
function Make.window(parent: Instance, name: string, size: Vector2, animate: boolean): any
	Make.new("Frame", {
		Name = "Backdrop",
		Active = true, -- keeps clicks away from the room behind it
		BackgroundColor3 = Theme.shade,
		BackgroundTransparency = 0.55,
		Size = UDim2.new(1, 400, 1, 400),
		Position = UDim2.fromOffset(-200, -200),
		Parent = parent,
	})
	local group = Make.new("CanvasGroup", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, Make.shift(parent, size.X), 0.5, 0),
		Size = UDim2.new(1, -24, 1, -16),
		BackgroundColor3 = Theme.surface,
		Parent = parent,
	}, {
		Make.new("UISizeConstraint", { MaxSize = size }),
		Make.corner(Theme.panelRadius),
		Make.padding(20, 16),
	})
	Theme.stroke(group)
	if animate then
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
