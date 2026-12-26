--!strict
-- What the building shows about the game: the light over each exam room, the queue board
-- and the wall of top doctors. A part changes only when its text or colour does, so
-- nothing is sent to the players for a board that stays the same.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Build = require(Shared.Body.Build)
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(Shared.Clinic.ClinicConfig)
local ProfileService = require(script.Parent.ProfileService)
local Progress = require(Shared.Clinic.Progress)

export type Visit = { room: string, patient: string, isWaiting: boolean }

type Room = { name: string, model: Instance, light: BasePart, id: string }
type Doctor = { name: string, xp: number }
type Board = { labels: { TextLabel } }

local TOP = 5

local colors = Build.colors
local rooms: { Room } = {}
local queue: Board
local fame: Board

local LobbyService = {}

local function open(part: Part, lines: number): Board
	Build.sign(part, table.create(lines, ""), colors.screen)
	local labels: { TextLabel } = {}
	for _, item in (part :: any).SurfaceGui:GetChildren() do
		table.insert(labels, item)
	end
	return { labels = labels }
end

local function write(board: Board, lines: { string })
	for index, label in board.labels do
		local text = lines[index] or ""
		if label.Text ~= text then
			label.Text = text
		end
	end
end

function LobbyService.start()
	local building = (Workspace :: any).OsceWorld.Building
	for index, room in Choices.rooms do
		if table.find(ClinicConfig.consultRooms, room.id) then
			local model = building[`Clinic{index}`]
			table.insert(
				rooms,
				{ id = room.id, name = room.name.ID, model = model, light = model.StatusLight }
			)
		end
	end
	queue = open(building.QueueBoard, #rooms + 1)
	fame = open(building.FameBoard, TOP)
	LobbyService.show({})
end

local function showRooms(visits: { Visit })
	local lines = { "Antrean / Queue" }
	for _, room in rooms do
		local color, state = colors.free, "kosong"
		if room.model:GetAttribute("Owner") then
			color, state = colors.used, "dipakai"
		end
		for _, visit in visits do
			-- A waiting patient counts more than one who is being seen.
			if visit.room == room.id and color ~= colors.waiting then
				color = if visit.isWaiting then colors.waiting else colors.used
				state = if visit.isWaiting then `{visit.patient} menunggu` else `{visit.patient} diperiksa`
			end
		end
		if room.light.Color ~= color then
			room.light.Color = color
		end
		table.insert(lines, `{room.name}: {state}`)
	end
	write(queue, lines)
end

-- The players on this server with the most experience.
local function showDoctors()
	local doctors: { Doctor } = {}
	for _, player in Players:GetPlayers() do
		table.insert(doctors, { name = player.DisplayName, xp = ProfileService.get(player.UserId).xp })
	end
	table.sort(doctors, function(a: Doctor, b: Doctor)
		return a.xp > b.xp or (a.xp == b.xp and a.name < b.name)
	end)
	local lines = {}
	for index = 1, math.min(TOP, #doctors) do
		local doctor = doctors[index]
		local title = ClinicConfig.ranks[Progress.rank(doctor.xp)].title.ID
		lines[index] = `{index}. dr. {doctor.name}, {title}, {doctor.xp} XP`
	end
	write(fame, lines)
end

function LobbyService.show(visits: { Visit })
	showRooms(visits)
	showDoctors()
end

return LobbyService
