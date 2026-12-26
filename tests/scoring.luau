local harness = require("./harness")

return function(test, equal)
	local context = harness.context()
	local Scoring = context.require(harness.Shared.Logic.Scoring)
	local ActionCheck = context.require(harness.Shared.Logic.ActionCheck)
	local BestScore = context.require(harness.Shared.Logic.BestScore)

	local text = { ID = "x", EN = "x" }
	local function say(choice)
		return { type = "Say", choice = choice }
	end
	local wash = { type = "UseTool", tool = "Sanitizer", target = "OwnHands" }

	local function steps()
		local list = {
			{
				id = "consent",
				text = text,
				action = say("consent"),
				points = 2,
				critical = true,
				feedback = text,
			},
			{ id = "wash", text = text, action = wash, points = 2, critical = true },
			{
				id = "measure",
				text = text,
				action = say("measure"),
				points = 3,
				times = 3,
				after = { "consent" },
			},
			{
				id = "wash_end",
				text = text,
				action = wash,
				points = 2,
				critical = true,
				after = { "wash", "measure" },
			},
			{ id = "bmi", text = text, action = { type = "Answer", field = "bmi" }, points = 1 },
		}
		for _, step in list do
			step.after = step.after or {}
		end
		return list
	end
	local function judge(_, value)
		return { correct = value == 22, expected = { ID = "22", EN = "22" } }
	end

	test("a perfect run scores 100", function()
		local run = Scoring.newRun(steps())
		equal(Scoring.apply(run, say("consent")), "correct")
		equal(Scoring.apply(run, wash), "correct")
		for _ = 1, 3 do
			equal(Scoring.apply(run, say("measure")), "correct")
		end
		equal(Scoring.apply(run, wash), "correct")
		Scoring.answer(run, { type = "Answer", field = "bmi", value = 22 })
		local result = Scoring.finish(run, judge)
		equal(result.percent, 100)
		equal(result.missed, 0)
		equal(result.flagged, 0)
	end)

	test("doing nothing scores 0 and flags every critical step", function()
		local result = Scoring.finish(Scoring.newRun(steps()), judge)
		equal(result.percent, 0)
		equal(result.missed, 5)
		equal(result.flagged, 3)
		equal(result.rows[1].feedback, text)
	end)

	test("a step done too early keeps half its points and flags the late critical step", function()
		local run = Scoring.newRun(steps())
		for _ = 1, 3 do
			equal(Scoring.apply(run, say("measure")), "outOfOrder")
		end
		equal(Scoring.apply(run, say("consent")), "correct")
		local result = Scoring.finish(run, judge)
		equal(result.rows[3].status, "outOfOrder")
		equal(result.rows[3].earned, 1.5)
		equal(result.rows[1].status, "done")
		equal(result.rows[1].flagged, true)
	end)

	test("too few repeats earn part of the points", function()
		local run = Scoring.newRun(steps())
		Scoring.apply(run, say("consent"))
		Scoring.apply(run, say("measure"))
		local row = Scoring.finish(run, judge).rows[3]
		equal(row.status, "partial")
		equal(row.earned, 1)
	end)

	test("extra repeats and unknown actions earn nothing", function()
		local run = Scoring.newRun(steps())
		Scoring.apply(run, say("consent"))
		equal(Scoring.apply(run, say("consent")), "repeat")
		equal(Scoring.apply(run, say("nonsense")), "wrong")
		equal(run.wrongActions, 1)
		equal(Scoring.finish(run, judge).earned, 2)
	end)

	test("washing twice at the start does not count as washing at the end", function()
		local run = Scoring.newRun(steps())
		Scoring.apply(run, say("consent"))
		Scoring.apply(run, wash)
		equal(Scoring.apply(run, wash), "repeat")
		Scoring.apply(run, say("measure"))
		equal(Scoring.finish(run, judge).rows[4].status, "missed")
	end)

	test("washing at the end counts even when an earlier step was left unfinished", function()
		local run = Scoring.newRun(steps())
		Scoring.apply(run, say("consent"))
		Scoring.apply(run, wash)
		Scoring.apply(run, say("measure"))
		equal(Scoring.apply(run, wash), "repeat")
		equal(Scoring.finish(run, judge).rows[4].status, "done")
	end)

	test("a wrong answer shows both values", function()
		local run = Scoring.newRun(steps())
		Scoring.answer(run, { type = "Answer", field = "bmi", value = 30 })
		local row = Scoring.finish(run, judge).rows[5]
		equal(row.status, "incorrect")
		equal(row.given.EN, "30")
		equal(row.expected.EN, "22")
	end)

	local function listed(inOrder)
		return Scoring.newRun({
			{
				id = "points",
				text = text,
				action = { type = "UseTool", tool = "Percuss", target = { "A", "B", "C" } },
				points = 3,
				after = {},
				inOrder = inOrder,
			},
		})
	end
	local function percuss(target)
		return { type = "UseTool", tool = "Percuss", target = target }
	end

	test("a step with a list needs every entry once", function()
		local run = listed(false)
		equal(Scoring.apply(run, percuss("B")), "correct")
		equal(Scoring.apply(run, percuss("B")), "repeat")
		equal(Scoring.apply(run, percuss("D")), "wrong")
		equal(Scoring.apply(run, percuss("A")), "correct")
		equal(Scoring.finish(run, judge).rows[1].earned, 2)
		equal(Scoring.apply(run, percuss("C")), "correct")
		equal(Scoring.finish(run, judge).rows[1].status, "done")
	end)

	test("a list with a fixed sequence loses points when it is mixed up", function()
		local run = listed(true)
		equal(Scoring.apply(run, percuss("A")), "correct")
		equal(Scoring.apply(run, percuss("C")), "outOfOrder")
		equal(Scoring.apply(run, percuss("B")), "outOfOrder")
		equal(Scoring.finish(run, judge).rows[1].earned, 1.5)
	end)

	test("malformed client input is refused", function()
		for _, raw in
			{
				false,
				5,
				"Say",
				{},
				{ type = "Say" },
				{ type = "Say", choice = {} },
				{ type = "Say", choice = string.rep("x", 500) },
				{ type = "Win" },
				{ type = "Answer", field = "bmi" },
				{ type = "Answer", field = "bmi", value = 0 / 0 },
				{ type = "Answer", field = "bmi", value = math.huge },
			}
		do
			equal(ActionCheck.clean(raw), nil)
		end
		local cleaned = ActionCheck.clean({ type = "Say", choice = "a", points = 99 })
		equal(cleaned.choice, "a")
		equal(cleaned.points, nil)
	end)

	test("best score prefers a higher percentage, then less time", function()
		local old = { percent = 80, timeUsed = 200, savedAt = 0 }
		equal(BestScore.isBetter(old, nil), true)
		equal(BestScore.isBetter({ percent = 81, timeUsed = 400, savedAt = 0 }, old), true)
		equal(BestScore.isBetter({ percent = 80, timeUsed = 199, savedAt = 0 }, old), true)
		equal(BestScore.isBetter({ percent = 80, timeUsed = 200, savedAt = 0 }, old), false)
		equal(BestScore.isBetter({ percent = 79, timeUsed = 1, savedAt = 0 }, old), false)
	end)
end
