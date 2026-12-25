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
	touch = 44, -- smallest height of anything to tap
}

local EASE = Enum.EasingStyle
local OUT = Enum.EasingDirection.Out

UITheme.motion = {
	press = TweenInfo.new(0.08, EASE.Quad, OUT),
	release = TweenInfo.new(0.28, EASE.Back, OUT),
	window = TweenInfo.new(0.32, EASE.Quint, OUT),
	fill = TweenInfo.new(0.5, EASE.Quint, OUT),
	float = TweenInfo.new(1.4, EASE.Quint, OUT),
}

function UITheme.play(instance: Instance, info: TweenInfo, goal: { [string]: any })
	TweenService:Create(instance, info, goal):Play()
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

-- Buttons grow a little under the pointer and dip when pressed.
function UITheme.bounce(button: GuiButton)
	local scale = Instance.new("UIScale")
	scale.Name = "Bounce"
	scale.Parent = button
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

-- Slides a window up while it fades in.
function UITheme.open(window: CanvasGroup)
	local home = window.Position
	window.GroupTransparency = 1
	window.Position = home + UDim2.fromOffset(0, 40)
	UITheme.play(window, UITheme.motion.window, { GroupTransparency = 0, Position = home })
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
