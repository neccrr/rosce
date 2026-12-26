--!strict
-- The decoration shop for the player's own exam room. Everything has a small 3D picture
-- made from the same parts that go into the room.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Decor = require(Shared.Content.Decor)
local DecorBuilder = require(Shared.Clinic.DecorBuilder)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.UITheme)

export type Actions = {
	close: () -> (),
	choose: (slot: string) -> (),
	put: (slot: string, item: string?) -> (),
	claim: () -> (), -- the first free room
}
type Profile = { coins: number, owned: { [string]: boolean }, room: { [string]: string } }

local DecorUI = {}

local function picture(slot: Decor.Slot, item: Decor.Item): any
	local view = Make.new("ViewportFrame", {
		Name = "Picture",
		BackgroundColor3 = Theme.raised,
		Size = UDim2.new(1, 0, 1, -Theme.touch - 38),
		Ambient = Color3.fromRGB(190, 196, 204),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -1, 1.4),
	}, { Make.corner() })
	DecorBuilder.build(view, item, CFrame.new())
	local camera = Make.new("Camera", {
		CFrame = CFrame.lookAt(slot.eye, slot.look),
		FieldOfView = 40,
		Parent = view,
	})
	view.CurrentCamera = camera
	return view
end

local function itemCard(
	slot: Decor.Slot,
	item: Decor.Item,
	profile: Profile,
	order: number,
	actions: Actions
): any
	local owned = profile.owned[item.id] == true
	local placed = profile.room[slot.id] == item.id
	local affordable = owned or profile.coins >= item.price
	local card = Make.new("Frame", {
		Name = "card_" .. item.id,
		BackgroundColor3 = if placed then Theme.accentSoft else Theme.surface,
		LayoutOrder = order,
	}, {
		Make.corner(),
		Make.stroke(if placed then Theme.accent else nil),
		Make.padding(8),
		picture(slot, item),
	})
	Make.text(Locale.pick(item.name), {
		Font = Theme.bold,
		TextSize = Theme.small,
		AutomaticSize = Enum.AutomaticSize.None,
		TextYAlignment = Enum.TextYAlignment.Center,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 4, 1, -Theme.touch - 4),
		Size = UDim2.new(1, -8, 0, 28),
		Parent = card,
	})
	local settings = {
		Name = "item_" .. item.id,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, Theme.touch),
		TextSize = Theme.small,
		Parent = card,
	}
	if placed then
		Make.iconButton("check", Locale.get("takeAway"), nil, function()
			actions.put(slot.id, nil)
		end, settings)
	elseif owned then
		Make.button(Locale.get("putThere"), "primary", function()
			actions.put(slot.id, item.id)
		end, settings)
	else
		Make.iconButton(
			if affordable then "coins" else "lock",
			`{item.price}`,
			if affordable then "primary" else nil,
			if affordable
				then function()
					actions.put(slot.id, item.id)
				end
				else nil,
			settings
		)
	end
	return card
end

-- `room` is the name of the player's room, or nil without one.
function DecorUI.render(
	parent: Instance,
	profile: Profile,
	room: string?,
	chosen: string,
	actions: Actions,
	animate: boolean
)
	local window = Make.window(parent, "Decorate", Vector2.new(940, 600), animate)
	Make.text(if room then `{Locale.get("myRoom")} · {room}` else Locale.get("myRoom"), {
		Font = Theme.bold,
		TextSize = 26,
		Size = UDim2.new(1, -220, 0, 0),
		Parent = window,
	})
	Make.tagged("coins", `{profile.coins}`, Theme.warnText, Theme.heading, {
		Name = "Coins",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -62, 0, 0),
		Size = UDim2.fromOffset(0, Theme.touch),
		Parent = window,
	})
	Make.closeButton(window, actions.close)

	if not room then
		Make.text(Locale.get("roomInfo"), { Position = UDim2.fromOffset(0, 70), Parent = window })
		Make.iconButton("door", Locale.get("claimRoom"), "primary", actions.claim, {
			Name = "ClaimRoom",
			Position = UDim2.fromOffset(0, 150),
			Size = UDim2.fromOffset(300, 54),
			Parent = window,
		})
		return
	end

	local tabs = Theme.tap(50)
	local top = Theme.touch + tabs + 22
	local bar = Make.new("Frame", {
		Name = "Slots",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, Theme.touch + 10),
		Size = UDim2.new(1, 0, 0, tabs),
		Parent = window,
	}, { Make.list({ FillDirection = Enum.FillDirection.Horizontal }) })
	for index, slot in Decor.slots do
		local isChosen = slot.id == chosen
		Make.iconButton(slot.icon, Locale.pick(slot.name), if isChosen then "primary" else nil, function()
			actions.choose(slot.id)
		end, {
			Name = "slot_" .. slot.id,
			LayoutOrder = index,
			Size = UDim2.new(1 / #Decor.slots, -7, 1, 0),
			Parent = bar,
		})
	end
	local slot = Decor.slot(chosen) :: Decor.Slot
	local grid = Make.new("Frame", {
		Name = "Items",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(2, top),
		Size = UDim2.new(1, -4, 1, -top - 2),
		Parent = window,
	}, {
		Make.new("UIGridLayout", {
			CellSize = UDim2.new(1 / #slot.items, -9, 1, 0),
			CellPadding = UDim2.fromOffset(12, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for index, item in slot.items do
		itemCard(slot, item, profile, index, actions).Parent = grid
	end
	if animate then
		Theme.stagger(grid, 0.1)
	end
end

return DecorUI
