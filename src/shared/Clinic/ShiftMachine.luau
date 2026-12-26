--!strict
-- The one state machine behind a clinic shift. The server owns it, and everything on
-- screen comes from `snapshot`, so the stage count can never disagree between panels.
--
-- A shift has three phases: "patient", then "summary" after each patient, and "report".
-- Within "patient" the stage is never stored: it is the first stage in STAGES that this
-- patient needs and has not completed. What the doctor may do depends on that stage and
-- on the room, but the order of questions, tests and treatment is the doctor's choice.
--
-- A team shares one shift. The first member is the doctor, who decides the treatment;
-- the others are nurses and can do everything else. Each member wears their own
-- protective equipment, so the stage can differ between members.

local Shared = script.Parent.Parent
local CaseGenerator = require(script.Parent.CaseGenerator)
local Choices = require(Shared.Content.Clinic.Choices)
local ClinicConfig = require(script.Parent.ClinicConfig)
local Dosing = require(script.Parent.Dosing)

type Text = { ID: string, EN: string }

export type OrderState = { status: string, readyAt: number? } -- ordered | processing | done
export type Treatment = {
	diagnosis: string,
	therapy: string,
	-- The treatment plan. Which of these is set depends on the therapy's widget.
	formula: string?,
	tablets: number?,
	dose: number?, -- which choice of the dose plan
	steps: { string }?,
}

-- One member's protective equipment.
export type Gear = {
	worn: { string },
	washed: boolean, -- hands are clean since the last glove or mask
	protected: boolean,
	used: boolean, -- has worn something for this patient
	slips: number,
}

type Patient = {
	case: CaseGenerator.Case,
	endsAt: number?,
	called: boolean,
	gear: { [number]: Gear }, -- for each member
	helpers: { [number]: boolean }, -- members who did something for this patient
	heading: string?, -- the test the patient was called to
	deconBy: number?, -- when the rest of the team has to be out of their equipment
	asked: { string },
	orders: { [string]: OrderState },
	treatment: Treatment?,
	notes: { Text },
}

export type Row = { key: string, earned: number, possible: number }
export type PatientCard = {
	name: string,
	condition: string,
	conditionName: Text,
	cured: boolean,
	lost: boolean, -- handed over because the patience ran out
	accuracy: number,
	rows: { Row },
	notes: { Text },
	lesson: Text,
	xp: number,
	coins: number,
	streak: number,
	helpers: { number }, -- who gets the reward
}

export type Report = {
	shift: string,
	grade: string,
	accuracy: number,
	patients: number,
	cured: number,
	bestStreak: number,
	xp: number,
	coins: number,
	rows: { Row },
	cards: { PatientCard },
}

export type OrderView = {
	status: string,
	room: string, -- where it is done
	readyAt: number?,
	text: Text?,
	film: string?,
	rhythm: string?,
	glucose: number?,
	readings: {
		weight: number,
		temperature: number,
		breaths: number,
		pulse: number,
		oxygen: number,
		systolic: number,
		diastolic: number,
	}?,
}

export type TeamMember = { id: number, name: string, role: string } -- Doctor | Nurse

-- `order` is the test to do next, if that is the goal.
export type Goal = { key: string, place: string, order: string? }

export type Snapshot = {
	phase: string,
	shift: string,
	number: number,
	total: number?,
	lives: number?,
	streak: number,
	xp: number,
	room: string,
	role: string, -- of this member
	team: { TeamMember }, -- the names are filled in by ShiftService
	waiting: boolean, -- this member is ready to go on, and the others are not yet
	-- Only while there is a patient:
	stage: string?,
	stagePosition: number?,
	stages: { string }?,
	goal: Goal?,
	endsAt: number?,
	patient: {
		id: string,
		name: string,
		age: number,
		sex: string,
		child: boolean,
		complaint: Text,
		department: string,
		airborne: boolean,
		called: boolean,
		at: string, -- the room the patient is in
		spot: string, -- where in that room: the room itself, or the test being done
	}?,
	answers: { [string]: Text },
	orders: { [string]: OrderView },
	treated: boolean?,
	worn: { string },
	washed: boolean?,
	-- After a patient, or after the shift:
	card: PatientCard?,
	report: Report?,
}

export type Outcome = { ok: boolean, message: Text? }

export type Machine = {
	id: string, -- makes the patients' ids unique
	members: { number }, -- the first one is the doctor
	ready: { [number]: boolean }, -- who has read the summary
	readyBy: number?,
	earned: { [number]: { xp: number, coins: number } },
	shift: ClinicConfig.Shift,
	departments: { string },
	room: string,
	generator: CaseGenerator.Generator,
	phase: string,
	number: number,
	recent: { string }, -- conditions
	names: { string }, -- of recent patients
	streak: number,
	bestStreak: number,
	xp: number,
	coins: number,
	patient: Patient,
	cards: { PatientCard },
	report: Report?,
}

