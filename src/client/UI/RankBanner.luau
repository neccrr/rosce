--!strict
-- The banner for a new rank. It comes in at the top, stays a moment and leaves by itself.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.UI.Icons)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.UITheme)

local STAY_SECONDS = 4.5
local HOME = UDim2.new(0.5, 0, 0, 2)

local RankBanner = {}

-- `opened` names the departments that the new rank opens.
function RankBanner.show(parent: Instance, title: string, opened: { string })
	local old = parent:FindFirstChild("RankBanner")
	if old then
		old:Destroy()
	end
	local banner = Make.new("CanvasGroup", {
		Name = "RankBanner",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = HOME,
		Size = UDim2.fromOffset(480, 88),
		BackgroundColor3 = Theme.accent,
		ZIndex = 5,
		Parent = parent,
	}, { Make.corner(Theme.panelRadius), Make.padding(18, 8) })
	local medal = Make.new("Frame", {
		Name = "Medal",
		BackgroundColor3 = Theme.surface,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 34, 0.5, 0),
		Size = UDim2.fromOffset(64, 64),
		Parent = banner,
	}, { Make.corner(Theme.pill) })
	Icons.new("academic", 36, Theme.accent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Parent = medal,
	})
	local lines = Make.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(84, 0),
		Size = UDim2.new(1, -84, 1, 0),
		Parent = banner,
	}, { Make.list({ Padding = UDim.new(0, 1), VerticalAlignment = Enum.VerticalAlignment.Center }) })
	local function line(text: string, order: number, size: number, font: Enum.Font)
		Make.text(text, {
			Font = font,
			TextSize = size,
			TextColor3 = Theme.onAccent,
			LayoutOrder = order,
			Parent = lines,
		})
	end
	line(Locale.get("rankUp"), 1, Theme.small, Theme.medium)
	line(title, 2, 26, Theme.bold)
	if #opened > 0 then
		line(Locale.get("nowOpen", table.concat(opened, ", ")), 3, Theme.small, Theme.medium)
	end

	banner.Position = HOME - UDim2.fromOffset(0, 70)
	banner.GroupTransparency = 1
	Theme.play(banner, Theme.motion.spring, { Position = HOME, GroupTransparency = 0 })
	Theme.pop(medal, 0.2, 0.2)
	task.delay(STAY_SECONDS, function()
		if banner.Parent then
			Theme.close(banner)
		end
	end)
end

return RankBanner
