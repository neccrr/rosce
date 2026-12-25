--!strict
-- Matches actions to checklist steps and turns a finished run into score rows.
-- Pure functions: no Roblox services, so tests can run outside Studio.

local Config = require(script.Parent.Parent.Config)
local Types = require(script.Parent.Parent.Types)

type Step = Types.Step
type Action = Types.Action

export type StepState = {
	count: number,
	outOfOrder: boolean,
	late: boolean, -- another step that needed this one was done first
	pending: boolean, -- see Scoring.apply
	answer: (string | number)?,
}

export type Run = {
	steps: { Step },
	byId: { [string]: Step },
	states: { [string]: StepState },
	wrongActions: number,
}

-- `given` replaces the raw answer on the score card, for example with a class name.
export type Verdict = { correct: boolean, expected: string?, given: string? }

local MATCH_FIELDS =
	{ "type", "tool", "target", "technique", "choice", "item", "joint", "movement", "style", "field" }

local Scoring = {}

local function timesNeeded(step: Step): number
	return step.times or 1
end

function Scoring.newRun(steps: { Step }): Run
	local run: Run = { steps = steps, byId = {}, states = {}, wrongActions = 0 }
	for _, step in steps do
		run.byId[step.id] = step
		run.states[step.id] = { count = 0, outOfOrder = false, late = false, pending = false }
	end
	return run
end

function Scoring.matches(step: Step, action: Action): boolean
	for _, field in MATCH_FIELDS do
		local wanted = (step.action :: any)[field]
		if wanted ~= nil and wanted ~= (action :: any)[field] then
			return false
		end
	end
	return true
end

function Scoring.isComplete(run: Run, stepId: string): boolean
	local state = run.states[stepId]
	if run.byId[stepId].action.type == "Answer" then
		return state.answer ~= nil
	end
	return state.count >= timesNeeded(run.byId[stepId])
end

local function unmetPrerequisites(run: Run, step: Step): { string }
	local unmet = {}
	for _, id in step.after or {} do
		if not Scoring.isComplete(run, id) then
			table.insert(unmet, id)
		end
	end
	return unmet
end

-- A pending step stops being pending once work it should have followed continues.
local function clearPendingAfter(run: Run, stepId: string)
	for _, step in run.steps do
		if table.find(step.after or {}, stepId) then
			run.states[step.id].pending = false
		end
	end
end

-- Records an action that is not a typed answer. Returns what happened and the step.
function Scoring.apply(run: Run, action: Action): ("correct" | "outOfOrder" | "repeat" | "wrong", Step?)
	local ready: Step? = nil
	local early: Step? = nil
	local finished: Step? = nil
	for _, step in run.steps do
		if step.action.type ~= "Answer" and Scoring.matches(step, action) then
			if Scoring.isComplete(run, step.id) then
				finished = finished or step
			elseif #unmetPrerequisites(run, step) == 0 then
				ready = ready or step
			else
				early = early or step
			end
		end
	end

	if not ready and finished then
		-- The same action can belong to two steps, such as hand hygiene before and
		-- after contact. An early second one is no mistake, but it counts for the
		-- later step only if none of that step's prerequisites happen afterwards.
		if early then
			run.states[early.id].pending = true
		end
		return "repeat", finished
	end

	local step = ready or early
	if not step then
		run.wrongActions += 1
		return "wrong", nil
	end

	local state = run.states[step.id]
	state.count += 1
	clearPendingAfter(run, step.id)
	if ready then
		return "correct", step
	end
	state.outOfOrder = true
	for _, id in unmetPrerequisites(run, step) do
		run.states[id].late = true
	end
	return "outOfOrder", step
end

-- Stores a typed answer. A later answer to the same field replaces it.
function Scoring.answer(run: Run, action: Action): Step?
	for _, step in run.steps do
		if step.action.type == "Answer" and step.action.field == action.field then
			run.states[step.id].answer = action.value
			return step
		end
	end
	return nil
end

function Scoring.ticks(run: Run): number
	local ticks = 0
	for _, step in run.steps do
		if step.action.type ~= "Answer" and Scoring.isComplete(run, step.id) then
			ticks += 1
		end
	end
	return ticks
end

function Scoring.finish(
	run: Run,
	judge: (field: string, value: string | number) -> Verdict
): {
	rows: { Types.ScoreRow },
	earned: number,
	possible: number,
	percent: number,
	done: number,
	missed: number,
	flagged: number,
}
	local rows: { Types.ScoreRow } = {}
	local earned, possible, done, missed, flagged = 0, 0, 0, 0, 0

	for _, step in run.steps do
		local state = run.states[step.id]
		local times = timesNeeded(step)
		local count = state.count
		local status: Types.RowStatus
		local share = 0
		local given: string? = nil
		local expected: string? = nil

		if step.action.type == "Answer" then
			if state.answer == nil then
				status = "missed"
			else
				local verdict = judge(step.action.field :: string, state.answer)
				status = if verdict.correct then "done" else "incorrect"
				share = if verdict.correct then 1 else 0
				given = verdict.given or tostring(state.answer)
				expected = verdict.expected
			end
		else
			if count == 0 and state.pending then
				count = times
			end
			share = math.min(count, times) / times
			if count == 0 then
				status = "missed"
			elseif state.outOfOrder then
				status = "outOfOrder"
				share *= Config.scoring.outOfOrderFactor
			elseif count < times then
				status = "partial"
			else
				status = "done"
			end
		end

		local isCritical = step.critical == true
		local isFlagged = isCritical and (status ~= "done" or state.late)
		local stepEarned = step.points * share
		earned += stepEarned
		possible += step.points
		if status == "done" then
			done += 1
		else
			missed += 1
		end
		if isFlagged then
			flagged += 1
		end

		table.insert(rows, {
			text = step.text,
			status = status,
			earned = stepEarned,
			points = step.points,
			critical = isCritical,
			flagged = isFlagged,
			count = count,
			times = times,
			feedback = if status ~= "done" or isFlagged then step.feedback else nil,
			given = given,
			expected = expected,
		})
	end

	earned = math.max(0, earned - run.wrongActions * Config.scoring.wrongActionPenalty)
	local percent = if possible > 0 then math.floor(earned / possible * 100 + 0.5) else 0
	return {
		rows = rows,
		earned = earned,
		possible = possible,
		percent = percent,
		done = done,
		missed = missed,
		flagged = flagged,
	}
end

return Scoring
