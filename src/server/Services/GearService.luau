--!strict
-- Puts the lab coat, name badge and protective equipment on players' own avatars.
--
-- The pieces are welded to the character on the server, so every player sees them and
-- they follow all of Roblox's animations. The avatar's own hair, face, skin, clothes,
-- accessories, body shape and rig are never read, changed or removed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearCatalog = require(ReplicatedStorage.Shared.Gear.GearCatalog)

type Wearer = { items: { string }, title: string }

local FOLDER = "ClinicGear"
local COAT = "Coat"

local GearService = {}

local wearers: { [number]: Wearer } = {}

local function wearerOf(player: Player): Wearer
	local wearer = wearers[player.UserId]
	if not wearer then
		wearer = { items = {}, title = "" }
		wearers[player.UserId] = wearer
	end
	return wearer
end

local function badgeText(part: Part, player: Player, title: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 200
	gui.Parent = part
	for index, text in { player.DisplayName, title } do
		local label = Instance.new("TextLabel")
		label.Name = if index == 1 then "PlayerName" else "Rank"
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.05, if index == 1 then 0.06 else 0.55)
		label.Size = UDim2.fromScale(0.9, if index == 1 then 0.48 else 0.36)
		label.Font = if index == 1 then Enum.Font.BuilderSansBold else Enum.Font.BuilderSans
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextScaled = true
		label.Text = text
		label.Parent = gui
	end
end

local function attach(character: Model, folder: Instance, piece: GearCatalog.Piece): Part?
	local limb = character:FindFirstChild(piece.limb)
	local isR6 = false
	if not limb and piece.r6 then
		limb = character:FindFirstChild(piece.r6)
		isR6 = true
	end
	if not limb or not limb:IsA("BasePart") then
		return nil
	end
	-- Limb names such as "Head" exist on both rigs; only R6 has a part called Torso.
	isR6 = isR6 or character:FindFirstChild("Torso") ~= nil
	local scale = if isR6 and piece.r6Scale then piece.r6Scale else piece.scale
	local at = if isR6 and piece.r6At then piece.r6At else piece.at or Vector3.zero
	local turn = piece.turn or Vector3.zero

	local part = Instance.new("Part")
	part.Size = limb.Size * scale + (piece.add or Vector3.zero)
	part.Color = piece.color
	part.Material = Enum.Material.SmoothPlastic
	part.Shape = piece.shape or Enum.PartType.Block
	part.Transparency = piece.clear or 0
	part.Anchored = false
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true

	local offset = CFrame.new(limb.Size / 2 * at + (piece.shift or Vector3.zero))
		* CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z))
	part.CFrame = limb.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Part0 = limb
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
	part.Parent = folder
	return part
end

local function dress(player: Player, character: Model, name: string, pieces: { GearCatalog.Piece })
	local gear = character:FindFirstChild(FOLDER)
	if not gear then
		local created = Instance.new("Folder")
		created.Name = FOLDER
		created.Parent = character
		gear = created
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	for _, piece in pieces do
		local part = attach(character, folder, piece)
		if part and piece.badge then
			part.Name = "NameBadge"
			badgeText(part, player, wearerOf(player).title)
		end
	end
	folder.Parent = gear
end

local function undress(character: Model, name: string)
	local gear = character:FindFirstChild(FOLDER)
	local folder = if gear then gear:FindFirstChild(name) else nil
	if folder then
		folder:Destroy()
	end
end

-- Puts everything on again, for a new character or one whose body changed.
local function refresh(player: Player)
	local character = player.Character
	if not character then
		return
	end
	local old = character:FindFirstChild(FOLDER)
	if old then
		old:Destroy()
	end
	dress(player, character, COAT, GearCatalog.coat)
	for _, item in wearerOf(player).items do
		dress(player, character, item, GearCatalog.items[item])
	end
end

-- Makes the player wear exactly these items, on top of the coat.
function GearService.wear(player: Player, items: { string })
	local wearer = wearerOf(player)
	local before = wearer.items
	wearer.items = {}
	for _, item in items do
		if GearCatalog.items[item] then
			table.insert(wearer.items, item)
		end
	end
	local character = player.Character
	if not character then
		return
	end
	for _, item in before do
		if not table.find(wearer.items, item) then
			undress(character, item)
		end
	end
	for _, item in wearer.items do
		if not table.find(before, item) then
			dress(player, character, item, GearCatalog.items[item])
		end
	end
end

-- The rank under the player's name on the badge.
function GearService.setTitle(player: Player, title: string)
	local wearer = wearerOf(player)
	if wearer.title == title then
		return
	end
	wearer.title = title
	local character = player.Character
	if character then
		undress(character, COAT)
		dress(player, character, COAT, GearCatalog.coat)
	end
end

function GearService.watch(player: Player)
	-- The body gets its final size when the avatar has loaded.
	player.CharacterAppearanceLoaded:Connect(function()
		refresh(player)
	end)
	refresh(player)
end

function GearService.forget(player: Player)
	wearers[player.UserId] = nil
end

return GearService
