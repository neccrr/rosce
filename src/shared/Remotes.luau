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
	"ClinicStart", -- (shiftId, department?), all open departments without one
	"ClinicAction", -- (action), see HANDLERS in ShiftMachine
	"ClinicNext", -- (), after a patient's summary
	"ClinicLeave", -- ()
	"TeamAsk", -- (doctor's user id), to join that shift
	"TeamAnswer", -- (user id of who asked, accepted), from the doctor
	"RoomClaim", -- (room id)
	"RoomDecorate", -- (slot, item?), buys the item the first time
	"SaveSetting", -- (name, value)
	-- server -> client
	"LobbyState", -- (LobbyState)
	"GoToRoom", -- (mode, stationId, position, total)
	"StationStarted", -- (StationStart)
	"ActionResult", -- (ActionResult)
	"StationEnded", -- (ScoreCard, hasNext)
	"ExamReport", -- (ExamReport)
	"SessionEnded", -- ()
	"ClinicState", -- (Snapshot?, Outcome?), nil when the shift is over
	"ClinicProfile", -- (Profile, open departments, whether the saved progress has loaded)
	"TeamList", -- ({ Team }), shifts that can be joined
	"TeamRequest", -- (user id, name, seconds to answer)
	"Notice", -- (Text), a short message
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
