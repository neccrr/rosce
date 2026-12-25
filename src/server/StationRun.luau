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
		handler: Handler.Handler,
		mode: Types.Mode,
		scoring: Scoring.Run,
		state: any,
		startedAt: number,
		timeLimit: number?,
	},
	StationRun
))

function StationRun.new(
	checklist: Types.Checklist,
	case: Types.Case,
	handler: Handler.Handler,
	mode: Types.Mode,
	random: Handler.Random,
	now: number
): StationRun
	return setmetatable({
		checklist = checklist,
		case = case,
		handler = handler,
		mode = mode,
		scoring = Scoring.newRun(checklist.steps),
		state = handler.newState(case, random),
		startedAt = now,
		timeLimit = if mode == "Exam" then checklist.timeLimit or Config.defaultTimeLimit else nil,
	}, StationRun)
end

function StationRun.isExpired(self: StationRun, now: number): boolean
	return self.timeLimit ~= nil and now >= self.startedAt + self.timeLimit
end

local function fill(text: Types.Text, patient: Types.Patient): Types.Text
	local values = { name = patient.name, age = tostring(patient.age) }
	return {
		ID = (string.gsub(text.ID, "{(%w+)}", values)),
		EN = (string.gsub(text.EN, "{(%w+)}", values)),
	}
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

local function displayText(self: StationRun): Types.Text?
	return if self.handler.display then self.handler.display(self.state) else nil
end

-- What the client may know at the start. Exam mode leaves the checklist out.
function StationRun.startPayload(self: StationRun, position: number, total: number): Types.StationStart
	local dialogue = {}
	for _, line in self.checklist.dialogue do
		table.insert(dialogue, { id = line.id, text = line.text })
	end
	local fields = ContentIndex.answerFields[self.checklist.station] or {}
	local answers: { Types.AnswerInput } = {}
	for _, step in self.checklist.steps do
		local name = step.action.field
		local field = if name then fields[name] else nil
		if name and field then
			local input: Types.AnswerInput = {
				field = name,
				label = step.text,
				kind = field.kind,
				unit = field.unit,
				options = field.options,
			}
			table.insert(answers, input)
		end
	end
	return {
		station = self.checklist.station,
		title = self.checklist.title,
		mode = self.mode,
		position = position,
		total = total,
		patient = self.case.patient,
		intro = self.case.intro,
		tools = self.checklist.tools,
		dialogue = dialogue,
		answers = answers,
		steps = if self.mode == "Practice" then self.checklist.steps else nil,
		timeLimit = self.timeLimit,
		endsAt = if self.timeLimit then self.startedAt + self.timeLimit else nil,
		display = displayText(self),
	}
end

local function respond(self: StationRun, result: Types.ActionResult): Types.ActionResult
	result.ticks = Scoring.ticks(self.scoring)
	result.display = displayText(self)
	if self.mode == "Practice" then
		local progress = {}
		for id, state in self.scoring.states do
			progress[id] = if state.answer ~= nil then 1 else state.count
		end
		result.progress = progress
	elseif result.status ~= "rejected" then
		-- Exam mode must not reveal whether an action was right.
		result.status = "noted"
	end
	return result
end

function StationRun.perform(self: StationRun, raw: any): Types.ActionResult
	local action = ActionCheck.clean(raw)
	if not action or not ActionCheck.isOffered(self.checklist, action) then
		return respond(self, { status = "rejected", ticks = 0 })
	end

	if action.type == "Answer" then
		local step = Scoring.answer(self.scoring, action)
		if not step then
			return respond(self, { status = "rejected", ticks = 0 })
		end
		local field, value = action.field :: string, action.value :: string | number
		local verdict = self.handler.judge(self.state, field, value, answersByField(self))
		if self.mode == "Practice" and not verdict.correct then
			-- Practice lets the player try again, so a wrong answer is not kept.
			self.scoring.states[step.id].answer = nil
		end
		return respond(self, {
			status = if verdict.correct then "correct" else "wrong",
			ticks = 0,
			action = action,
			message = if self.mode == "Practice" and not verdict.correct
				then step.hint or step.feedback
				else nil,
		})
	end

	local status = Scoring.apply(self.scoring, action)
	local effect = self.handler.perform(self.state, action, status)
	local message = effect.message
	if action.type == "Say" then
		for _, line in self.checklist.dialogue do
			if line.id == action.choice and line.reply then
				message = fill(line.reply, self.case.patient)
			end
		end
	end
	return respond(self, {
		status = status,
		ticks = 0,
		message = message,
		reading = effect.reading,
		action = action,
	})
end

function StationRun.finish(self: StationRun, now: number, timedOut: boolean): Types.ScoreCard
	local answers = answersByField(self)
	-- Answers are judged again here, because readings may have been added since.
	local result = Scoring.finish(self.scoring, function(field, value)
		return self.handler.judge(self.state, field, value, answers)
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
