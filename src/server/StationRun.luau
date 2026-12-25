--!strict
-- One player's attempt at one station. The server alone decides every result.
-- Uses no Roblox services besides module lookup, so tests can drive it directly.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local ActionCheck = require(Shared.Logic.ActionCheck)
local Config = require(Shared.Config)
local ContentIndex = require(Shared.Logic.ContentIndex)
local Handler = require(script.Parent.Stations.Handler)
local Scoring = require(Shared.Logic.Scoring)
local Types = require(Shared.Types)

local StationRun = {}
StationRun.__index = StationRun

export type StationRun = typeof(setmetatable(
	{} :: {
		checklist: Types.Checklist,
		case: Types.Case,
		mode: Types.Mode,
		scoring: Scoring.Run,
		state: Handler.State,
		startedAt: number,
		timeLimit: number?,
	},
	StationRun
))

function StationRun.new(
	station: string,
	case: Types.Case,
	mode: Types.Mode,
	random: Handler.Random,
	now: number
): StationRun
	local checklist = ContentIndex.resolve(station, case)
	return setmetatable({
		checklist = checklist,
		case = case,
		mode = mode,
		scoring = Scoring.newRun(checklist.steps),
		state = Handler.newState(checklist, case, random),
		startedAt = now,
		timeLimit = if mode == "Exam" then checklist.timeLimit or Config.defaultTimeLimit else nil,
	}, StationRun)
end

function StationRun.isExpired(self: StationRun, now: number): boolean
	return self.timeLimit ~= nil and now >= self.startedAt + self.timeLimit
end

local function answersByField(self: StationRun): { [string]: string | number }
	local answers = {}
	for _, step in self.checklist.steps do
		local answer = self.scoring.states[step.id].answer
		if step.action.field and answer ~= nil then
			answers[step.action.field] = answer
		end
	end
	return answers
end

local function roomState(self: StationRun): Types.RoomState
	return {
		posture = self.state.posture,
		covered = self.state.covered,
		worn = table.clone(self.state.worn),
	}
end

-- What the client may know at the start. Exam mode leaves the checklist out.
function StationRun.startPayload(self: StationRun, position: number, total: number): Types.StationStart
	local checklist = self.checklist
	local dialogue = {}
	for _, line in checklist.dialogue do
		table.insert(dialogue, { id = line.id, topic = line.topic, to = line.to, text = line.text })
	end
	local answers: { Types.AnswerInput } = {}
	for _, step in checklist.steps do
		local field = if step.action.type == "Answer" then checklist.fields[step.action.field] else nil
		if field then
			local input: Types.AnswerInput = {
				field = step.action.field,
				section = step.section,
				label = step.text,
				unit = field.unit,
				options = field.options,
			}
			table.insert(answers, input)
		end
	end
	local rom = {}
	for joint, movements in checklist.rom do
		local names = {}
		for _, movement in movements do
			table.insert(names, { id = movement.id, name = movement.name })
		end
		rom[joint] = names
	end
	return {
		station = checklist.station,
		title = checklist.title,
		mode = self.mode,
		position = position,
		total = total,
		patient = { sex = self.case.patient.sex, kind = self.case.patient.kind },
		intro = self.case.intro,
		tools = checklist.tools,
		places = checklist.places,
		props = checklist.props,
		dialogue = dialogue,
		answers = answers,
		cards = self.case.data.cards or {},
		items = checklist.items,
		rom = rom,
		sections = checklist.sections,
		steps = if self.mode == "Practice" then checklist.steps else nil,
		noPatient = checklist.noPatient,
		clothing = checklist.clothing,
		room = roomState(self),
		timeLimit = self.timeLimit,
		endsAt = if self.timeLimit then self.startedAt + self.timeLimit else nil,
		display = Handler.display(self.state),
	}
end

local function respond(self: StationRun, result: Types.ActionResult): Types.ActionResult
	result.ticks = Scoring.ticks(self.scoring)
	result.display = Handler.display(self.state)
	result.room = roomState(self)
	if self.mode == "Practice" then
		local progress = {}
		for id, state in self.scoring.states do
			progress[id] = if state.answer ~= nil then 1 else state.count
		end
		result.progress = progress
	elseif result.status ~= "rejected" and result.status ~= "blocked" then
		-- Exam mode must not reveal whether an action was right.
		result.status = "noted"
	end
	return result
end

local function answer(self: StationRun, action: Types.Action): Types.ActionResult
	local step = Scoring.answer(self.scoring, action)
	if not step then
		return respond(self, { status = "rejected", ticks = 0 })
	end
	local verdict = Handler.judge(self.state, action.field, action.value, answersByField(self))
	local message = nil
	if self.mode == "Practice" and not verdict.correct then
		-- Practice lets the player try again, so a wrong answer is not kept.
		self.scoring.states[step.id].answer = nil
		message = step.hint or step.feedback
	end
	return respond(self, {
		status = if verdict.correct then "correct" else "wrong",
		ticks = 0,
		action = action,
		message = message,
	})
end

function StationRun.perform(self: StationRun, raw: any): Types.ActionResult
	local action = ActionCheck.clean(raw)
	if not action or not ActionCheck.isOffered(self.checklist, action) then
		return respond(self, { status = "rejected", ticks = 0 })
	end
	if action.type == "Answer" then
		return answer(self, action)
	end
	local reason = Handler.blocked(self.state, action)
	if reason then
		return respond(self, { status = "blocked", ticks = 0, message = reason, action = action })
	end

	local status = Scoring.apply(self.scoring, action)
	local effect = Handler.perform(self.state, action, status)
	return respond(self, {
		status = status,
		ticks = 0,
		message = effect.message,
		reading = effect.reading,
		limited = effect.limited,
		action = action,
	})
end

-- Turns an action down without judging it.
function StationRun.refuse(self: StationRun, reason: Types.Text): Types.ActionResult
	return respond(self, { status = "blocked", ticks = 0, message = reason })
end

function StationRun.finish(self: StationRun, now: number, timedOut: boolean): Types.ScoreCard
	local answers = answersByField(self)
	-- Answers are judged again here, because readings may have been added since.
	local result = Scoring.finish(self.scoring, function(field, value)
		return Handler.judge(self.state, field, value, answers)
	end)
	local timeUsed = math.floor(now - self.startedAt + 0.5)
	if self.timeLimit then
		timeUsed = math.min(timeUsed, self.timeLimit)
	end
	return {
		station = self.checklist.station,
		title = self.checklist.title,
		mode = self.mode,
		caseId = self.case.id,
		percent = result.percent,
		earned = result.earned,
		possible = result.possible,
		done = result.done,
		missed = result.missed,
		flagged = result.flagged,
		wrongActions = self.scoring.wrongActions,
		timeUsed = timeUsed,
		timeLimit = self.timeLimit,
		timedOut = timedOut,
		rows = result.rows,
	}
end

return StationRun
