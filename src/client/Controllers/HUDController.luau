--!strict
-- What stays on screen while walking: two slim pills, the next step and a small dock.
-- The parts are made once and then updated, so numbers can count and bars can move.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Client = script.Parent.Parent
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Icons = require(Shared.UI.Icons)
local Locale = require(script.Parent.Locale)
local Make = require(Client.UI.Make)
local Progress = require(Shared.Clinic.Progress)
local ShiftMachine = require(Shared.Clinic.ShiftMachine)
local Theme = require(Client.UI.UITheme)

export type Profile = { xp: number, coins: number }
export type Actions = { chart: () -> (), codex: () -> (), settings: () -> (), leave: () -> () }

local HUDController = {}
HUDController.__index = HUDController

export type HUD = typeof(setmetatable(
	{} :: {
		root: any,
		rank: any,
		fill: any,
		coins: any,
		shift: any,
		lives: any,
		streak: any,
		goal: any,
		stage: any,
		clock: any,
		team: any,
		toast: any,
		toastHome: UDim2,
		dock: any,
		pills: any,
		hasClock: boolean,
		isCovered: boolean, -- a window that fills the screen is open
		shown: Profile?,
		streakShown: number,
		isFolded: boolean, -- the next step shows only its number
		toastCount: number,
	},
	HUDController
))

local TOAST_SECONDS = 5
local LOW_TIME = 60
local HOT_STREAK = 3 -- from here the streak is on fire

local function label(text: string, props: { [string]: any }): any
	local settings: { [string]: any } = {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		TextWrapped = false,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = Theme.bold,
		TextSize = Theme.small,
	}
	for name, value in props do
		settings[name] = value
	end
	return Make.text(text, settings)
end

local function chip(name: string, order: number, children: { any }): any
	local frame = Make.new("Frame", {
		Name = name,
		LayoutOrder = order,
		BackgroundColor3 = Theme.surface,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 38),
	}, {
		Make.padding(16, 0),
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 10),
		}),
	})
	Theme.corner(frame, Theme.pill)
	Theme.stroke(frame)
	for _, child in children do
		child.Parent = frame
	end
	return frame
end

-- A number with its icon. The label inside is called "Label".
local function counter(name: string, icon: string, color: Color3, order: number): any
	return Make.tagged(icon, "", color, Theme.small, { Name = name, LayoutOrder = order })
end

