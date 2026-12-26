--!strict
-- Joining another player's shift: someone asks, and the doctor of that shift answers.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local Remotes = require(Shared.Remotes)

export type Team = { id: number, name: string, shift: string, count: number }

local PartyService = {}

type Request = { doctor: number, expiresAt: number }

local requests: { [number]: Request } = {} -- one for each player who asks
local askedAt: { [number]: { [number]: number } } = {} -- by player, then by doctor

local function notice(player: Player, id: string, en: string)
	Remotes.get("Notice"):FireClient(player, { ID = id, EN = en })
end

function PartyService.forget(player: Player)
	requests[player.UserId] = nil
end

-- When the player leaves the game.
function PartyService.leave(player: Player)
	PartyService.forget(player)
	askedAt[player.UserId] = nil
end

-- Tells everyone, or only `newcomer`, which shifts can still be joined. A team's id is
-- its doctor's.
function PartyService.announce(teams: { Team }, newcomer: Player?)
	for _, player in if newcomer then { newcomer } else Players:GetPlayers() do
		Remotes.get("TeamList"):FireClient(player, teams)
	end
end

-- `doctor` is nil when the shift is full or over.
function PartyService.ask(player: Player, doctor: Player?)
	if not doctor or doctor == player then
		notice(player, "Tim ini sudah penuh atau selesai.", "That team is full or has finished.")
		return
	end
	local now = Workspace:GetServerTimeNow()
	local open = requests[player.UserId]
	if open and open.doctor == doctor.UserId and now < open.expiresAt then
		return
	end
	-- Nobody can keep ringing at the same doctor, also not after a no.
	local times = askedAt[player.UserId] or {}
	askedAt[player.UserId] = times
	if now < (times[doctor.UserId] or 0) + ClinicConfig.teamRequestSeconds then
		notice(player, "Tunggu sebentar sebelum meminta lagi.", "Wait a moment before you ask again.")
		return
	end
	times[doctor.UserId] = now
	requests[player.UserId] = { doctor = doctor.UserId, expiresAt = now + ClinicConfig.teamRequestSeconds }
	Remotes.get("TeamRequest")
		:FireClient(doctor, player.UserId, player.DisplayName, ClinicConfig.teamRequestSeconds)
	notice(player, `Menunggu jawaban {doctor.DisplayName}.`, `Waiting for {doctor.DisplayName} to answer.`)
end

-- The doctor's answer. Returns the player to let in, if there is one.
function PartyService.answer(doctor: Player, askerId: any, accepted: any): Player?
	local request = if type(askerId) == "number" then requests[askerId] else nil
	if not request or request.doctor ~= doctor.UserId then
		return nil
	end
	requests[askerId] = nil
	local asker = Players:GetPlayerByUserId(askerId)
	if not asker or Workspace:GetServerTimeNow() > request.expiresAt then
		return nil
	elseif accepted ~= true then
		notice(asker, "Tim ini belum bisa menerimamu.", "The team could not take you this time.")
		return nil
	end
	return asker
end

return PartyService
