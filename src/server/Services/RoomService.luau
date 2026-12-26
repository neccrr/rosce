--!strict
-- Exam rooms that belong to a player: claimed for free, one each, decorated with coins,
-- and free again when the player leaves the game.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Decor = require(Shared.Content.Decor)
local DecorBuilder = require(Shared.Clinic.DecorBuilder)
local ProfileService = require(script.Parent.ProfileService)
local Types = require(Shared.Types)

local RoomService = {}

local owners: { [string]: Player } = {}

local taken = { ID = "Ruang ini sudah dipakai dokter lain.", EN = "Another doctor has this room." }
local claimed = { ID = "Ruang ini sekarang milikmu.", EN = "This room is yours now." }
local noRoom = { ID = "Pilih ruang periksa dulu.", EN = "Claim an exam room first." }
local tooFewCoins = { ID = "Koinmu belum cukup.", EN = "You do not have enough coins." }

local function modelOf(id: string): Instance
	for index, room in Choices.rooms do
		if room.id == id then
			return (Workspace :: any).OsceWorld.Building[`Clinic{index}`]
		end
	end
	error(`There is no room "{id}"`)
end

function RoomService.of(player: Player): string?
	for id, owner in owners do
		if owner == player then
			return id
		end
	end
	return nil
end

-- Puts the owner's name and decorations in a room, or takes them away.
local function dress(id: string)
	local model = modelOf(id)
	local owner = owners[id]
	model:SetAttribute("Owner", if owner then owner.UserId else nil)
	local plate = (model :: any).Furniture.OwnerPlate :: Part
	plate:ClearAllChildren()
	Build.sign(
		plate,
		if owner then { `dr. {owner.DisplayName}` } else { "Ruang kosong", "Free room" },
		Build.colors.paper
	)
	local old = model:FindFirstChild("Decorations")
	if old then
		old:Destroy()
	end
	if not owner then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Decorations"
	local chosen = ProfileService.get(owner.UserId).room
	for _, slot in Decor.slots do
		local item = Decor.item(slot, chosen[slot.id])
		if item then
			DecorBuilder.build(folder, item, model:GetAttribute("Frame") :: CFrame * slot.frame)
		end
	end
	folder.Parent = model
end

function RoomService.start()
	for _, id in ClinicConfig.consultRooms do
		dress(id)
	end
end

function RoomService.release(player: Player)
	local id = RoomService.of(player)
	if id then
		owners[id] = nil
		dress(id)
	end
end

function RoomService.claim(player: Player, id: any): (boolean, Types.Text?)
	if not table.find(ClinicConfig.consultRooms, id) then
		return false, nil
	elseif owners[id] then
		return owners[id] == player, if owners[id] == player then nil else taken
	end
	RoomService.release(player)
	owners[id] = player
	dress(id)
	return true, claimed
end

-- The player's own room, or the first free one, which becomes theirs. Nil when full.
function RoomService.assign(player: Player): string?
	local own = RoomService.of(player)
	if own then
		return own
	end
	for _, id in ClinicConfig.consultRooms do
		if not owners[id] then
			RoomService.claim(player, id)
			return id
		end
	end
	return nil
end

-- Puts a decoration in its place, and buys it the first time. `item` nil takes away
-- what is there. `onRefused` runs later if the purchase does not go through after all.
function RoomService.decorate(
	player: Player,
	slotId: any,
	itemId: any,
	onRefused: (Types.Text) -> ()
): (boolean, Types.Text?)
	local slot = Decor.slot(slotId)
	local room = RoomService.of(player)
	if not slot then
		return false, nil
	elseif not room then
		return false, noRoom
	end
	local item = Decor.item(slot, itemId)
	if itemId ~= nil and not item then
		return false, nil
	end
	local function refuse()
		if item and ProfileService.get(player.UserId).room[slot.id] == item.id then
			ProfileService.choose(player.UserId, "room", slot.id, "")
		end
		local current = RoomService.of(player)
		if current then
			dress(current)
		end
		onRefused(tooFewCoins)
	end
	if item and not ProfileService.buy(player.UserId, item.id, item.price, refuse) then
		return false, tooFewCoins
	end
	ProfileService.choose(player.UserId, "room", slot.id, if item then item.id else "")
	dress(room)
	return true, nil
end

return RoomService
