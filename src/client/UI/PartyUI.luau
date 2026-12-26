--!strict
-- Shifts of other players that can be joined, and the question the doctor gets.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClinicConfig = require(ReplicatedStorage.Shared.Clinic.ClinicConfig)
local Icons = require(ReplicatedStorage.Shared.UI.Icons)
local Locale = require(script.Parent.Parent.Controllers.Locale)
local Make = require(script.Parent.Make)
local Theme = require(script.Parent.UITheme)

export type Team = { id: number, name: string, shift: string, count: number }
export type Request = { id: number, name: string }

local PartyUI = {}

local function teamRow(team: Team, asked: boolean, order: number, onAsk: () -> ()): any
	local row = Make.new("Frame", {
		Name = `team_{team.id}`,
		BackgroundColor3 = Theme.raised,
		Size = UDim2.new(1, 0, 0, Theme.touch + 22),
		LayoutOrder = order,
	}, { Make.corner(), Make.padding(14, 0) })
	Icons.new("users", 28, Theme.accent, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Parent = row,
	})
	Make.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -230, 1, 0),
		Parent = row,
	}, {
		Make.list({ Padding = UDim.new(0, 2), VerticalAlignment = Enum.VerticalAlignment.Center }),
		Make.text(team.name, { Font = Theme.bold, LayoutOrder = 1 }),
		Make.text(`{Locale.get("shift_" .. team.shift)} · {team.count}/{ClinicConfig.teamMax}`, {
			TextSize = Theme.small,
			TextColor3 = Theme.muted,
			LayoutOrder = 2,
		}),
	})
	Make.button(
		Locale.get(if asked then "asked" else "askToJoin"),
		if asked then nil else "primary",
		if asked then nil else onAsk,
		{
			Name = "Ask",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(170, Theme.touch),
			Parent = row,
		}
	)
	return row
end

function PartyUI.render(
	parent: Instance,
	teams: { Team },
	asked: { [number]: boolean },
	onAsk: (number) -> (),
	onClose: () -> (),
	animate: boolean
)
	local window = Make.window(parent, "Teams", Vector2.new(680, 460), animate)
	Make.text(Locale.get("joinTeam"), { Font = Theme.bold, TextSize = 26, Parent = window })
	Make.closeButton(window, onClose)
	Make.text(Locale.get("teamInfo", ClinicConfig.teamBonus * 100), {
		TextColor3 = Theme.muted,
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, -70, 0, 0),
		Parent = window,
	})
	local list = Make.scroll({
		Name = "TeamList",
		Position = UDim2.fromOffset(0, 98),
		Size = UDim2.new(1, 0, 1, -98),
		Parent = window,
	}, {})
	if #teams == 0 then
		Make.text(Locale.get("noTeams"), { Name = "NoTeams", Parent = list })
	end
	for index, team in teams do
		teamRow(team, asked[team.id] == true, index, function()
			onAsk(team.id)
		end).Parent = list
	end
	if animate then
		Theme.stagger(list, 0.1)
	end
end

-- "Someone wants to help": a small card that leaves the view and the controls free.
function PartyUI.renderRequest(parent: Instance, request: Request, onAnswer: (boolean) -> ())
	local card = Make.panel({
		Name = "TeamRequest",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 144),
		Size = UDim2.fromOffset(470, 60 + Theme.touch),
		Parent = parent,
	}, { Make.padding(16, 10) })
	Make.text(Locale.get("wantsToJoin", request.name), {
		Font = Theme.bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = card,
	})
	for index, choice in { "decline", "accept" } do
		Make.button(Locale.get(choice), if index == 2 then "primary" else nil, function()
			onAnswer(index == 2)
		end, {
			Name = if index == 2 then "AcceptTeam" else "DeclineTeam",
			AnchorPoint = Vector2.new(index - 1, 1),
			Position = UDim2.fromScale(index - 1, 1),
			Size = UDim2.new(0.5, -5, 0, Theme.touch),
			Parent = card,
		})
	end
end

return PartyUI
