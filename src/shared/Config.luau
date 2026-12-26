--!strict
-- Every number that changes how the game plays. Station content is in Content/.

local Config = {
	-- Room numbers and exam order.
	stationOrder = {
		"Anamnesis",
		"PPE",
		"Thorax",
		"Abdomen",
		"Anthropometry",
		"UpperLimb",
		"LowerLimb",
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
		variation = { weight = 0.1, babyWeight = 0.05, height = 0.3, waist = 0.4, hip = 0.4, arm = 0.2 },
		-- The scale starts off zero by an amount in this range (kg), added or subtracted.
		scaleError = { min = 0.8, max = 1.8 },
		babyScaleError = { min = 0.2, max = 0.5 },
		-- How far a typed answer may be from the correct one.
		tolerance = { average = 0.1, bmi = 0.2, whr = 0.01 },
	},

	-- How close, in studs, the player must stand to use something.
	reach = 11,

	limits = {
		actionsPerSecond = 8,
		actionBurst = 12,
	},

	dataStore = {
		name = "OsceBestScores_v1",
		attempts = 4,
		firstRetryDelay = 1,
		reloadAfter = 20, -- seconds between rounds when the saved progress cannot be read
	},
}

return Config
