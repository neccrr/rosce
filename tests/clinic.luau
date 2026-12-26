-- The rules of a hospital shift: patients, stages, safety, scoring and rewards.

local harness = require("./harness")

return function(test, equal)
	local context = harness.context()
	local Clinic = harness.Shared.Clinic
	local ClinicConfig = context.require(Clinic.ClinicConfig)
	local CaseGenerator = context.require(Clinic.CaseGenerator)
	local ClinicLayout = context.require(Clinic.ClinicLayout)
	local Codex = context.require(Clinic.Codex)
	local Decor = context.require(harness.Shared.Content.Decor)
	local Layout = context.require(harness.Shared.Body.Layout)
	local PatientRoutes = context.require(Clinic.PatientRoutes)
	local WayPath = context.require(Clinic.WayPath)
	local CFrame, Vector3 = harness.roblox.CFrame, harness.roblox.Vector3
	local Sounds = context.require(harness.Shared.UI.Sounds)
	local Dosing = context.require(Clinic.Dosing)
	local Progress = context.require(Clinic.Progress)
	local ShiftMachine = context.require(Clinic.ShiftMachine)
	local Choices = context.require(harness.Shared.Content.Clinic.Choices)
	local Conditions = context.require(harness.Shared.Content.Clinic.Conditions)
	local EkgView = context.require(harness.Client.UI.EkgView)
	local Icons = context.require(harness.Shared.UI.Icons)
	local XrayView = context.require(harness.Client.UI.XrayView)

	local EVERY = {}
	for _, department in Choices.departments do
		table.insert(EVERY, department.id)
	end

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
		local machine =
			ShiftMachine.new(ShiftMachine.shift(shiftId or "Morning"), "Consult1", generator, 0, EVERY)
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
		local therapy = byId(Choices.therapies, condition.therapy)
		return {
			type = "Treat",
			diagnosis = condition.diagnosis,
			therapy = condition.therapy,
			formula = condition.formula,
			tablets = condition.formula and Dosing.tablets(condition.formula, case.weight),
			dose = if therapy.plan then Dosing.correct(therapy.plan) else nil,
			steps = condition.steps,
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
			local department = byId(Choices.departments, condition.department)
			assert(department, condition.id)
			assert(#condition.key >= ClinicConfig.minQuestions, condition.id)
			for _, question in condition.key do
				assert(table.find(department.questions, question), `{condition.id}: question {question}`)
			end
			for question in condition.answers do
				assert(table.find(department.questions, question), `{condition.id}: answer {question}`)
			end
			for _, list in { condition.needs, condition.useful } do
				for _, order in list do
					assert(byId(Choices.orders, order), `{condition.id}: order {order}`)
				end
			end
			local diagnosis = byId(Choices.diagnoses, condition.diagnosis)
			local therapy = byId(Choices.therapies, condition.therapy)
			equal(diagnosis.department, condition.department, condition.id)
			assert(table.find(therapy.departments, condition.department), condition.id)
			equal(condition.formula ~= nil, therapy.widget == "Tablets", condition.id)
			equal(condition.steps ~= nil, therapy.widget == "Checklist", condition.id)
			equal(condition.urgent, therapy.widget == "Checklist", condition.id)
			assert(condition.child or condition.weights, condition.id)
			if therapy.widget == "Tablets" or therapy.widget == "Dose" then
				assert(table.find(condition.needs, "Vitals"), `{condition.id}: the dose needs a weight`)
			end
			for _, list in { condition.steps or {}, condition.fine or {} } do
				for _, step in list do
					assert(byId(Choices.steps, step), `{condition.id}: step {step}`)
				end
			end
		end
		for _, department in Choices.departments do
			assert(Icons.registry[department.icon], department.icon)
			assert(ClinicConfig.departmentRank[department.id], department.id)
			for _, question in department.questions do
				assert(Choices.questions[question] and Choices.defaultAnswers[question], question)
			end
		end
		for _, list in { Choices.orders, Choices.therapies } do
			for _, entry in list do
				assert(Icons.registry[entry.icon], `icon {entry.icon}`)
			end
		end
	end)

	test("there are 28 cases in 5 departments, and 7 kinds of tests", function()
		local counts, total = {}, 0
		for _, condition in Conditions do
			-- The two ankle injuries are one case.
			if condition.id ~= "ankle_sprain" then
				counts[condition.department] = (counts[condition.department] or 0) + 1
				total += 1
			end
		end
		equal(total, 28)
		equal(counts.Lung, 10)
		equal(counts.Tropical, 5)
		equal(counts.Internal, 5)
		equal(counts.Neuro, 4)
		equal(counts.OrthoChild, 4)
		equal(#Choices.orders, 7)
	end)

	test("every text for patients is written in both languages", function()
		local function check(value, path)
			if type(value) ~= "table" then
				return
			elseif value.ID or value.EN then
				assert(type(value.ID) == "string" and value.ID ~= "", `{path}: no Indonesian`)
				assert(type(value.EN) == "string" and value.EN ~= "", `{path}: no English`)
				return
			end
			for key, item in value do
				check(item, `{path}.{key}`)
			end
		end
		check(Choices, "Choices")
		for _, condition in Conditions do
			check(condition, condition.id)
		end
	end)

	test("every film and heart rhythm can be drawn", function()
		for _, condition in Conditions do
			for _, film in { condition.film or Choices.normal.film, condition.scan or "clear" } do
				local folder = harness.roblox.Instance.new("Folder")
				XrayView.render(folder, film)
				assert(folder:FindFirstChild("Film"), film)
			end
			if condition.rhythm then
				local folder = harness.roblox.Instance.new("Folder")
				EkgView.render(folder, condition.rhythm, 90)
				assert(#folder.Ecg:GetChildren() > 100, condition.rhythm)
			end
		end
	end)

	test("doses by weight have one right choice, and come out as round amounts", function()
		for id, plan in Dosing.plans do
			local right = 0
			for _, rate in plan.choices do
				if rate >= plan.perKg[1] and rate <= plan.perKg[2] then
					right += 1
				end
			end
			equal(right, 1, id)
		end
		equal(Dosing.amount("Oralit", Dosing.correct("Oralit"), 12), 900)
		equal(Dosing.amount("Crystalloid", Dosing.correct("Crystalloid"), 50), 300)
		-- Rounding never moves paracetamol out of 10 to 15 mg/kg.
		for weight = 8, 30 do
			local amount = Dosing.amount("Paracetamol", Dosing.correct("Paracetamol"), weight)
			assert(amount >= 10 * weight and amount <= 15 * weight, `{amount} mg for {weight} kg`)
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
				for question in Choices.questions do
					assert(case.answers[question], question)
				end
				assert(case.systolic > case.diastolic, condition.id)
			end
		end
	end)

	test("shifts mix departments and urgency, and never repeat the last two patients", function()
		for _, shift in ClinicConfig.shifts do
			local recent, seen, urgent = {}, {}, 0
			for _ = 1, 1000 do
				local condition = CaseGenerator.next(shift, EVERY, recent, generator).condition
				assert(not table.find(recent, condition.id), `{condition.id} came again too soon`)
				table.insert(recent, condition.id)
				if #recent > 2 then
					table.remove(recent, 1)
				end
				seen[condition.department] = (seen[condition.department] or 0) + 1
				urgent += if condition.urgent then 1 else 0
			end
			for _, department in EVERY do
				assert((seen[department] or 0) > 20, `{shift.id}: {department}`)
			end
			assert(math.abs(urgent / 1000 - shift.urgent) < 0.08, `{shift.id}: {urgent} urgent`)
		end
	end)

	test("a single department works in every shift, however few patients it has", function()
		for _, shift in ClinicConfig.shifts do
			for _, department in EVERY do
				local recent = {}
				for _ = 1, 60 do
					local condition = CaseGenerator.next(shift, { department }, recent, generator).condition
					equal(condition.department, department)
					equal(shift.urgent == 0 and condition.urgent, false, condition.id)
					assert(condition.id ~= recent[#recent], `{condition.id} came twice in a row`)
					table.insert(recent, condition.id)
					if #recent > 2 then
						table.remove(recent, 1)
					end
				end
			end
		end
	end)

	test("departments open with rank, or all at once", function()
		equal(table.concat(Progress.departments(0, false), " "), "Lung Tropical")
		equal(table.concat(Progress.departments(1000, false), " "), "Lung Tropical Internal OrthoChild")
		equal(#Progress.departments(4000, false), 5)
		equal(#Progress.departments(0, true), 5)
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
		equal(#ShiftMachine.snapshot(machine).worn, 0)
		protect(machine)
		examine(machine, { "Vitals" })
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

	test("each test happens in its own place, and a head CT in radiology", function()
		local places = {}
		for _, id in { "stroke", "appendicitis" } do
			local machine = shiftWith(id)
			must(machine, { type = "Call" })
			must(machine, { type = "Order", order = "Exam" })
			local shown = ShiftMachine.snapshot(machine)
			equal(shown.goal.place, shown.orders.Exam.room)
			places[id] = `{shown.goal.place} {shown.patient.at} {shown.patient.spot}`
			must(machine, { type = "Order", order = "Ecg" })
			-- The patient is still at the other test, so asking for this one calls them over.
			equal(act(machine, { type = "Examine", order = "Ecg" }).ok, false)
			equal(ShiftMachine.snapshot(machine).patient.spot, "Ecg")
			must(machine, { type = "Examine", order = "Ecg" })
			assert(ShiftMachine.snapshot(machine).orders.Ecg.rhythm, "rhythm")
		end
		equal(places.stroke, "Radiology Radiology Ct")
		equal(places.appendicitis, "Consult1 Consult1 Exam")
	end)

	test("emergency steps: missing and wrong ones cost points and are named", function()
		local function play(steps)
			local machine = shiftWith("stemi")
			must(machine, { type = "Call" })
			local action = treatment(machine)
			action.steps = steps
			must(machine, action)
			local card = machine.cards[1]
			local last = card.rows[#card.rows]
			equal(last.key, "dose")
			return last.earned / last.possible, card.cured, card.notes[#card.notes].EN
		end
		local share, cured = play({ "Aspirin", "Reperfusion", "Monitor", "IVLine" })
		equal(share, 1)
		equal(cured, true)
		local missing, missingCured, note = play({ "Monitor", "Aspirin" })
		assert(math.abs(missing - 2 / 3) < 1e-6, `{missing}`)
		equal(missingCured, false)
		assert(string.find(note, "Left out: Call the PCI team"), note)
		local _, wrongCured, wrongNote = play({ "Aspirin", "Reperfusion", "Monitor", "Oxygen" })
		equal(wrongCured, false)
		assert(string.find(wrongNote, "Not right here: Give oxygen"), wrongNote)
	end)

	test("a dose by weight needs a weighed patient", function()
		local machine = shiftWith("dengue")
		must(machine, { type = "Call" })
		local outcome = act(machine, treatment(machine))
		equal(outcome.ok, false)
		assert(string.find(outcome.message.EN, "Weigh"), outcome.message.EN)
		examine(machine, { "Vitals" })
		local action = treatment(machine)
		action.dose = 4
		must(machine, action)
		equal(machine.cards[1].cured, false)
		local notes = machine.cards[1].notes
		assert(string.find(notes[#notes].EN, "mL/hour"), notes[#notes].EN)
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
		examine(machine, { "Vitals" })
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
			{ type = "Ask", question = "seizure" }, -- from another department
			{ type = "Treat", diagnosis = "Flu", therapy = "Stabilise", steps = "Oxygen" },
			{ type = "Treat", diagnosis = "Flu", therapy = "Stabilise", steps = { "Crown" } },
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
		local machine = ShiftMachine.new(ShiftMachine.shift("Morning"), "Consult1", generator, 0, EVERY)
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
		local urgent = ShiftMachine.new(ShiftMachine.shift("Emergency"), "Consult1", generator, 100, EVERY)
		equal(ShiftMachine.snapshot(urgent).endsAt, 400)
		equal(ShiftMachine.tick(urgent, 399), false)
		equal(ShiftMachine.tick(urgent, 400), true)
		equal(urgent.cards[1].lost, true)
		equal(urgent.cards[1].xp, 0)

		local endless = ShiftMachine.new(ShiftMachine.shift("Endless"), "Consult1", generator, 0, EVERY)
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

	test("nothing is asked or examined while the patient is still walking", function()
		local machine = shiftWith("reflux")
		must(machine, { type = "Call" })
		local question = { type = "Ask", question = "pain" }
		equal(ShiftMachine.act(machine, question, true, 0, nil, false).ok, false)
		must(machine, question)
		must(machine, { type = "Order", order = "Vitals" })
		local test_ = { type = "Examine", order = "Vitals" }
		equal(ShiftMachine.act(machine, test_, true, 0, nil, false).ok, false)
		must(machine, test_)
	end)

	test("a team shares the patient, only the doctor treats, and helpers earn 20% more", function()
		local machine = shiftWith("reflux")
		local DOCTOR, NURSE, IDLE = 1, 2, 3
		local function by(member, action)
			return ShiftMachine.act(machine, action, true, 0, member, true)
		end
		equal(ShiftMachine.join(machine, NURSE), true)
		equal(ShiftMachine.join(machine, NURSE), false)
		equal(ShiftMachine.join(machine, IDLE), true)
		equal(ShiftMachine.join(machine, 4), true)
		equal(ShiftMachine.join(machine, 5), false) -- full
		equal(ShiftMachine.leave(machine, 4, 0), 3)
		equal(ShiftMachine.snapshot(machine, NURSE).role, "Nurse")
		equal(by(5, { type = "Call" }).ok, false) -- not a member
		equal(by(NURSE, { type = "Call" }).ok, true)
		local condition = machine.patient.case.condition
		for _, question in condition.key do
			equal(by(NURSE, { type = "Ask", question = question }).ok, true)
		end
		for _, order in condition.needs do
			equal(by(NURSE, { type = "Order", order = order }).ok, true)
			equal(by(NURSE, { type = "Examine", order = order }).ok, true)
		end
		ShiftMachine.tick(machine, ClinicConfig.labSeconds)
		local decision = treatment(machine)
		equal(by(NURSE, decision).ok, false)
		equal(by(DOCTOR, decision).ok, true)
		local alone = 135 + 5
		equal(ShiftMachine.snapshot(machine, DOCTOR).card.xp, alone * 1.2)
		equal(ShiftMachine.snapshot(machine, NURSE).card.xp, alone * 1.2)
		equal(ShiftMachine.snapshot(machine, IDLE).card.xp, 0)
		equal(machine.earned[IDLE].coins, 0)

		-- The next patient comes when everyone is ready, or a little later.
		ShiftMachine.advance(machine, 10, DOCTOR)
		equal(ShiftMachine.snapshot(machine, DOCTOR).waiting, true)
		equal(ShiftMachine.snapshot(machine, NURSE).waiting, false)
		equal(ShiftMachine.tick(machine, 10 + ClinicConfig.teamWait - 1), false)
		equal(ShiftMachine.tick(machine, 10 + ClinicConfig.teamWait), true)
		equal(machine.number, 2)

		-- The nurse becomes the doctor when the doctor leaves.
		equal(ShiftMachine.leave(machine, DOCTOR, 50), 2)
		equal(ShiftMachine.snapshot(machine, NURSE).role, "Doctor")
	end)

	test("in a team everyone wears their own equipment and takes it off again", function()
		local machine = shiftWith("tb_adult")
		ShiftMachine.join(machine, 2)
		must(machine, { type = "Call" })
		protect(machine)
		equal(ShiftMachine.snapshot(machine, 1).stage, "Anamnesis")
		equal(ShiftMachine.snapshot(machine, 2).stage, "Protection")
		local function second(action, now)
			equal(ShiftMachine.act(machine, action, true, now or 0, 2, true).ok, true, action.type)
		end
		second({ type = "Wash" })
		for _, item in ClinicConfig.donning do
			second({ type = "Equip", item = item })
		end
		examine(machine, { "Vitals" })
		must(machine, treatment(machine))
		for _, item in ClinicConfig.doffing do
			must(machine, { type = "Remove", item = item })
		end
		must(machine, { type = "Wash" }, 5)
		equal(machine.phase, "patient")
		equal(ShiftMachine.snapshot(machine, 1).stage, "Team")
		equal(ShiftMachine.snapshot(machine, 2).stage, "Decontamination")
		equal(ShiftMachine.tick(machine, 5 + ClinicConfig.teamWait), true)
		equal(machine.phase, "summary")
	end)

	-- The atrium has a wall on every side, with one way through each part of it.
	local function checkAtrium(point, label)
		local hall = Layout.hall
		local place = point - hall.middle
		local x, z = math.abs(place.X), math.abs(place.Z)
		if math.abs(x - hall.half.X) < 0.3 and z < hall.half.Y then
			assert(z < 5.5, `{label} through a side wall at {point}`)
		elseif math.abs(z - hall.half.Y) < 0.3 and x < hall.half.X then
			local bay = Layout.emergencyDoor.X - hall.middle.X
			local isOpen = x < 4.5 or (place.Z > 0 and math.abs(place.X - bay) < 4)
			assert(isOpen, `{label} through the north or south wall at {point}`)
		end
	end

	test("patients walk through doors, never through walls, also when called back halfway", function()
		-- Rooms have walls at the corridor side with a door in the middle, and side walls.
		local half = Layout.room / 2
		local function crossesWall(a, b)
			for index in Choices.rooms do
				local frame = ClinicLayout.room(index)
				local from, to = frame:PointToObjectSpace(a), frame:PointToObjectSpace(b)
				local function cuts(axis, wall, other, free)
					local start, finish = from[axis] - wall, to[axis] - wall
					if start * finish >= 0 then
						return false
					end
					local share = start / (start - finish)
					local place = from[other] + (to[other] - from[other]) * share
					return math.abs(place) < half[other] and not (free and math.abs(place) < free)
				end
				if
					cuts("Z", -half.Z, "X", Layout.doorWidth / 2 - 0.8)
					or cuts("Z", half.Z, "X")
					or cuts("X", half.X, "Z")
					or cuts("X", -half.X, "Z")
				then
					return true
				end
			end
			return false
		end
		local goals =
			{ { place = "Reception", spot = "", turn = 1 }, { place = "Reception", spot = "", turn = 12 } }
		for _, room in ClinicConfig.consultRooms do
			table.insert(goals, { place = room, spot = "Consult", turn = 1 })
			table.insert(goals, { place = room, spot = "Exam", turn = 1 })
		end
		for spot, place in
			{ Xray = "Radiology", Ct = "Radiology", Vitals = "Vitals", Ecg = "Vitals", Glucose = "Vitals" }
		do
			for turn = 1, 3 do
				table.insert(goals, { place = place, spot = spot, turn = turn })
			end
		end
		table.insert(goals, { place = "Exit", spot = "", turn = 1 })
		for _ = 1, 60 do
			local used = {}
			local now = 0
			local plan = PatientRoutes.enter(goals[math.random(#goals)], now)
			for _ = 1, 6 do
				local route = plan.route
				for index = 1, #route.points - 1 do
					local a, b = route.points[index], route.points[index + 1]
					assert(not crossesWall(a, b), `{a} to {b}`)
					for part = 0, 1, 0.005 do
						checkAtrium(a:Lerp(b, part), `{a} to {b}`)
					end
				end
				-- Sent over as text, it is still the same route.
				local points = PatientRoutes.decode(PatientRoutes.encode(route.points))
				equal(#points, #route.points)
				local duration = PatientRoutes.duration(route)
				equal(PatientRoutes.at(route, now + duration + 0.01).arrived, true)
				-- Filling the same table again gives the same answer as a new one.
				local moment, part = PatientRoutes.at(route, now)
				local again, samePart = PatientRoutes.at(route, now, used)
				equal(again, used)
				equal(samePart, part)
				for _, key in { "surface", "from", "to", "share", "distance", "arrived" } do
					equal(again[key], moment[key], key)
				end
				local before = PatientRoutes.at(route, now).surface.Position
				local after = PatientRoutes.at(route, now + 0.05).surface.Position
				assert((after - before).Magnitude < 1.5, "no jump at the start")
				now += duration * math.random() * 1.3
				local here = PatientRoutes.at(route, now).surface.Position
				plan = PatientRoutes.turn(plan, goals[math.random(#goals)], now)
				local there = PatientRoutes.at(plan.route, now).surface.Position
				assert((here - there).Magnitude < 0.6, `jumps from {here} to {there}`)
			end
		end
	end)

	test("no walk in the hospital takes long", function()
		local function door(index)
			return ClinicLayout.room(index) * Vector3.new(0, 0, -Layout.room.Z / 2 + 1)
		end
		local longest = 0
		for a in Choices.rooms do
			for b in Choices.rooms do
				longest = math.max(longest, WayPath.length(WayPath.find(door(a), door(b))))
			end
		end
		assert(longest / 16 < 11, `{longest / 16} seconds from door to door`)
	end)

	test("the glowing path goes through the doors, never through a wall", function()
		local frames = {}
		for index = 1, 8 do
			table.insert(frames, Layout.stationRoom(index))
		end
		for index in Choices.rooms do
			table.insert(frames, ClinicLayout.room(index))
		end
		local half = Layout.room / 2
		local places = {
			Vector3.new(-32, 0, 12), -- in the atrium
			Vector3.new(-50, 0, -6),
			Vector3.new(-10, 0, 15),
			Vector3.new(30, 0, 3), -- in each corridor
			Vector3.new(-100, 0, -3),
			Vector3.new(-30, 0, -50),
			Vector3.new(-18, 0, 38), -- in the emergency bay
		}
		for _, frame in frames do
			table.insert(places, (frame * CFrame.new(8, 3, 9)).Position)
			table.insert(places, (frame * CFrame.new(-9, 0, -8)).Position)
		end
		for _, from in places do
			for _, to in places do
				local way = WayPath.find(from, to)
				assert(#way <= 13, "more turns than beams")
				local length = WayPath.length(way)
				assert((WayPath.at(way, length).Position - way[#way]).Magnitude < 0.01, "ends at the goal")
				for step = 0, math.floor(length * 2) do
					local point = WayPath.at(way, step / 2).Position
					checkAtrium(point, `{from} to {to}`)
					for _, frame in frames do
						local inside = frame:PointToObjectSpace(point)
						local x, z = math.abs(inside.X), math.abs(inside.Z)
						local side = math.abs(x - half.X) < 0.3 and z < half.Z
						local front = math.abs(z - half.Z) < 0.3 and x < half.X
						local door = inside.Z < 0 and x < Layout.doorWidth / 2 - 0.5
						assert(not side and (not front or door), `{from} to {to} at {point}`)
					end
				end
			end
		end
	end)

	test("wall decorations leave the window free", function()
		for _, slot in Decor.slots do
			for _, item in if slot.id == "wall" then slot.items else {} do
				for _, piece in item.pieces do
					local place = (slot.frame * CFrame.new(piece.at)).Position
					local x, y = place.X, place.Y
					local wide, high = piece.size.X / 2, piece.size.Y / 2
					local covers = x + wide > -9.5 and x - wide < -2.5 and y + high > 5 and y - high < 9
					assert(not covers, `{item.id} covers the window`)
				end
			end
		end
	end)

	test("the case book has 28 pages, and one correct patient opens one", function()
		equal(#Codex.pages, 28)
		equal(Codex.count({}), 0)
		equal(Codex.count({ ankle_sprain = 80 }), 1)
		equal(Codex.count({ ankle_sprain = 80, ankle_fracture = 95 }), 1)
		for _, page in Codex.pages do
			if page.id == "ankle" then
				equal(Codex.best(page, { ankle_sprain = 80, ankle_fracture = 95 }), 95)
				equal(#page.conditions, 2)
			end
		end
	end)

	test("every decoration has its own id, a price and a picture, and every sound a switch", function()
		local seen = {}
		for _, slot in Decor.slots do
			assert(Icons.registry[slot.icon], slot.icon)
			for _, item in slot.items do
				equal(seen[item.id], nil, item.id)
				seen[item.id] = true
				assert(item.price > 0 and #item.pieces > 0, item.id)
			end
		end
		local groups = {}
		for _, group in Sounds.groups do
			groups[group.id] = true
		end
		for name, sound in Sounds.sounds do
			assert(groups[Sounds.buses[sound.bus]], name)
			assert(#sound.notes > 0, name)
		end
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
