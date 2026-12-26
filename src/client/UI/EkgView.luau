--!strict
-- Draws an ECG on squared paper: six leads and a rhythm strip, or one short strip.
-- The scale is the usual one: a large square is 0.2 seconds wide and 0.5 mV high.

local Make = require(script.Parent.Make)

type Point = { number } -- seconds from the start of the beat, millivolts
-- Heights of the waves in one lead. `lift` raises the ST segment.
type Lead = { name: string, r: number, s: number, t: number, lift: number? }

local LEADS: { Lead } = {
	{ name = "I", r = 0.6, s = -0.1, t = 0.18 },
	{ name = "II", r = 0.9, s = -0.15, t = 0.25 },
	{ name = "III", r = 0.45, s = -0.1, t = 0.12 },
	{ name = "V2", r = 0.3, s = -0.7, t = 0.35 },
	{ name = "V3", r = 0.55, s = -0.45, t = 0.35 },
	{ name = "V5", r = 0.95, s = -0.15, t = 0.28 },
}

-- What each rhythm changes, by lead. Everything else is a normal sinus rhythm.
local CHANGES: { [string]: { [string]: { r: number, s: number, t: number, lift: number? } } } = {
	sinus = {},
	stemi = {
		V2 = { r = 0.25, s = -0.1, t = 0.75, lift = 0.45 },
		V3 = { r = 0.4, s = -0.05, t = 0.85, lift = 0.55 },
		III = { r = 0.4, s = -0.1, t = -0.1, lift = -0.12 },
	},
	lvh = {
		V2 = { r = 0.15, s = -1.15, t = 0.45 },
		V3 = { r = 0.35, s = -1, t = 0.4 },
		V5 = { r = 1.45, s = -0.1, t = -0.25, lift = -0.08 },
		I = { r = 1.1, s = -0.1, t = -0.15 },
	},
}

local SQUARE = 20 -- pixels
local SECOND = SQUARE * 5
local MILLIVOLT = SQUARE * 2
local PAPER = Color3.fromRGB(255, 244, 242)
local GRID = Color3.fromRGB(240, 170, 165)
local TRACE = Color3.fromRGB(30, 32, 40)

local EkgView = { width = 620, height = 330, stripHeight = 84 }

local function line(parent: Instance, from: Vector2, to: Vector2)
	local along = to - from
	local middle = (from + to) / 2
	Make.new("Frame", {
		Name = "Trace",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = TRACE,
		Position = UDim2.fromOffset(middle.X, middle.Y),
		Rotation = math.deg(math.atan2(along.Y, along.X)),
		Size = UDim2.fromOffset(along.Magnitude + 1, 2),
		ZIndex = 3,
		Parent = parent,
	})
end

local function beat(lead: Lead): { Point }
	local lift = lead.lift or 0
	return {
		{ 0, 0 },
		{ 0.04, 0.1 },
		{ 0.08, 0 },
		{ 0.15, 0 },
		{ 0.17, -0.05 },
		{ 0.2, lead.r },
		{ 0.23, lead.s },
		{ 0.25, lift },
		{ 0.32, lift + lead.t * 0.15 },
		{ 0.37, lead.t },
		{ 0.4, lead.t * 0.8 },
		{ 0.44, 0 },
	}
end

-- Draws one lead from `x`, for `width` pixels, around the height `y`.
local function trace(
	parent: Instance,
	lead: Lead,
	rhythm: string,
	pulse: number,
	x: number,
	y: number,
	width: number
)
	local change = (CHANGES[rhythm] or {})[lead.name]
	local shown: Lead = if change
		then { name = lead.name, r = change.r, s = change.s, t = change.t, lift = change.lift }
		else lead
	local points = beat(shown)
	local length = 60 / pulse
	local last = Vector2.new(x, y)
	local start = 0.06
	while start * SECOND < width do
		for _, point in points do
			local across = (start + point[1]) * SECOND
			if across > width then
				break
			end
			local spot = Vector2.new(x + across, y - point[2] * MILLIVOLT)
			line(parent, last, spot)
			last = spot
		end
		start += length
	end
	if last.X < x + width - 1 then
		line(parent, last, Vector2.new(x + width, y))
	end
	Make.new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.BuilderSansBold,
		Position = UDim2.fromOffset(x + 4, y - 50),
		Size = UDim2.fromOffset(40, 16),
		Text = lead.name,
		TextColor3 = TRACE,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		Parent = parent,
	})
end

local function paper(parent: Instance, width: number, height: number): any
	local view = Make.new("Frame", {
		Name = "Ecg",
		BackgroundColor3 = PAPER,
		ClipsDescendants = true,
		Size = UDim2.fromOffset(width, height),
		Parent = parent,
	}, { Make.corner(8) })
	-- Every second line of the small grid is left out, or it turns into a grey blur.
	for index = 1, width // (SQUARE / 2) do
		Make.new("Frame", {
			BackgroundColor3 = GRID,
			BackgroundTransparency = if index % 2 == 0 then 0.35 else 0.75,
			Position = UDim2.fromOffset(index * SQUARE / 2, 0),
			Size = UDim2.new(0, 1, 1, 0),
			Parent = view,
		})
	end
	for index = 1, height // (SQUARE / 2) do
		Make.new("Frame", {
			BackgroundColor3 = GRID,
			BackgroundTransparency = if index % 2 == 0 then 0.35 else 0.75,
			Position = UDim2.fromOffset(0, index * SQUARE / 2),
			Size = UDim2.new(1, 0, 0, 1),
			Parent = view,
		})
	end
	return view
end

-- The whole recording, `EkgView.width` by `EkgView.height` pixels.
function EkgView.render(parent: Instance, rhythm: string, pulse: number): any
	local view = paper(parent, EkgView.width, EkgView.height)
	local rowHeight = EkgView.height / 3
	local cell = EkgView.width / 3
	for index, lead in LEADS do
		local column = (index - 1) % 3
		local row = (index - 1) // 3
		trace(view, lead, rhythm, pulse, column * cell, (row + 0.62) * rowHeight, cell - 4)
	end
	trace(view, LEADS[2], rhythm, pulse, 0, 2.62 * rowHeight, EkgView.width)
	return view
end

-- One lead only, for a small preview. It shows the lead that has changed the most.
function EkgView.strip(parent: Instance, rhythm: string, pulse: number, width: number): any
	local view = paper(parent, width, EkgView.stripHeight)
	local lead = LEADS[if rhythm == "stemi" then 5 elseif rhythm == "lvh" then 6 else 2]
	trace(view, lead, rhythm, pulse, 0, EkgView.stripHeight * 0.72, width)
	return view
end

return EkgView
