--!strict
-- Every number that changes how clinic shifts play. Patients are in Content/Clinic.

export type Shift = {
	id: string,
	patients: number?, -- nil keeps going until `maxLost`
	maxLost: number?, -- the shift ends after this many patients not treated correctly
	patience: number?, -- seconds before the patient is handed to another doctor
	weights: { [string]: number }, -- how often each group of conditions comes in
}

local shifts: { Shift } = {
	{
		id = "Morning",
		patients = 5,
		weights = { tb = 4, lookalike = 5, resistant = 1, urgent = 0 },
	},
	{
		id = "Emergency",
		patients = 5,
		patience = 300,
		weights = { tb = 2, lookalike = 2, resistant = 1, urgent = 5 },
	},
	{
		id = "Endless",
		maxLost = 3,
		weights = { tb = 4, lookalike = 4, resistant = 1, urgent = 2 },
	},
}

return {
	shifts = shifts,

	-- The rooms patients are seen in. Each new shift takes the quietest one.
	consultRooms = { "Consult1", "Consult2" },

	-- Put on in this order, taken off in `doffing` order.
	donning = { "N95", "FaceShield", "Gloves" },
	doffing = { "Gloves", "FaceShield", "N95" },

	minQuestions = 3,
	labSeconds = 12,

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
		{ id = "Paru", xp = 4000, title = { ID = "Spesialis Paru", EN = "Pulmonologist" } },
		{ id = "Kepala", xp = 12000, title = { ID = "Kepala Klinik", EN = "Chief of Medicine" } },
	},

	dataStore = "ClinicProfiles_v1",
}
