--!strict
-- The look of every screen: colours, fonts, corners, shadows and motion.
-- Nothing else in the interface may name a colour or a tween of its own.

local TweenService = game:GetService("TweenService")

local hex = Color3.fromHex

local UITheme = {
	-- Surfaces
	background = hex("F4F7FA"),
	surface = hex("FFFFFF"),
	raised = hex("F4F7FA"),
	line = hex("DCE4EE"),
	shade = hex("0F172A"), -- shadows and the backdrop behind a window

	-- Text
	ink = hex("1E293B"),
	muted = hex("64748B"),
	onAccent = hex("FFFFFF"),

	-- Fills
	accent = hex("0D9488"),
	accentSoft = hex("E3F6F3"),
	sky = hex("0EA5E9"),
	skySoft = hex("E0F2FE"),
	good = hex("10B981"),
	goodSoft = hex("DCFCE7"),
	warn = hex("F59E0B"),
	warnSoft = hex("FEF3C7"),
	bad = hex("EF4444"),
	badSoft = hex("FEE8E8"),

	-- The same colours, dark enough to read as text on white
	skyText = hex("0369A1"),
	goodText = hex("047857"),
	warnText = hex("B45309"),
	badText = hex("DC2626"),

	regular = Enum.Font.BuilderSans,
	medium = Enum.Font.BuilderSansMedium,
	bold = Enum.Font.BuilderSansBold,

	small = 15,
	body = 17,
	heading = 21,
	title = 34,

	radius = 12, -- cards and controls
	panelRadius = 16,
	pill = 999,

	gap = 8,
	pad = 14,
	-- These three follow the screen, see UITheme.fit.
	scale = 1, -- every layer is drawn at this size
	touch = 44, -- smallest height of anything to tap, 44 pixels on the glass
	compact = false, -- a phone: too low for large headers
}

local EASE = Enum.EasingStyle
local OUT = Enum.EasingDirection.Out

-- The only movements in the interface.
UITheme.motion = {
	press = TweenInfo.new(0.08, EASE.Quad, OUT),
	release = TweenInfo.new(0.28, EASE.Back, OUT),
	window = TweenInfo.new(0.32, EASE.Quint, OUT),
	leave = TweenInfo.new(0.16, EASE.Quad, OUT),
	spring = TweenInfo.new(0.42, EASE.Back, OUT), -- arrives a little too far and settles
	slam = TweenInfo.new(0.3, EASE.Back, OUT),
	fill = TweenInfo.new(0.5, EASE.Quint, OUT),
	count = TweenInfo.new(0.8, EASE.Quad, OUT),
	float = TweenInfo.new(1.4, EASE.Quint, OUT),
	pulse = TweenInfo.new(0.9, EASE.Quad, OUT, -1),
	breathe = TweenInfo.new(1.9, EASE.Sine, Enum.EasingDirection.InOut, -1, true),
}

local DESIGN_SIZE = Vector2.new(1280, 720)
local TOP_BAR = 58 -- Roblox's own buttons
local MIN_SCALE, MAX_SCALE = 0.75, 1.5
local LOW = 560 -- below this height a screen is compact
local FINGER = 44 -- pixels

-- Chooses the sizes for a screen of `size` pixels. Small screens get a smaller interface,
-- but never so small that text is unreadable or a button is too small for a finger.
-- Returns whether windows have to be drawn again.
function UITheme.fit(size: Vector2, hasTouch: boolean): boolean
	local height = size.Y - TOP_BAR
	local scale = math.clamp(math.min(size.X / DESIGN_SIZE.X, height / DESIGN_SIZE.Y), MIN_SCALE, MAX_SCALE)
	local touch = if hasTouch then math.max(FINGER, math.ceil(FINGER / scale)) else FINGER
	local compact = height / scale < LOW
	local isDifferent = touch ~= UITheme.touch or compact ~= UITheme.compact
	UITheme.scale, UITheme.touch, UITheme.compact = scale, touch, compact
	return isDifferent
end

-- The height for a control of this height, made larger where fingers need it.
function UITheme.tap(height: number): number
	return if UITheme.touch > FINGER then math.max(height, UITheme.touch) else height
end

-- Roblox ends an older tween of the same property by itself.
function UITheme.play(instance: Instance, info: TweenInfo, goal: { [string]: any })
	TweenService:Create(instance, info, goal):Play()
end

-- The same movement, some seconds later.
function UITheme.after(info: TweenInfo, seconds: number): TweenInfo
	return TweenInfo.new(info.Time, info.EasingStyle, info.EasingDirection, 0, false, seconds)
end

-- A movement that goes on for as long as the instance exists.
function UITheme.loop(instance: Instance, info: TweenInfo, goal: { [string]: any })
	local tween = TweenService:Create(instance, info, goal)
	instance.Destroying:Connect(function()
		tween:Cancel()
	end)
	tween:Play()