local AVOID_RECENT = 2
local AVOID_NAMES = 5
local SOLO = 1 -- the member when nobody is named

local MESSAGES: { [string]: Text } = {
	calling = { ID = "Pasien dipanggil ke sini.", EN = "The patient is on the way here." },
	walking = { ID = "Pasien masih berjalan ke sini.", EN = "The patient is still walking here." },
	doctorOnly = {
		ID = "Dokter tim yang memutuskan terapi.",
		EN = "The team's doctor decides the treatment.",
	},
	notNow = { ID = "Belum bisa dilakukan sekarang.", EN = "You cannot do that yet." },
	wrongRoom = { ID = "Kamu harus di ruang yang tepat.", EN = "You need to be in the right room." },
	needsGear = {
		ID = "Pasien berisiko menular lewat udara. Pakai APD dulu di Ruang APD.",
		EN = "This patient may spread TB through the air. Put on protective equipment first.",
	},
	washFirst = {
		ID = "Cuci tangan dulu sebelum memakai APD.",
		EN = "Wash your hands before putting on equipment.",
	},
	donOrder = {
		ID = "Urutan memakai: masker N95, pelindung wajah, lalu sarung tangan.",
		EN = "Put on the N95 first, then the face shield, then the gloves.",
	},
	doffOrder = {
		ID = "Urutan melepas: sarung tangan, pelindung wajah, lalu masker N95.",
		EN = "Take off the gloves first, then the face shield, then the N95.",
	},
	washLast = {
		ID = "Lepas semua APD dulu, baru cuci tangan.",
		EN = "Take everything off, then wash your hands.",
	},
	resultsPending = {
		ID = "Masih ada pemeriksaan yang belum selesai. Selesaikan atau batalkan dulu.",
		EN = "A test is still open. Finish it or cancel it first.",
	},
	incomplete = {
		ID = "Pilih diagnosis dan terapi dulu.",
		EN = "Choose a diagnosis and a treatment first.",
	},
	weighFirst = {
		ID = "Dosis ini butuh berat badan. Timbang pasien dulu.",
		EN = "This dose needs a body weight. Weigh the patient first.",
	},
	incompletePlan = {
		ID = "Lengkapi rencana terapinya dulu.",
		EN = "Complete the treatment plan first.",
	},
	tookTooLong = {
		ID = "Pasien menunggu terlalu lama dan ditangani dokter lain.",
		EN = "The patient waited too long and another doctor took over.",
	},
}

local ShiftMachine = {}

local function has<T>(list: { T }, value: T): boolean
	return table.find(list, value) ~= nil
end

local function anyOrder(patient: Patient, status: string?): boolean
	for _, order in patient.orders do
		if not status or order.status == status then
			return true
		end
	end
	return false
end

type Stage = { id: string, needed: (Patient) -> boolean, complete: (Patient, Gear) -> boolean }

local function always(): boolean
	return true
end
local function isAirborne(patient: Patient): boolean
	return patient.case.condition.airborne == true
end
local function isTreated(patient: Patient): boolean
	return patient.treatment ~= nil
end

