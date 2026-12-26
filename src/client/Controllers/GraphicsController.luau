--!strict
-- What this player's device draws: the full look or the lighter one for phones, and the
-- blurred, darker edges around an open window.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Client = script.Parent.Parent
local Make = require(Client.UI.Make)
local Theme = require(Client.UI.UITheme)

local BLUR = 10
local EDGE = 0.28 -- how far the dark edges reach into the screen
local EDGE_CLEAR = 0.45
local SAVER_SUN = 0.25 -- looks as bright indoors as the full sun does with shadows

local GraphicsController = {}

-- Phones and tablets start with the lighter look.
local isSaver = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local sources: { [string]: boolean } = {} -- who has a window open
local isFocused = false
local blur: any = nil
local vignette: any = nil
local shadowLamps: { any } = {}
local sun = 2 -- the full look, read from Lighting at the start

-- Four soft strips instead of a picture, so nothing can fail to load.
local function build()
	blur = Make.new("BlurEffect", { Name = "WindowBlur", Size = 0, Enabled = false, Parent = Lighting })
	local gui = Make.new("ScreenGui", {
		Name = "Vignette",
		DisplayOrder = -1, -- under every window
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
	vignette = Make.new("CanvasGroup", {
		Name = "Edges",
		BackgroundTransparency = 1,
		GroupTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		Parent = gui,
	})
	local function strip(name: string, size: UDim2, corner: Vector2, turn: number)
		Make.new("Frame", {
			Name = name,
			BackgroundColor3 = Theme.shade,
			AnchorPoint = corner,
			Position = UDim2.fromScale(corner.X, corner.Y),
			Size = size,
			Parent = vignette,
		}, {
			Make.new("UIGradient", { Rotation = turn, Transparency = NumberSequence.new(EDGE_CLEAR, 1) }),
		})
	end
	local wide, high = UDim2.fromScale(1, EDGE), UDim2.fromScale(EDGE, 1)
	strip("Top", wide, Vector2.zero, 90)
	strip("Bottom", wide, Vector2.new(0, 1), -90)
	strip("Left", high, Vector2.zero, 0)
	strip("Right", high, Vector2.new(1, 0), 180)
end

local function update()
	local info = Theme.motion.window
	local wanted = isFocused and not isSaver
	if wanted then
		blur.Enabled = true
	end
	Theme.play(blur, info, { Size = if wanted then BLUR else 0 })
	if isFocused then
		vignette.Visible = true
	end
	Theme.play(vignette, info, { GroupTransparency = if isFocused then 0 else 1 })
	-- What cannot be seen should not cost anything either.
	task.delay(info.Time, function()
		blur.Enabled = isFocused and not isSaver
		vignette.Visible = isFocused
	end)
end

-- `source` has a window open, or has closed it.
function GraphicsController.focus(source: string, isOpen: boolean)
	sources[source] = isOpen or nil
	local new = next(sources) ~= nil
	if new ~= isFocused then
		isFocused = new
		update()
	end
end

function GraphicsController.isSaver(): boolean
	return isSaver
end

function GraphicsController.setSaver(on: boolean)
	isSaver = on
	-- Without shadows the sun shines through the roof, so it has to be much weaker.
	Lighting.GlobalShadows = not on
	Lighting.Brightness = if on then SAVER_SUN else sun
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then
		bloom.Enabled = not on
	end
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	local clouds: any = if terrain then terrain:FindFirstChildOfClass("Clouds") else nil
	if clouds then
		clouds.Enabled = not on
	end
	for _, lamp in shadowLamps do
		lamp.Shadows = not on
	end
	update()
end

function GraphicsController.start()
	build()
	local world = Workspace:WaitForChild("OsceWorld")
	sun = Lighting.Brightness
	for _, item in world:GetDescendants() do
		if item:IsA("Light") and item.Shadows then
			table.insert(shadowLamps, item)
		end
	end
	GraphicsController.setSaver(isSaver)
end

return GraphicsController