end

function UITheme.corner(parent: Instance, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or UITheme.radius)
	corner.Parent = parent
end

function UITheme.stroke(parent: Instance, color: Color3?, thickness: number?)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or UITheme.line
	stroke.Thickness = thickness or 1.5
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
end

-- A soft shadow: two wide, faint outlines. Unlike a frame behind the panel, they are
-- not moved by the panel's padding.
function UITheme.shadow(parent: Instance)
	for _, thickness in { 4, 8 } do
		local stroke = Instance.new("UIStroke")
		stroke.Name = "Shadow"
		stroke.Color = UITheme.shade
		stroke.Transparency = 0.94
		stroke.Thickness = thickness
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = parent
	end
end

local function scaleOf(item: GuiObject): UIScale
	local known = item:FindFirstChildOfClass("UIScale")
	if known then
		return known
	end
	local scale = Instance.new("UIScale")
	scale.Name = "Bounce"
	scale.Parent = item
	return scale
end

-- Buttons grow a little under the pointer and dip when pressed.
function UITheme.bounce(button: GuiButton)
	local scale = scaleOf(button)
	local motion = UITheme.motion
	button.MouseEnter:Connect(function()
		UITheme.play(scale, motion.release, { Scale = 1.02 })
	end)
	button.MouseLeave:Connect(function()
		UITheme.play(scale, motion.release, { Scale = 1 })
	end)
	button.MouseButton1Down:Connect(function()
		UITheme.play(scale, motion.press, { Scale = 0.95 })
	end)
	button.MouseButton1Up:Connect(function()
		UITheme.play(scale, motion.release, { Scale = 1 })
	end)
end

-- Jumps to `size` and springs back to normal, for something that has just changed.
function UITheme.pop(item: GuiObject, size: number?, delay: number?)
	local scale = scaleOf(item)
	scale.Scale = size or 1.18
	UITheme.play(scale, UITheme.after(UITheme.motion.spring, delay or 0), { Scale = 1 })
end

local STAGGER, STAGGER_MAX = 0.035, 12

-- Lets the cards of a list settle one after the other.
function UITheme.stagger(list: Instance, delay: number?)
	local items: { GuiObject } = {}
	for _, item in list:GetChildren() do
		if item:IsA("GuiObject") then
			table.insert(items, item)
		end
	end
	table.sort(items, function(a: GuiObject, b: GuiObject)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for index, item in items do
		UITheme.pop(item, 0.9, (delay or 0) + math.min(index, STAGGER_MAX) * STAGGER)
	end
end

-- Comes down large and hits the page, like a rubber stamp.
function UITheme.slam(item: TextLabel, delay: number)
	local info = UITheme.after(UITheme.motion.slam, delay)
	local scale = scaleOf(item)
	local rest = item.Rotation
	scale.Scale = 2.6
	item.Rotation = rest - 16
	item.TextTransparency = 1
	UITheme.play(scale, info, { Scale = 1 })
	UITheme.play(item, info, { Rotation = rest, TextTransparency = 0 })
end

-- Counts from one number to another. `write` puts each number on the screen.
function UITheme.count(parent: Instance, from: number, to: number, write: (number) -> (), delay: number?)
	local old = parent:FindFirstChild("Counter")
	if old then
		old:Destroy() -- a newer number takes over
	end
	local counter = Instance.new("NumberValue")
	counter.Name = "Counter"
	counter.Value = from
	counter.Parent = parent
	counter:GetPropertyChangedSignal("Value"):Connect(function()
		write(math.round(counter.Value))
	end)
	write(from)
	UITheme.play(counter, UITheme.after(UITheme.motion.count, delay or 0), { Value = to })
end

-- Slides a window up while it fades in.
function UITheme.open(window: CanvasGroup)
	local home = window.Position
	window.GroupTransparency = 1
	window.Position = home + UDim2.fromOffset(0, 40)
	UITheme.play(window, UITheme.motion.window, { GroupTransparency = 0, Position = home })
end

-- Fades a window out and removes it.
function UITheme.close(window: CanvasGroup)
	window.Name = "Leaving"
	window.Interactable = false
	UITheme.play(window, UITheme.motion.leave, {
		GroupTransparency = 1,
		Position = window.Position + UDim2.fromOffset(0, 24),
	})
	task.delay(UITheme.motion.leave.Time, function()
		window:Destroy()
	end)
end

-- Rises and fades, for "+120 XP". The label removes itself.
function UITheme.float(label: TextLabel)
	UITheme.play(label, UITheme.motion.float, {
		Position = label.Position + UDim2.fromOffset(0, -46),
		TextTransparency = 1,
	})
	task.delay(UITheme.motion.float.Time, function()
		label:Destroy()
	end)
end

return UITheme
