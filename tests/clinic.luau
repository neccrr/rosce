-- The rules of a clinic shift: patients, stages, safety, scoring and rewards.

local harness = require("./harness")

return function(test, equal)
	local context = harness.context()
	local Clinic = harness.Shared.Clinic
	local ClinicConfig = context.require(Clinic.ClinicConfig)
	local CaseGenerator = context.require(Clinic.CaseGenerator)
	local Dosing = context.require(Clinic.Dosing)
	local Progress = context.require(Clinic.Progress)
	local ShiftMachine = context.require(Clinic.ShiftMachine)
	local Choices = context.require(harness.Shared.Content.Clinic.Choices)
	local Conditions = context.require(harness.Shared.Content.Clinic.Conditions)

	local generator = {}
	function generator:NextInteger(min, max)
		return math.random(min, max)
	end
	function generator:NextNumber(min, max)
		return min + math.random() * (max - min)
	end

	local function byId(list, id)
		for _, entry in list do
			if entry.id == id then
				return entry
			end
		end
		return nil
	end

	-- A shift whose current patient has this condition.
	local function shiftWith(conditionId, shiftId)
		local machine = ShiftMachine.new(ShiftMachine.shift(shiftId or "Morning"), "Consult1", generator, 0)
		machine.patient.case = CaseGenerator.patient(byId(Conditions, conditionId), generator)
		return machine
	end
	local function act(machine, action, now)
		return ShiftMachine.act(machine, action, true, now or 0)
	end
	local function must(machine, action, now)
		local outcome = act(machine, action, now)
		equal(outcome.ok, true, `{action.type} {outcome.message and outcome.message.EN or ""}`)
	end
	local function protect(machine)
		must(machine, { type = "Wash" })
		for _, item in ClinicConfig.donning do
			must(machine, { type = "Equip", item = item })
		end
	end
	local function treatment(machine)
		local case = machine.patient.case
		local condition = case.condition
		return {
			type = "Treat",
			diagnosis = condition.diagnosis,
			therapy = condition.therapy,
			formula = condition.formula,
			tablets = condition.formula and Dosing.tablets(condition.formula, case.weight),
		}
	end
	local function decontaminate(machine)
		for _, item in ClinicConfig.doffing do
			must(machine, { type = "Remove", item = item })
		end
		must(machine, { type = "Wash" })
	end
	local function examine(machine, orders)
		for _, order in orders do
			must(machine, { type = "Order", order = order })
			must(machine, { type = "Examine", order = order }, 0)
		end
		ShiftMachine.tick(machine, ClinicConfig.labSeconds)
	end
	local function playPerfectly(machine)
		local condition = machine.patient.case.condition
		must(machine, { type = "Call" })
		if condition.airborne then
			protect(machine)
		end
		for _, question in condition.key do
			must(machine, { type = "Ask", question = question })
		end
		examine(machine, condition.needs)
		must(machine, treatment(machine))
		if condition.airborne then
			decontaminate(machine)
		end
		return machine.cards[#machine.cards]
	end

	test("every condition only names questions, tests, diagnoses and shifts that exist", function()
		for _, condition in Conditions do
			for _, question in condition.key do
				assert(byId(Choices.questions, question), `{condition.id}: question {question}`)
			end
			for question in condition.answers do
				assert(byId(Choices.questions, question), `{condition.id}: answer {question}`)
			end
			for _, list in { condition.needs, condition.useful } do
				for _, order in list do
					assert(byId(Choices.orders, order), `{condition.id}: order {order}`)
				end
			end
			assert(byId(Choices.diagnoses, condition.diagnosis), condition.id)
			assert(byId(Choices.therapies, condition.therapy), condition.id)
			equal(condition.formula ~= nil, condition.therapy == "OAT", condition.id)
			equal(condition.child == true, condition.weights == nil, condition.id)
		end
		for _, question in Choices.questions do
			assert(Choices.defaultAnswers[question.id], question.id)
		end
	end)

	test("tablets follow the published weight bands, edges included", function()
		for weight, tablets in { [30] = 2, [37] = 2, [38] = 3, [54] = 3, [55] = 4, [70] = 4, [71] = 5 } do
			equal(Dosing.tablets("Adult", weight), tablets, `adult {weight}`)
		end
		for weight, tablets in { [5] = 1, [7] = 1, [8] = 2, [12] = 3, [17] = 4, [22] = 4, [23] = 5, [30] = 5 } do
			equal(Dosing.tablets("Child", weight), tablets, `child {weight}`)
		end
		equal(Dosing.tablets("Adult", 20), nil)
	end)

	test("random patients always have a dose, answers and sensible values", function()
		for _, condition in Conditions do
			for _ = 1, 200 do
				local case = CaseGenerator.patient(condition, generator)
				if condition.formula then
					assert(Dosing.tablets(condition.formula, case.weight), `{condition.id}: {case.weight} kg`)
				end
				assert(case.weight % 1 == 0 and case.oxygen <= 100, condition.id)
				for _, question in Choices.questions do
					assert(case.answers[question.id], question.id)
				end
			end
		end
	end)

	test("shifts mix conditions, never repeat the last two, and match their type", function()
		for _, shift in ClinicConfig.shifts do
			local recent, seen = {}, {}
			for _ = 1, 400 do
				local case = CaseGenerator.next(shift, recent, generator)
				local id = case.condition.id
				assert(not table.find(recent, id), `{id} came again too soon`)
				table.insert(recent, id)
				if #recent > 2 then
					table.remove(recent, 1)
				end
				seen[case.condition.group] = (seen[case.condition.group] or 0) + 1
			end
			for group, weight in shift.weights do
				equal((seen[group] or 0) > 0, weight > 0, `{shift.id}: {group}`)
			end
		end
	end)

	for _, condition in Conditions do
		test(`{condition.id}: the right decisions score 100% and cure the patient`, function()
			for _ = 1, 20 do
				local machine = shiftWith(condition.id)
				local card = playPerfectly(machine)
				equal(card.accuracy, 1)
				equal(card.cured, true)
				equal(#card.notes, 0)
				equal(card.streak, 1)
				equal(card.xp, 140)
				equal(machine.phase, "summary")
			end
		end)
	end

	test("the stage count is one list, and always reaches its own end", function()
		for id, total in { tb_adult = 6, flu = 4 } do
			local machine = shiftWith(id)
			local first = ShiftMachine.snapshot(machine)
			equal(#first.stages, total, id)
			equal(first.stagePosition, 1)
			local condition = machine.patient.case.condition
			must(machine, { type = "Call" })
			if condition.airborne then
				protect(machine)
			end
			for _, question in condition.key do
				must(machine, { type = "Ask", question = question })
			end
			examine(machine, condition.needs)
			local before = ShiftMachine.snapshot(machine)
			equal(before.stage, "Treatment")
			must(machine, treatment(machine))
			local last = ShiftMachine.snapshot(machine)
			if condition.airborne then
				equal(last.stagePosition, total)
				equal(last.stages[last.stagePosition], last.stage)
			else
				equal(last.phase, "summary")
			end
		end
	end)

	test("a patient with an airborne risk cannot be seen without protection", function()
		local machine = shiftWith("tb_adult")
		must(machine, { type = "Call" })
		local outcome = act(machine, { type = "Ask", question = "duration" })
		equal(outcome.ok, false)
		assert(string.find(outcome.message.EN, "protective equipment"), outcome.message.EN)
		equal(act(machine, { type = "Order", order = "Xray" }).ok, false)
		equal(next(ShiftMachine.snapshot(machine).answers), nil)
	end)

	test("wrong turns with the equipment are refused, cost points and are explained once", function()
		local machine = shiftWith("tb_adult")
		must(machine, { type = "Call" })
		equal(act(machine, { type = "Equip", item = "N95" }).ok, false) -- hands first
		must(machine, { type = "Wash" })
		equal(act(machine, { type = "Equip", item = "Gloves" }).ok, false)
		equal(act(machine, { type = "Equip", item = "Gloves" }).ok, false)
		equal(#machine.patient.worn, 0)
		protect(machine)
		must(machine, treatment(machine))
		equal(act(machine, { type = "Remove", item = "N95" }).ok, false)
		equal(act(machine, { type = "Wash" }).ok, false)
		decontaminate(machine)
		local card = machine.cards[1]
		equal(card.rows[1].key, "protection")
		equal(card.rows[1].earned, 0)
		local count = 0
		for _, note in card.notes do
			if string.find(note.EN, "Put on the N95 first") then
				count += 1
			end
		end
		equal(count, 1)
	end)

	test("tests that do not help lose points, and useful ones do not", function()
		local flu = shiftWith("flu")
		must(flu, { type = "Call" })
		for _, question in flu.patient.case.condition.key do
			must(flu, { type = "Ask", question = question })
		end
		examine(flu, { "Vitals", "Xray" })
		must(flu, treatment(flu))
		equal(flu.cards[1].cured, true)
		equal(flu.cards[1].rows[2].earned, 0.5)
		equal(flu.cards[1].xp < 140, true)

		local tb = shiftWith("tb_adult")
		table.insert(tb.patient.case.condition.needs, "Xray")
		equal(playPerfectly(tb).accuracy, 1)
		table.remove(tb.patient.case.condition.needs)
	end)

	test("a test can be cancelled, and open tests block treatment until they are read", function()
		local machine = shiftWith("flu")
		must(machine, { type = "Call" })
		must(machine, { type = "Order", order = "Sputum" })
		equal(ShiftMachine.snapshot(machine).goal.place, "Lab")
		equal(act(machine, treatment(machine)).ok, false)
		must(machine, { type = "Order", order = "Sputum" })
		equal(next(ShiftMachine.snapshot(machine).orders), nil)
		must(machine, { type = "Order", order = "Sputum" })
		must(machine, { type = "Examine", order = "Sputum" })
		equal(act(machine, { type = "Examine", order = "Sputum" }).ok, false)
		local waiting = ShiftMachine.snapshot(machine).orders.Sputum
		equal(waiting.status, "processing")
		equal(waiting.text, nil)
		equal(ShiftMachine.tick(machine, 1), false)
		equal(act(machine, treatment(machine)).ok, false)
		equal(ShiftMachine.tick(machine, ClinicConfig.labSeconds), true)
		assert(ShiftMachine.snapshot(machine).orders.Sputum.text, "result")
	end)

	test("the client is never told the diagnosis before treatment", function()
		local machine = shiftWith("tumour")
		must(machine, { type = "Call" })
		protect(machine)
		must(machine, { type = "Order", order = "Xray" })
		local function search(value, path)
			if type(value) == "table" then
				for key, item in value do
					search(item, `{path}.{key}`)
				end
			elseif type(value) == "string" then
				assert(not string.find(string.lower(value), "tumo"), `{path} gives it away: {value}`)
				assert(value ~= "mass", `{path} gives it away`)
			end
		end
		search(ShiftMachine.snapshot(machine), "snapshot")
	end)

	test("a wrong dose is explained and does not count as cured", function()
		local machine = shiftWith("tb_child")
		must(machine, { type = "Call" })
		protect(machine)
		local action = treatment(machine)
		action.tablets = if action.tablets == 5 then 4 else action.tablets + 1
		must(machine, action)
		decontaminate(machine)
		local card = machine.cards[1]
		equal(card.cured, false)
		equal(card.streak, 0)
		local last = card.notes[#card.notes]
		assert(string.find(last.EN, `{machine.patient.case.weight} kg`), last.EN)
	end)

	test("broken requests are ignored", function()
		local machine = shiftWith("flu")
		must(machine, { type = "Call" })
		local bad = {
			"Ask",
			{},
			{ type = "Fly" },
			{ type = 5 },
			{ type = "Ask", question = "toString" },
			{ type = "Order", order = {} },
			{ type = "Equip", item = "Crown" },
			{ type = "Examine" },
			{ type = "Treat", diagnosis = "Flu" },
			{ type = "Treat", diagnosis = "TBSO", therapy = "OAT", formula = "Adult", tablets = 0 / 0 },
			{ type = "Treat", diagnosis = "TBSO", therapy = "OAT", formula = "Adult", tablets = 2.5 },
		}
		for index, action in bad do
			equal(act(machine, action).ok, false, `request {index}`)
		end
		equal(machine.phase, "patient")
		local outcome = ShiftMachine.act(machine, { type = "Ask", question = "fever" }, false, 0)
		assert(string.find(outcome.message.EN, "right room"), "place")
	end)

	test("a shift ends after its patients, with a grade, totals and streak", function()
		local machine = ShiftMachine.new(ShiftMachine.shift("Morning"), "Consult1", generator, 0)
		for index = 1, 5 do
			equal(ShiftMachine.snapshot(machine).number, index)
			playPerfectly(machine)
			ShiftMachine.advance(machine, 0)
		end
		equal(machine.phase, "report")
		local report = ShiftMachine.snapshot(machine).report
		equal(report.grade, "S")
		equal(report.cured, 5)
		equal(report.bestStreak, 5)
		equal(report.xp, 5 * 135 + 5 * (1 + 2 + 3 + 4 + 5))
		ShiftMachine.advance(machine, 0)
		equal(machine.phase, "report")
	end)

	test("in Emergency an impatient patient is lost, and Endless stops after three", function()
		local urgent = ShiftMachine.new(ShiftMachine.shift("Emergency"), "Consult1", generator, 100)
		equal(ShiftMachine.snapshot(urgent).endsAt, 400)
		equal(ShiftMachine.tick(urgent, 399), false)
		equal(ShiftMachine.tick(urgent, 400), true)
		equal(urgent.cards[1].lost, true)
		equal(urgent.cards[1].xp, 0)

		local endless = ShiftMachine.new(ShiftMachine.shift("Endless"), "Consult1", generator, 0)
		for lives = 3, 1, -1 do
			equal(ShiftMachine.snapshot(endless).lives, lives)
			equal(ShiftMachine.snapshot(endless).total, nil)
			endless.patient.case = CaseGenerator.patient(byId(Conditions, "flu"), generator)
			must(endless, { type = "Call" })
			must(endless, { type = "Treat", diagnosis = "Asthma", therapy = "Inhaler" })
			ShiftMachine.advance(endless, 0)
		end
		equal(endless.phase, "report")
		equal(endless.report.grade, "C")
	end)

	test("ranks go up with experience", function()
		equal(Progress.rank(0), 1)
		equal(Progress.rank(999), 1)
		equal(Progress.rank(1000), 2)
		local rank, share = Progress.rank(2500)
		equal(rank, 2)
		equal(share, 0.5)
		equal((Progress.rank(1e9)), #ClinicConfig.ranks)
	end)
end
