--!strict
-- Every number that changes how the game plays. Station content is in Content/.

local Config = {
	-- Circuit order. Stations without content yet are shown as "coming soon".
	stationOrder = {
		"MedicalInterview",
		"PPE",
		"PhysicalExam",
		"Anthropometry",
		"LimbExam",
		"Integrated",
	},

	-- Seconds per station in Exam mode. A checklist can override it with `timeLimit`.
	defaultTimeLimit = 7 * 60,

	defaultLanguage = "ID",

	scoring = {
		-- Share of the points kept when a step is done before its prerequisites.
		outOfOrderFactor = 0.5,
		-- Points lost for each action that matches no step. 0 means no penalty.
		wrongActionPenalty = 0,
	},

	anthropometry = {
		-- Largest random difference between a reading and the true value.
		variation = { weight = 0.1, height = 0.3, waist = 0.4, hip = 0.4, arm = 0.2 },
		-- The scale starts off zero by an amount in this range (kg), added or subtracted.
		scaleError = { min = 0.8, max = 1.8 },
		-- How far a typed answer may be from the correct one.
		tolerance = { average = 0.1, bmi = 0.2, whr = 0.01 },
	},

	limits = {
		actionsPerSecond = 8,
		actionBurst = 12,
	},

	dataStore = {
		name = "OsceBestScores_v1",
		attempts = 4,
		firstRetryDelay = 1,
	},
}

return Config
