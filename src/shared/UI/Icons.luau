--!strict
-- Every icon in the interface, by the name of what it stands for.
--
-- The pictures are Lucide icons (ISC licence), from the sprite sheets that Latte
-- Softworks uploaded to Roblox for the "lucide" package (MIT licence). A sheet can be
-- slow, blocked or removed, so each icon starts as a small text badge and turns into the
-- picture only once Roblox reports that it has loaded. Nothing is ever an empty box.

export type Icon = { id: number, x: number, y: number, badge: string }

local CELL = Vector2.new(48, 48)

local registry: { [string]: Icon } = {
	wind = { id = 16898613869, x = 820, y = 857, badge = "NP" },
	bug = { id = 16898612819, x = 257, y = 967, badge = "TR" },
	heartPulse = { id = 16898613509, x = 771, y = 661, badge = "JT" },
	bone = { id = 16898612819, x = 869, y = 514, badge = "OR" },
	brain = { id = 16898612819, x = 967, y = 257, badge = "SR" },
	scale = { id = 16898613699, x = 404, y = 967, badge = "TB" },
	stethoscope = { id = 16898613777, x = 147, y = 967, badge = "PF" },
	droplet = { id = 16898613044, x = 820, y = 955, badge = "DR" },
	testTube = { id = 16898613869, x = 257, y = 820, badge = "GD" },
	activity = { id = 16898612629, x = 514, y = 771, badge = "EK" },
	scan = { id = 16898613699, x = 967, y = 196, badge = "RO" },
	flask = { id = 16898613353, x = 453, y = 820, badge = "LB" },
	siren = { id = 16898613777, x = 771, y = 147, badge = "GD" },
	pill = { id = 16898613699, x = 563, y = 820, badge = "OB" },
	refer = { id = 16898612629, x = 771, y = 404, badge = "RJ" },
	leaf = { id = 16898613509, x = 918, y = 661, badge = "IS" },
	droplets = { id = 16898613044, x = 967, y = 857, badge = "CR" },
	walk = { id = 16898613353, x = 918, y = 710, badge = "JL" },
	thermometer = { id = 16898613869, x = 869, y = 257, badge = "SH" },
	refresh = { id = 16898613699, x = 404, y = 869, badge = "MV" },
	shield = { id = 16898613777, x = 869, y = 0, badge = "AP" },
	shieldAlert = { id = 16898613777, x = 49, y = 771, badge = "AP" },
	shieldCheck = { id = 16898613777, x = 820, y = 257, badge = "AP" },
	chart = { id = 16898613044, x = 612, y = 771, badge = "CP" },
	language = { id = 16898613509, x = 771, y = 563, badge = "ID" },
	leave = { id = 16898613509, x = 820, y = 955, badge = "KL" },
	coins = { id = 16898613044, x = 869, y = 612, badge = "KN" },
	flame = { id = 16898613353, x = 967, y = 306, badge = "ST" },
	timer = { id = 16898613869, x = 918, y = 0, badge = "WK" },
	check = { id = 16898612819, x = 710, y = 869, badge = "OK" },
	close = { id = 16898613869, x = 869, y = 906, badge = "X" },
	heart = { id = 16898613509, x = 661, y = 771, badge = "NY" },
	search = { id = 16898613699, x = 918, y = 857, badge = "CR" },
	lock = { id = 16898613509, x = 918, y = 857, badge = "KC" },
	wave = { id = 16898613509, x = 563, y = 820, badge = "PG" },
	message = { id = 16898613613, x = 563, y = 820, badge = "TN" },
	hourglass = { id = 16898613509, x = 49, y = 918, badge = "TG" },
	sun = { id = 16898613777, x = 967, y = 453, badge = "PG" },
	infinity = { id = 16898613509, x = 661, y = 820, badge = "TB" },
	hospital = { id = 16898613509, x = 147, y = 820, badge = "RS" },
	academic = { id = 16898613509, x = 869, y = 0, badge = "AK" },
	next = { id = 16898612629, x = 453, y = 820, badge = ">" },
	back = { id = 16898612629, x = 98, y = 918, badge = "<" },
	play = { id = 16898613699, x = 918, y = 257, badge = "GO" },
	opened = { id = 16898612819, x = 196, y = 918, badge = "v" },
	closed = { id = 16898612819, x = 869, y = 759, badge = ">" },
	warning = { id = 16898613869, x = 967, y = 0, badge = "!" },
	users = { id = 16898613869, x = 967, y = 98, badge = "TM" },
	settings = { id = 16898613777, x = 771, y = 257, badge = "ST" },
	book = { id = 16898612819, x = 820, y = 355, badge = "BK" },
	music = { id = 16898613613, x = 967, y = 563, badge = "MS" },
	volume = { id = 16898613869, x = 771, y = 808, badge = "SU" },
	paint = { id = 16898613613, x = 147, y = 967, badge = "DD" },
	grid = { id = 16898613509, x = 98, y = 771, badge = "KP" },
	lamp = { id = 16898613509, x = 355, y = 918, badge = "MJ" },
	picture = { id = 16898613509, x = 306, y = 918, badge = "GB" },
	door = { id = 16898613044, x = 967, y = 759, badge = "RG" },
}