function HUDController.new(root: any, actions: Actions): HUD
	local rank = label("", { Name = "Rank", LayoutOrder = 1 })
	local fill = Make.new("Frame", {
		BackgroundColor3 = Theme.sky,
		Size = UDim2.fromScale(0, 1),
	}, { Make.corner(Theme.pill) })
	local track = Make.new("Frame", {
		LayoutOrder = 2,
		BackgroundColor3 = Theme.line,
		Size = UDim2.fromOffset(84, 8),
	}, { Make.corner(Theme.pill), fill })
	local coins = counter("Coins", "coins", Theme.warnText, 3)
	local shift = label("", { Name = "Patients", LayoutOrder = 1 })
	local lives = counter("Lives", "heart", Theme.badText, 2)
	local streak = counter("Streak", "flame", Theme.warnText, 3)
	local clock = counter("Clock", "timer", Theme.ink, 5)
	local team = counter("Team", "users", Theme.accent, 4)

	local pills = Make.new("Frame", {
		Name = "Pills",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 4),
		Size = UDim2.new(1, 0, 0, 38),
		Parent = root,
	}, {
		Make.list({
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		chip("PlayerPill", 1, { rank, track, coins }),
		chip("ShiftPill", 2, { shift, lives, streak, team, clock }),
	})

	local stage = Make.pill("", Theme.accentSoft, Theme.accent, { Name = "Stage", LayoutOrder = 1 })
	local goal = label("", { Name = "Goal", LayoutOrder = 2, TextSize = Theme.body })
	-- Tapping it folds the text away, for a clear view.
	local banner = Make.button("", nil, function() end, {
		Name = "Objective",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 50),
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, Theme.touch),
		Parent = root,
	})
	banner:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, Theme.pill)
	Make.padding(16, 0).Parent = banner
	Make.list({
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
	}).Parent =
		banner
	stage.Parent = banner
	goal.Parent = banner
	local arrows = {
		opened = Icons.new("opened", 16, Theme.muted, { LayoutOrder = 3, Parent = banner }),
		closed = Icons.new("closed", 16, Theme.muted, { LayoutOrder = 3, Visible = false, Parent = banner }),
	}

	local toastHome = UDim2.new(0.5, 0, 0, 60 + Theme.touch)
	local toast = label("", {
		Name = "Toast",
		Visible = false,
		BackgroundTransparency = 0,
		BackgroundColor3 = Theme.warnSoft,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = toastHome,
		Size = UDim2.fromOffset(0, 38),
		ZIndex = 50, -- over an open window
		Parent = root,
	})
	Theme.corner(toast, Theme.pill)
	Make.padding(18, 0).Parent = toast

	-- At the left edge: under the chat, and above the thumbstick on a touch screen.
	local side = math.max(52, Theme.touch)
	local isTouch = Theme.touch > 44
	local dock = Make.new("Frame", {
		Name = "Dock",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, if isTouch then 0 else 0.5),
		Position = if isTouch then UDim2.fromOffset(10, 4) else UDim2.new(0, 10, 0.62, 0),
		Size = UDim2.fromOffset(side, side * 4 + Theme.gap * 3),
		Parent = root,
	}, { Make.list() })
	local function dockButton(name: string, icon: string, order: number, onActivated: () -> ())
		local button = Make.button("", nil, onActivated, {
			Name = name,
			LayoutOrder = order,
			Size = UDim2.fromOffset(side, side),
			Parent = dock,
		})
		Icons.new(icon, 26, Theme.accent, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Parent = button,
		})
	end
	dockButton("Chart", "chart", 1, actions.chart)
	dockButton("Codex", "book", 2, actions.codex)
	dockButton("OpenSettings", "settings", 3, actions.settings)
	dockButton("LeaveShift", "leave", 4, actions.leave)

	local self: HUD = setmetatable({
		root = root,
		rank = rank,
		fill = fill,
		coins = coins,
		shift = shift,
		lives = lives,
		streak = streak,
		goal = goal,
		stage = stage,
		clock = clock,
		team = team,
		toast = toast,
		toastHome = toastHome,
		dock = dock,
		pills = pills,
		hasClock = false,
		isCovered = false,
		shown = nil :: Profile?,
		streakShown = 0,
		isFolded = false,
		toastCount = 0,
	}, HUDController)
	banner.Activated:Connect(function()
		self.isFolded = not self.isFolded
		goal.Visible = not self.isFolded
		arrows.opened.Visible = not self.isFolded
		arrows.closed.Visible = self.isFolded
		Theme.pop(banner, 0.92)
	end)
	return self
end

local function floating(self: HUD, text: string, color: Color3, x: number)
	local float = label(text, {
		Name = "Float",
		TextSize = Theme.heading,
		TextColor3 = color,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, x, 0, 60),
		Size = UDim2.fromOffset(0, 26),
		ZIndex = 60,
		Parent = self.root,
	})
	Theme.float(float)
end

-- Counts the coins up and moves the XP bar.
function HUDController.setProfile(self: HUD, profile: Profile)
	local before = self.shown
	self.shown = { xp = profile.xp, coins = profile.coins }
	local index, share = Progress.rank(profile.xp)
	self.rank.Text = Locale.pick(ClinicConfig.ranks[index].title)
	Theme.play(self.fill, Theme.motion.fill, { Size = UDim2.fromScale(share, 1) })
	if not before or profile.coins <= before.coins then
		self.coins.Label.Text = `{profile.coins}`
		return
	end
	floating(self, `+{profile.xp - before.xp} XP`, Theme.skyText, -260)
	floating(self, Locale.get("plusCoins", profile.coins - before.coins), Theme.warnText, 260)
	Theme.pop(self.coins)
	Theme.count(self.coins, before.coins, profile.coins, function(coins)
		self.coins.Label.Text = `{coins}`
	end)
end

