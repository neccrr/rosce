--!strict
-- The list of RemoteEvents. The server creates them, the client waits for them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "Remotes"

local Remotes = {}

Remotes.names = {
	-- client -> server
	"ClientReady", -- ()
	"StartSession", -- (mode, stationId?)
	"BeginStation", -- (), sent from inside the room
	"PerformAction", -- (action)
	"FinishStation", -- ()
	"NextStation", -- ()
	"LeaveSession", -- ()
	-- server -> client
	"LobbyState", -- (LobbyState)
	"GoToRoom", -- (mode, stationId, position, total)
	"StationStarted", -- (StationStart)
	"ActionResult", -- (ActionResult)
	"StationEnded", -- (ScoreCard, hasNext)
	"ExamReport", -- (ExamReport)
	"SessionEnded", -- ()
}

function Remotes.create()
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	for _, name in Remotes.names do
		local remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

function Remotes.get(name: string): RemoteEvent
	assert(table.find(Remotes.names, name), `Unknown remote "{name}"`)
	return ReplicatedStorage:WaitForChild(FOLDER_NAME):WaitForChild(name) :: RemoteEvent
end

return Remotes
