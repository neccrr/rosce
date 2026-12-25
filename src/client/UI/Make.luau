--!strict
-- Short helpers for building interface elements.

local Theme = require(script.Parent.Theme)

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
		Thickness = 1,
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
			Size = UDim2.new(1, 0, 0, 44),
			Font = Theme.medium,
			Text = text,
			TextSize = Theme.body,
			TextWrapped = true,
			TextColor3 = if style then Theme.onAccent else Theme.ink,
		}, props or {}),
		{ Make.corner(), if style then false else Make.stroke() }
	)
	if onActivated then
		button.Activated:Connect(onActivated)
	end
	return button
end

function Make.panel(props: Props, children: Children?): any
	local panel = Make.new("Frame", merged({ BackgroundColor3 = Theme.surface }, props), children)
	Make.corner().Parent = panel
	Make.stroke().Parent = panel
	return panel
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