function HUDController.setSnapshot(self: HUD, snapshot: ShiftMachine.Snapshot, goalText: string)
	self.shift.Text = if snapshot.total
		then Locale.get("patientOf", snapshot.number, snapshot.total)
		else Locale.get("patientLives", snapshot.number)
	self.lives.Visible = snapshot.lives ~= nil
	self.lives.Label.Text = `{snapshot.lives or 0}`
	self.streak.Label.Text = `{snapshot.streak}`
	if snapshot.streak ~= self.streakShown then
		local isHot = snapshot.streak >= HOT_STREAK
		local color = if isHot then Theme.bad elseif snapshot.streak > 0 then Theme.warnText else Theme.muted
		self.streak.Label.TextColor3 = color
		Icons.paint(self.streak.Icon, color)
		if snapshot.streak > self.streakShown then
			Theme.pop(self.streak, if isHot then 1.6 else 1.3)
		end
		self.streakShown = snapshot.streak
	end
	self.team.Visible = #snapshot.team > 1
	self.team.Label.Text = `{Locale.get("role_" .. snapshot.role)} · {#snapshot.team}`
	local stages = snapshot.stages
	self.goal.Parent.Visible = stages ~= nil and not self.isCovered
	if stages then
		self.stage.Text =
			`{snapshot.stagePosition}/{#stages} {Locale.get("stage_" .. (snapshot.stage or ""))}`
		if self.goal.Text ~= goalText then
			self.goal.Text = goalText
			Theme.pop(self.goal.Parent, 1.06)
		end
	end
end

local function showPills(self: HUD)
	self.pills.Visible = self.hasClock or not self.isCovered
	self.pills.PlayerPill.Visible = not self.isCovered
end

-- Makes room for a window that fills the screen, such as the patient tablet. Only a
-- running clock stays in view, and the message line.
function HUDController.setCovered(self: HUD, isCovered: boolean)
	self.isCovered = isCovered
	self.dock.Visible = not isCovered
	showPills(self)
end

function HUDController.setClock(self: HUD, secondsLeft: number?)
	self.clock.Visible = secondsLeft ~= nil
	if self.hasClock ~= (secondsLeft ~= nil) then
		self.hasClock = secondsLeft ~= nil
		showPills(self)
	end
	local text = if secondsLeft then Make.clock(secondsLeft) else ""
	if secondsLeft and self.clock.Label.Text ~= text then
		local color = if secondsLeft <= LOW_TIME then Theme.badText else Theme.ink
		self.clock.Label.Text = text
		self.clock.Label.TextColor3 = color
		Icons.paint(self.clock.Icon, color)
	end
end

-- Puts a red dot with a pulse on a button of the dock, or takes it away.
function HUDController.setUnread(self: HUD, name: string, unread: boolean)
	local button = self.dock[name]
	local dot = button:FindFirstChild("Dot")
	if dot and not unread then
		dot:Destroy()
	elseif unread and not dot then
		local new = Make.new("Frame", {
			Name = "Dot",
			BackgroundColor3 = Theme.bad,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -6, 0, 6),
			Size = UDim2.fromOffset(14, 14),
			Parent = button,
		}, { Make.corner(Theme.pill) })
		local pulse = Make.new("Frame", {
			Name = "Pulse",
			BackgroundColor3 = Theme.bad,
			BackgroundTransparency = 0.4,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			Parent = new,
		}, { Make.corner(Theme.pill) })
		Theme.loop(pulse, Theme.motion.pulse, {
			Size = UDim2.fromScale(2.4, 2.4),
			BackgroundTransparency = 1,
		})
		Theme.pop(new, 0.2)
	end
end

function HUDController.setConfirming(self: HUD, confirming: boolean)
	self.dock.LeaveShift.BackgroundColor3 = if confirming then Theme.badSoft else Theme.surface
end

function HUDController.notify(self: HUD, text: string)
	self.toastCount += 1
	local count = self.toastCount
	self.toast.Text = text
	self.toast.Visible = true
	self.toast.Position = self.toastHome - UDim2.fromOffset(0, 24)
	Theme.play(self.toast, Theme.motion.spring, { Position = self.toastHome })
	task.delay(TOAST_SECONDS, function()
		if self.toastCount == count then
			self.toast.Visible = false
		end
	end)
end

return HUDController
