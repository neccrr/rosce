--!strict
-- Every number that changes how hospital shifts play. Patients are in Content/Clinic.

export type Shift = {
	id: string,
	patients: number?, -- nil keeps going until `maxLost`
	maxLost: number?, -- the shift ends after this many patients not treated correctly
	patience: number?, -- seconds before the patient is handed to another doctor
	urgent: number, -- how often the next patient is an emergency, from 0 to 1
}

local shifts: { Shift } = {
	{
		id = "Morning",
		patients = 5,
		urgent = 0,
	},
	{
		id = "Emergency",
		patients = 5,
		patience = 300,
		urgent = 0.6,
	},
	{
		id = "Endless",
		maxLost = 3,
		urgent = 0.15,
	},
}

return {
	shifts = shifts,

	-- The rank that opens each department. The names and patients are in Content/Clinic.
	departmentRank = { Lung = 1, Tropical = 1, Internal = 2, OrthoChild = 2, Neuro = 3 },
	-- In Studio every department is open, so all of them can be tried.
	openAllInStudio = true,

	-- The rooms patients are seen in. A player can claim one of them.
	consultRooms = {
		"Consult1",
		"Consult2",
		"Consult3",
		"Consult4",
		"Consult5",
		"Consult6",
		"Consult7",
		"Consult8",
	},

	-- Put on in this order, taken off in `doffing` order.
	donning = { "N95", "FaceShield", "Gloves" },
	doffing = { "Gloves", "FaceShield", "N95" },

	patientSpeed = 14, -- studs a second; a player walks 16

	-- Teams: the doctor who started the shift, and up to three nurses.
	teamMax = 4,
	teamBonus = 0.2, -- more XP and coins when at least two people helped a patient
	teamRequestSeconds = 20, -- to answer someone who wants to join
	teamWait = 30, -- seconds the others get to take off their equipment or read the summary

	minQuestions = 3,
	labSeconds = 5,

	points = {
		protection = 2,
		protectionSlip = 0.5, -- lost for each wrong turn with the protective equipment
		history = 2,
		order = 1, -- for each test the patient needs
		wastedOrder = 0.5, -- lost for each test that does not help
		diagnosis = 3,
		therapy = 2,
		dose = 2,
	},

	reward = {
		xpPerPatient = 100, -- at 100% accuracy
		cured = 20,
		rightOrders = 15,
		streakStep = 5,
		streakMax = 10,
		coinsPerXp = 0.2,
	},
	streakAccuracy = 0.9,

	-- Lowest accuracy for each grade, best first.
	grades = {
		{ id = "S", from = 0.95 },
		{ id = "A", from = 0.85 },
		{ id = "B", from = 0.7 },
		{ id = "C", from = 0 },
	},

	ranks = {
		{ id = "Koas", xp = 0, title = { ID = "Koas", EN = "Clinical Clerk" } },
		{ id = "Umum", xp = 1000, title = { ID = "Dokter Umum", EN = "General Practitioner" } },
		{ id = "Spesialis", xp = 4000, title = { ID = "Spesialis", EN = "Specialist" } },
		{ id = "Kepala", xp = 12000, title = { ID = "Kepala Rumah Sakit", EN = "Chief of Medicine" } },
	},

	dataStore = "ClinicProfiles_v1",
}