local STAGES: { Stage } = {
	{
		id = "Registration",
		needed = always,
		complete = function(patient)
			return patient.called
		end,
	},
	{
		id = "Protection",
		needed = isAirborne,
		complete = function(patient, gear)
			return gear.protected or isTreated(patient)
		end,
	},
	{
		id = "Anamnesis",
		needed = always,
		complete = function(patient)
			return isTreated(patient) or anyOrder(patient) or #patient.asked >= ClinicConfig.minQuestions
		end,
	},
	{
		id = "Workup",
		needed = always,
		complete = function(patient)
			return isTreated(patient)
				or (
					anyOrder(patient)
					and not anyOrder(patient, "ordered")
					and not anyOrder(patient, "processing")
				)
		end,
	},
	{ id = "Treatment", needed = always, complete = isTreated },
	{
		id = "Decontamination",
		needed = isAirborne,
		complete = function(patient, gear)
			return isTreated(patient) and (not gear.used or (#gear.worn == 0 and gear.washed))
		end,
	},
}

local function newGear(): Gear
	return { worn = {}, washed = false, protected = false, used = false, slips = 0 }
end

-- The stages this patient needs, and the position of the current one for a member. The
-- position is one past the end when everything is done.
local function stagesOf(patient: Patient, member: number): ({ string }, number)
	local list = {}
	local position: number? = nil
	local gear = patient.gear[member] or newGear()
	for _, stage in STAGES do
		if stage.needed(patient) then
			table.insert(list, stage.id)
			if not position and not stage.complete(patient, gear) then
				position = #list
			end
		end
	end
	return list, position or #list + 1
end

local function newPatient(self: Machine, now: number)
	local case = CaseGenerator.next(self.shift, self.departments, self.recent, self.generator, self.names)
	table.insert(self.recent, case.condition.id)
	if #self.recent > AVOID_RECENT then
		table.remove(self.recent, 1)
	end
	table.insert(self.names, case.name)
	if #self.names > AVOID_NAMES then
		table.remove(self.names, 1)
	end
	self.number += 1
	self.phase = "patient"
	self.ready = {}
	self.readyBy = nil
	local gear = {}
	for _, member in self.members do
		gear[member] = newGear()
	end
	self.patient = {
		case = case,
		endsAt = if self.shift.patience then now + self.shift.patience else nil,
		called = false,
		gear = gear,
		helpers = {},
		asked = {},
		orders = {},
		treatment = nil,
		notes = {},
	}
end

function ShiftMachine.shift(id: any): ClinicConfig.Shift?
	for _, shift in ClinicConfig.shifts do
		if shift.id == id then
			return shift
		end
	end
	return nil
end

function ShiftMachine.new(
	shift: ClinicConfig.Shift,
	room: string,
	generator: CaseGenerator.Generator,
	now: number,
	departments: { string },
	doctor: number?,
	id: string?
): Machine
	local first = doctor or SOLO
	local self: Machine = {
		id = id or "shift",
		members = { first },
		ready = {},
		earned = { [first] = { xp = 0, coins = 0 } },
		shift = shift,
		departments = departments,
		room = room,
		generator = generator,
		phase = "patient",
		number = 0,
		recent = {},
		names = {},
		streak = 0,
		bestStreak = 0,
		xp = 0,
		coins = 0,
		patient = nil :: any,
		cards = {},
		report = nil,
	}
	newPatient(self, now)
	return self
end

-- Scoring --------------------------------------------------------------------

local function contains(orders: { [string]: OrderState }, id: string): boolean
	local order = orders[id]
	return order ~= nil and order.status == "done"
end

local function nameOf(list: { any }, id: string): Text
	for _, entry in list do
		if entry.id == id then
			return entry.text
		end
	end
	return { ID = id, EN = id }
end

local function entry(list: { any }, id: any): any
	for _, item in list do
		if item.id == id then
			return item
		end
	end
	return nil
end

-- How much of the treatment plan is right (0 to 1), and what it should have been.
local function planShare(patient: Patient, therapy: Choices.Therapy): (number, Text)
	local case = patient.case
	local condition = case.condition
	local treatment: Treatment = patient.treatment or { diagnosis = "", therapy = "" }
	local weight = case.weight
	if therapy.widget == "Tablets" then
		local formula = condition.formula :: string
		local expected = Dosing.tablets(formula, weight)
		local name = nameOf(Choices.formulas, formula)
		local right = treatment.formula == formula and treatment.tablets == expected
		return if right then 1 else 0,
			{
				ID = `Dosis untuk {weight} kg: {expected} tablet {name.ID} per hari.`,
				EN = `Dose for {weight} kg: {expected} tablets of {name.EN} a day.`,
			}
	elseif therapy.widget == "Dose" then
		local id = therapy.plan :: string
		local plan = Dosing.plans[id]
		local expected = Dosing.correct(id)
		local amount = Dosing.amount(id, expected, weight)
		return if treatment.dose == expected then 1 else 0,
			{
				ID = `Dosis untuk {weight} kg: sekitar {amount} {plan.unit.ID}. {plan.guide.ID}.`,
				EN = `Dose for {weight} kg: about {amount} {plan.unit.EN}. {plan.guide.EN}.`,
			}
	end
	-- The checklist: each wrong step cancels a right one.
	local needed = condition.steps or {}
	local count = 0
	local wrong: { Text }, missing: { Text } = {}, {}
	for _, step in Choices.steps do
		local chosen = has(treatment.steps or {}, step.id)
		if has(needed, step.id) then
			if chosen then
				count += 1
			else
				table.insert(missing, step.text)
			end
		elseif chosen and not step.safe and not has(condition.fine or {}, step.id) then
			count -= 1
			table.insert(wrong, step.text)
		end
	end
	local note = { ID = "", EN = "" }
	local labels: { [string]: { string } } = {
		ID = { "Belum dilakukan", "Tidak tepat" },
		EN = { "Left out", "Not right here" },
	}
	for language, words in labels do
		local parts = {}
		for index, list in { missing, wrong } do
			local names = {}
			for _, text in list do
				table.insert(names, (text :: any)[language])
			end
			if #names > 0 then
				table.insert(parts, `{words[index]}: {table.concat(names, ", ")}.`)
			end
		end
		(note :: any)[language] = table.concat(parts, " ")
	end
	return math.max(0, count) / #needed, note
end

local function score(patient: Patient): ({ Row }, boolean, boolean, { Text })
	local points = ClinicConfig.points
	local condition = patient.case.condition
	local treatment = patient.treatment
	local rows: { Row } = {}
	local notes = table.clone(patient.notes)
	local function row(key: string, earned: number, possible: number)
		table.insert(rows, { key = key, earned = math.clamp(earned, 0, possible), possible = possible })
	end

	if condition.airborne then
		-- The average of everyone who put something on.
		local sum, count = 0, 0
		for _, gear in patient.gear do
			if gear.used then
				count += 1
				if gear.protected then
					sum += math.max(0, points.protection - gear.slips * points.protectionSlip)
				end
			end
		end
		row("protection", if count > 0 then sum / count else 0, points.protection)
	end

	local askedKeys = 0
	for _, question in condition.key do
		if has(patient.asked, question) then
			askedKeys += 1
		end
	end
	row("history", points.history * askedKeys / #condition.key, points.history)
	if askedKeys < #condition.key then
		for _, id in condition.key do
			if not has(patient.asked, id) then
				local question = Choices.questions[id]
				table.insert(notes, {
					ID = `Belum ditanyakan: "{question.ID}"`,
					EN = `Not asked: "{question.EN}"`,
				})
			end
		end
	end

	local earned, rightOrders = 0, true
	for _, order in Choices.orders do
		if has(condition.needs, order.id) then
			if contains(patient.orders, order.id) then
				earned += points.order
			else
				rightOrders = false
				table.insert(notes, {
					ID = `Pemeriksaan yang diperlukan tapi tidak dilakukan: {order.name.ID}.`,
					EN = `Needed but not done: {order.name.EN}.`,
				})
			end
		elseif contains(patient.orders, order.id) and not has(condition.useful, order.id) then
			earned -= points.wastedOrder
			rightOrders = false
			table.insert(notes, {
				ID = `Tidak diperlukan untuk pasien ini: {order.name.ID}.`,
				EN = `Not needed for this patient: {order.name.EN}.`,
			})
		end
	end
	row("orders", earned, points.order * #condition.needs)

	local rightDiagnosis = treatment ~= nil and treatment.diagnosis == condition.diagnosis
	row("diagnosis", if rightDiagnosis then points.diagnosis else 0, points.diagnosis)
	local rightTherapy = treatment ~= nil and treatment.therapy == condition.therapy
	row("therapy", if rightTherapy then points.therapy else 0, points.therapy)
	if treatment and not rightDiagnosis then
		local expected = nameOf(Choices.diagnoses, condition.diagnosis)
		table.insert(notes, { ID = `Diagnosis: {expected.ID}.`, EN = `Diagnosis: {expected.EN}.` })
	end
	if treatment and not rightTherapy then
		local expected = nameOf(Choices.therapies, condition.therapy)
		table.insert(notes, { ID = `Terapi: {expected.ID}.`, EN = `Treatment: {expected.EN}.` })
	end

	local rightDose = true
	local therapy = entry(Choices.therapies, condition.therapy)
	if therapy.widget then
		local share, note = planShare(patient, therapy)
		if not rightTherapy then
			share = 0
		end
		rightDose = share == 1
		row("dose", points.dose * share, points.dose)
		if treatment and not rightDose then
			table.insert(notes, note)
		end
	end
	return rows, rightDiagnosis and rightTherapy and rightDose, rightOrders, notes
end

local function accuracyOf(rows: { Row }): number
	local earned, possible = 0, 0
	for _, row in rows do
		earned += row.earned
		possible += row.possible
	end
	return if possible > 0 then earned / possible else 0
end

local function finishPatient(self: Machine, lost: boolean)
	local reward = ClinicConfig.reward
	local case = self.patient.case
	local rows, cured, rightOrders, notes = score(self.patient)
	local accuracy = accuracyOf(rows)
	if lost then
		cured = false
		accuracy = 0
		for _, row in rows do
			row.earned = 0
		end
		notes = { MESSAGES.tookTooLong }
	end
	self.streak = if cured and accuracy >= ClinicConfig.streakAccuracy then self.streak + 1 else 0
	self.bestStreak = math.max(self.bestStreak, self.streak)

	local xp = math.floor(reward.xpPerPatient * accuracy + 0.5)
	if cured then
		xp += reward.cured + reward.streakStep * math.min(self.streak, reward.streakMax)
	end
	if rightOrders and not lost then
		xp += reward.rightOrders
	end
	-- Only those who helped are paid, and a real team earns more.
	local helpers = {}
	for _, member in self.members do
		if self.patient.helpers[member] then
			table.insert(helpers, member)
		end
	end
	if #helpers > 1 then
		xp = math.floor(xp * (1 + ClinicConfig.teamBonus) + 0.5)
	end
	local coins = math.floor(xp * reward.coinsPerXp + 0.5)
	self.xp += xp
	self.coins += coins
	for _, member in helpers do
		self.earned[member].xp += xp
		self.earned[member].coins += coins
	end
	table.insert(self.cards, {
		name = case.name,
		condition = case.condition.id,
		conditionName = case.condition.name,
		cured = cured,
		lost = lost,
		accuracy = accuracy,
		rows = rows,
		notes = notes,
		lesson = case.condition.lesson,
		xp = xp,
		coins = coins,
		streak = self.streak,
		helpers = helpers,
	})
	table.clear(self.patient.gear)
	self.phase = "summary"
end

local function lostCount(self: Machine): number
	local count = 0
	for _, card in self.cards do
		if not card.cured then
			count += 1
		end
	end
	return count
end

local function isLastPatient(self: Machine): boolean
	local shift = self.shift
	return (shift.patients ~= nil and self.number >= shift.patients)
		or (shift.maxLost ~= nil and lostCount(self) >= shift.maxLost)
end

local function makeReport(self: Machine): Report
	local order: { string } = {}
	local sums: { [string]: Row } = {}
	for _, card in self.cards do
		for _, row in card.rows do
			local sum = sums[row.key]
			if not sum then
				sum = { key = row.key, earned = 0, possible = 0 }
				sums[row.key] = sum
				table.insert(order, row.key)
			end
			sum.earned += row.earned
			sum.possible += row.possible
		end
	end
	local rows = {}
	for _, key in { "protection", "history", "orders", "diagnosis", "therapy", "dose" } do
		if has(order, key) then
			table.insert(rows, sums[key])
		end
	end
	local accuracy = accuracyOf(rows)
	local grade = "C"
	for _, step in ClinicConfig.grades do
		if accuracy >= step.from then
			grade = step.id
			break
		end
	end
	return {
		shift = self.shift.id,
		grade = grade,
		accuracy = accuracy,
		patients = #self.cards,
		cured = #self.cards - lostCount(self),
		bestStreak = self.bestStreak,
		xp = self.xp,
		coins = self.coins,
		rows = rows,
		cards = self.cards,
	}
end

-- Actions --------------------------------------------------------------------

local function yes(message: Text?): Outcome
	return { ok = true, message = message }
end
local function no(key: string): Outcome
	return { ok = false, message = MESSAGES[key] }
end

-- A wrong turn with the protective equipment: turned down, and it costs points.
local function slip(patient: Patient, gear: Gear, key: string): Outcome
	gear.slips += 1
	if not table.find(patient.notes, MESSAGES[key]) then
		table.insert(patient.notes, MESSAGES[key])
	end
	return no(key)
end

-- Where a test is done. A plain examination takes place in the consulting room, and a
-- head CT in radiology.
local function roomFor(self: Machine, order: Choices.Order): string
	if order.id == "Exam" and self.patient.case.condition.scan then
		return "Radiology"
	end
	return order.room or self.room
end

local function questionsFor(patient: Patient): { string }
	return entry(Choices.departments, patient.case.condition.department).questions
end

type Handler = {
	stages: { string },
	place: (Machine, any) -> string?, -- nil: no such thing, so the request is ignored
	run: (Machine, Patient, any, number, Gear) -> Outcome,
	doctorOnly: boolean?,
}

local WITH_PATIENT = { "Anamnesis", "Workup", "Treatment" }
local GEARING = { "Protection", "Decontamination" }

-- Taken to the laboratory without the patient, and ready a little later.
local function isSample(order: string): boolean
	return entry(Choices.orders, order).room == "Lab"
end

local function isWhole(value: any, highest: number): boolean
	return type(value) == "number" and value % 1 == 0 and value >= 1 and value <= highest
end

-- A plan for each widget: the parts of the request that are used, or nil if they do not
-- make sense.
local PLANS: { [string]: (any, any) -> { [string]: any }? } = {
	Tablets = function(_, action)
		if not entry(Choices.formulas, action.formula) or not isWhole(action.tablets, Dosing.maxTablets) then
			return nil
		end
		return { formula = action.formula, tablets = action.tablets }
	end,
	Dose = function(therapy, action)
		return if isWhole(action.dose, #Dosing.plans[therapy.plan].choices)
			then { dose = action.dose }
			else nil
	end,
	Checklist = function(_, action)
		local wanted = action.steps
		if type(wanted) ~= "table" then
			return nil
		end
		local steps = {}
		for _, step in Choices.steps do
			if has(wanted, step.id) then
				table.insert(steps, step.id)
			end
		end
		return if #steps > 0 then { steps = steps } else nil
	end,
}

local function consult(self: Machine): string?
	return self.room
end
local function decon(): string?
	return "Decon"
end

local HANDLERS: { [string]: Handler } = {
	Call = {
		stages = { "Registration" },
		place = function()
			return "Reception"
		end,
		run = function(_, patient)
			patient.called = true
			return yes()
		end,
	},
	Wash = {
		stages = GEARING,
		place = decon,
		run = function(_, patient, _, _, gear)
			if patient.treatment and #gear.worn > 0 then
				return slip(patient, gear, "washLast")
			end
			gear.washed = true
			return yes()
		end,
	},
	Equip = {
		stages = { "Protection" },
		place = function(_, action)
			return if has(ClinicConfig.donning, action.item) then "Decon" else nil
		end,
		run = function(_, patient, action, _, gear)
			if not gear.washed then
				return slip(patient, gear, "washFirst")
			elseif has(gear.worn, action.item) then
				return yes()
			elseif ClinicConfig.donning[#gear.worn + 1] ~= action.item then
				return slip(patient, gear, "donOrder")
			end
			table.insert(gear.worn, action.item)
			gear.used = true
			if #gear.worn == #ClinicConfig.donning then
				gear.protected = true
				gear.washed = false -- the gloves have to come off before the next wash
			end
			return yes()
		end,
	},
	Remove = {
		stages = { "Decontamination" },
		place = function(_, action)
			return if has(ClinicConfig.doffing, action.item) then "Decon" else nil
		end,
		run = function(_, patient, action, _, gear)
			local index = table.find(gear.worn, action.item)
			if not index then
				return yes()
			end
			local position = #ClinicConfig.doffing - #gear.worn + 1
			if ClinicConfig.doffing[position] ~= action.item then
				return slip(patient, gear, "doffOrder")
			end
			table.remove(gear.worn, index)
			return yes()
		end,
	},
	Ask = {
		stages = WITH_PATIENT,
		place = function(self, action)
			return if type(action.question) == "string" and Choices.questions[action.question]
				then self.room
				else nil
		end,
		run = function(_, patient, action)
			if not has(questionsFor(patient), action.question) then
				return { ok = false }
			end
			if not has(patient.asked, action.question) then
				table.insert(patient.asked, action.question)
			end
			return yes(patient.case.answers[action.question])
		end,
	},
	-- Ordering a test again cancels it, as long as it has not been done.
	Order = {
		stages = WITH_PATIENT,
		place = function(self, action)
			return if entry(Choices.orders, action.order) then self.room else nil
		end,
		run = function(_, patient, action)
			local order = patient.orders[action.order]
			if not order then
				patient.orders[action.order] = { status = "ordered" }
			elseif order.status == "ordered" then
				patient.orders[action.order] = nil
			end
			return yes()
		end,
	},
	Examine = {
		stages = WITH_PATIENT,
		place = function(self, action)
			local order = entry(Choices.orders, action.order)
			return if order then roomFor(self, order) else nil
		end,
		run = function(_, patient, action, now)
			local order = patient.orders[action.order]
			if not order or order.status ~= "ordered" then
				return no("notNow")
			elseif isSample(action.order) then
				order.status = "processing"
				order.readyAt = now + ClinicConfig.labSeconds
			else
				order.status = "done"
			end
			return yes()
		end,
	},
	Treat = {
		stages = WITH_PATIENT,
		doctorOnly = true,
		place = consult,
		run = function(_, patient, action)
			if anyOrder(patient, "ordered") or anyOrder(patient, "processing") then
				return no("resultsPending")
			end
			local therapy = entry(Choices.therapies, action.therapy)
			if not therapy or not entry(Choices.diagnoses, action.diagnosis) then
				return no("incomplete")
			end
			local plan: { [string]: any }? = {}
			if therapy.widget then
				if therapy.widget ~= "Checklist" and not patient.orders.Vitals then
					return no("weighFirst")
				end
				plan = PLANS[therapy.widget](therapy, action)
			end
			if not plan then
				return no("incompletePlan")
			end
			patient.treatment = {
				diagnosis = action.diagnosis,
				therapy = action.therapy,
				formula = plan.formula,
				tablets = plan.tablets,
				dose = plan.dose,
				steps = plan.steps,
			}
			return yes()
		end,
	},
}

-- Where the player must stand for an action, or nil if there is no such action.
function ShiftMachine.placeFor(self: Machine, action: any): string?
	local handler = if type(action) == "table" and type(action.type) == "string"
		then HANDLERS[action.type]
		else nil
	return if handler then handler.place(self, action) else nil
end

-- The test that the patient goes to next.
local function nextTest(patient: Patient): string?
	local function isOpen(id: string?): boolean
		local order = if id then patient.orders[id] else nil
		return order ~= nil and order.status == "ordered"
	end
	if isOpen(patient.heading) then
		return patient.heading
	end
	for _, order in Choices.orders do
		if isOpen(order.id) then
			return order.id
		end
	end
	return nil
end

-- The room the patient belongs in now, and the spot there: the room itself, or the test.
local function whereIs(self: Machine): (string, string)
	local patient = self.patient
	if not patient.called then
		return "Reception", "Reception"
	end
	local test = nextTest(patient)
	-- The patient goes along to every test except those on a sample.
	if test and not isSample(test) then
		local isScan = test == "Exam" and patient.case.condition.scan ~= nil
		return roomFor(self, entry(Choices.orders, test)), if isScan then "Ct" else test
	end
	return self.room, self.room
end

-- For an action with the patient: nil if the patient is there, or why not.
local function patientMissing(self: Machine, action: any, hasArrived: boolean): Outcome?
	local patient = self.patient
	if action.type == "Examine" and not isSample(action.order) then
		local order = patient.orders[action.order]
		if order and order.status == "ordered" and nextTest(patient) ~= action.order then
			patient.heading = action.order
			return no("calling")
		end
		return if hasArrived then nil else no("walking")
	elseif action.type == "Ask" and not hasArrived and whereIs(self) == self.room then
		return no("walking")
	end
	return nil
end

-- Whether everybody is done with this patient.
local function isFinished(self: Machine): boolean
	if not self.patient.treatment then
		return false
	end
	for _, member in self.members do
		local list, position = stagesOf(self.patient, member)
		if position <= #list then
			return false
		end
	end
	return true
end

-- Does one action for a member who is in the right place, or says why not. `hasArrived`
-- tells whether the patient has reached the place they were sent to.
function ShiftMachine.act(
	self: Machine,
	action: any,
	isThere: boolean,
	now: number,
	member: number?,
	hasArrived: boolean?
): Outcome
	local who = member or SOLO
	if not ShiftMachine.placeFor(self, action) or self.phase ~= "patient" then
		return { ok = false }
	end
	local handler = HANDLERS[action.type]
	local patient = self.patient
	local gear = patient.gear[who]
	local stages, position = stagesOf(patient, who)
	local stage = stages[position]
	if not gear or position > #stages then
		return no("notNow")
	elseif not has(handler.stages, stage) then
		return no(if stage == "Protection" then "needsGear" else "notNow")
	elseif not isThere then
		return no("wrongRoom")
	elseif handler.doctorOnly and self.members[1] ~= who then
		return no("doctorOnly")
	end
	local missing = patientMissing(self, action, hasArrived ~= false)
	if missing then
		return missing
	end
	local outcome = handler.run(self, patient, action, now, gear)
	if outcome.ok then
		patient.helpers[who] = true
	end
	if isFinished(self) then
		finishPatient(self, false)
	elseif patient.treatment and not patient.deconBy then
		local list, following = stagesOf(patient, who)
		if following > #list then
			patient.deconBy = now + ClinicConfig.teamWait
		end
	end
	return outcome
end

-- To the next patient or to the report.
local function goOn(self: Machine, now: number)
	if isLastPatient(self) then
		self.phase = "report"
		self.report = makeReport(self)
	else
		newPatient(self, now)
	end
end

local function everyoneReady(self: Machine): boolean
	for _, member in self.members do
		if not self.ready[member] then
			return false
		end
	end
	return true
end

-- A member has read the summary. The shift goes on when all have, or a little later.
function ShiftMachine.advance(self: Machine, now: number, member: number?)
	if self.phase ~= "summary" then
		return
	end
	self.ready[member or SOLO] = true
	if everyoneReady(self) then
		goOn(self, now)
	elseif not self.readyBy then
		self.readyBy = now + ClinicConfig.teamWait
	end
end

-- Members ---------------------------------------------------------------------

function ShiftMachine.canJoin(self: Machine): boolean
	return self.phase ~= "report" and #self.members < ClinicConfig.teamMax
end

function ShiftMachine.join(self: Machine, member: number): boolean
	if has(self.members, member) or not ShiftMachine.canJoin(self) then
		return false
	end
	table.insert(self.members, member)
	self.earned[member] = { xp = 0, coins = 0 }
	if self.phase == "patient" then
		self.patient.gear[member] = newGear()
	end
	return true
end

-- The next member becomes the doctor when the doctor leaves. Returns how many are left.
function ShiftMachine.leave(self: Machine, member: number, now: number): number
	local index = table.find(self.members, member)
	if index then
		table.remove(self.members, index)
		self.patient.gear[member] = nil
		self.ready[member] = nil
	end
	if #self.members > 0 then
		if self.phase == "patient" and isFinished(self) then
			finishPatient(self, false)
		elseif self.phase == "summary" and next(self.ready) and everyoneReady(self) then
			goOn(self, now)
		end
	end
	return #self.members
end

-- Lets time pass. Returns true if something changed.
function ShiftMachine.tick(self: Machine, now: number): boolean
	if self.phase == "summary" and self.readyBy and now >= self.readyBy then
		goOn(self, now)
		return true
	elseif self.phase ~= "patient" then
		return false
	end
	local patient = self.patient
	if patient.deconBy and now >= patient.deconBy then
		finishPatient(self, false)
		return true
	end
	if patient.endsAt and now >= patient.endsAt and not patient.treatment then
		finishPatient(self, true)
		return true
	end
	local changed = false
	for _, order in patient.orders do
		if order.status == "processing" and order.readyAt and now >= order.readyAt then
			order.status = "done"
			order.readyAt = nil
			changed = true
		end
	end
	return changed
end

-- What the client may see -----------------------------------------------------

local function goalOf(self: Machine, stage: string): Goal
	local patient = self.patient
	if stage == "Registration" then
		return { key = "goalCall", place = "Reception" }
	elseif stage == "Protection" then
		return { key = "goalProtect", place = "Decon" }
	elseif stage == "Decontamination" then
		return { key = "goalDecon", place = "Decon" }
	elseif stage == "Workup" then
		local test = nextTest(patient)
		if test then
			return {
				key = "goalExamine",
				place = roomFor(self, entry(Choices.orders, test)),
				order = test,
			}
		end
		if anyOrder(patient, "processing") then
			return { key = "goalWait", place = self.room }
		end
		return { key = "goalOrder", place = self.room }
	end
	return { key = if stage == "Treatment" then "goalTreat" else "goalAsk", place = self.room }
end

-- What each finished test shows.
local function result(view: OrderView, id: string, case: CaseGenerator.Case)
	local condition = case.condition
	local normal = Choices.normal
	if id == "Xray" then
		view.film = condition.film or normal.film
		view.text = condition.filmText or normal.filmText
	elseif id == "Sputum" then
		view.text = condition.sputum or normal.sputum
	elseif id == "Blood" then
		view.text = condition.blood or normal.blood
	elseif id == "Glucose" then
		view.glucose = case.glucose
	elseif id == "Ecg" then
		view.rhythm = condition.rhythm or normal.rhythm
		view.text = condition.ecgText or normal.ecgText
	elseif id == "Exam" then
		view.film = condition.scan
		view.text = condition.exam or normal.exam
	else
		view.text = condition.lungs or normal.lungs
		view.readings = {
			weight = case.weight,
			temperature = case.temperature,
			breaths = case.breaths,
			pulse = case.pulse,
			oxygen = case.oxygen,
			systolic = case.systolic,
			diastolic = case.diastolic,
		}
	end
end

local function orderViews(self: Machine): { [string]: OrderView }
	local patient = self.patient
	local views = {}
	for id, order in patient.orders do
		local view: OrderView = {
			status = order.status,
			readyAt = order.readyAt,
			room = roomFor(self, entry(Choices.orders, id)),
		}
		if order.status == "done" then
			result(view, id, patient.case)
		end
		views[id] = view
	end
	return views
end

-- The card or report with this member's own reward.
local function withReward(self: Machine, card: PatientCard, member: number): PatientCard
	if table.find(card.helpers, member) then
		return card
	end
	local copy = table.clone(card)
	copy.xp, copy.coins = 0, 0
	return copy
end

-- What a member may see.
function ShiftMachine.snapshot(self: Machine, member: number?): Snapshot
	local who = member or SOLO
	local shift = self.shift
	local gear = self.patient.gear[who] or newGear()
	local team = {}
	for index, id in self.members do
		table.insert(team, { id = id, name = "", role = if index == 1 then "Doctor" else "Nurse" })
	end
	local view: Snapshot = {
		phase = self.phase,
		shift = shift.id,
		number = self.number,
		total = shift.patients,
		lives = if shift.maxLost then shift.maxLost - lostCount(self) else nil,
		streak = self.streak,
		xp = self.xp,
		room = self.room,
		role = if self.members[1] == who then "Doctor" else "Nurse",
		team = team,
		waiting = self.phase == "summary" and self.ready[who] == true,
		worn = table.clone(gear.worn),
		answers = {},
		orders = {},
	}
	if self.phase == "summary" then
		view.card = withReward(self, self.cards[#self.cards], who)
	elseif self.phase == "report" then
		local report = table.clone(self.report :: Report)
		local earned = self.earned[who]
		report.xp, report.coins = earned.xp, earned.coins
		view.report = report
	else
		local patient = self.patient
		local case = patient.case
		local stages, position = stagesOf(patient, who)
		-- Someone can be done while others are still taking off their equipment.
		local isDone = position > #stages
		local stage = if isDone then "Team" else stages[position]
		position = math.min(position, #stages)
		local goal: Goal = if isDone then { key = "goalTeam", place = self.room } else goalOf(self, stage)
		for _, question in patient.asked do
			view.answers[question] = case.answers[question]
		end
		local at, spot = whereIs(self)
		view.stage = stage
		view.stagePosition = position
		view.stages = stages
		view.goal = goal
		view.endsAt = if patient.treatment then nil else patient.endsAt
		view.patient = {
			id = `{self.id}:{self.number}`,
			name = case.name,
			age = case.age,
			sex = case.sex,
			child = case.condition.child == true,
			complaint = case.complaint,
			department = case.condition.department,
			airborne = case.condition.airborne == true,
			called = patient.called,
			at = at,
			spot = spot,
		}
		view.orders = orderViews(self)
		view.treated = patient.treatment ~= nil
		view.washed = gear.washed
	end
	return view
end

return ShiftMachine