local Icons = { registry = registry }

local CHECK_SECONDS = 0.2

-- Icons whose picture has not loaded yet. Roblox does not report a change of IsLoaded, so
-- one loop looks at all of them, and stops when there is nothing left to wait for.
local waiting: { [ImageLabel]: TextLabel } = {}
local isWatching = false

local function watch()
	while next(waiting) do
		task.wait(CHECK_SECONDS)
		for picture, badge in table.clone(waiting) do
			if picture.IsLoaded then
				badge.Visible = false
				waiting[picture] = nil
			elseif not picture:FindFirstAncestorWhichIsA("LayerCollector") then
				waiting[picture] = nil -- its window has closed
			end
		end
	end
	isWatching = false
end

-- A square icon of `size` pixels in one colour. `props` go to its frame.
function Icons.new(name: string, size: number, color: Color3, props: { [string]: any }?): Frame
	local icon = registry[name]
	assert(icon, `Unknown icon "{name}"`)
	local frame: any = Instance.new("Frame")
	frame.Name = "Icon"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromOffset(size, size)

	local badge = Instance.new("TextLabel")
	badge.Name = "Badge"
	badge.BorderSizePixel = 0
	badge.BackgroundColor3 = color
	badge.BackgroundTransparency = 0.85
	badge.Size = UDim2.fromScale(1, 1)
	badge.Font = Enum.Font.BuilderSansBold
	badge.Text = icon.badge
	badge.TextColor3 = color
	badge.TextSize = math.max(9, math.floor(size * (if #icon.badge > 1 then 0.5 else 0.7)))
	badge.Parent = frame
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.28, 0)
	corner.Parent = badge

	local picture = Instance.new("ImageLabel")
	picture.Name = "Picture"
	picture.BackgroundTransparency = 1
	picture.Size = UDim2.fromScale(1, 1)
	picture.Image = `rbxassetid://{icon.id}`
	picture.ImageRectSize = CELL
	picture.ImageRectOffset = Vector2.new(icon.x, icon.y)
	picture.ImageColor3 = color
	picture.Parent = frame
	badge.Visible = not picture.IsLoaded
	if badge.Visible then
		waiting[picture] = badge
		if not isWatching then
			isWatching = true
			task.spawn(watch)
		end
	end

	for key, value in props or {} do
		if key ~= "Parent" then
			frame[key] = value
		end
	end
	if props and props.Parent then
		frame.Parent = props.Parent
	end
	return frame
end

-- Recolours an icon made by `Icons.new`.
function Icons.paint(frame: any, color: Color3)
	frame.Badge.BackgroundColor3 = color
	frame.Badge.TextColor3 = color
	frame.Picture.ImageColor3 = color
end

return Icons
