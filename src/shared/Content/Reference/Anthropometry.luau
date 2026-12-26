-- Tables from the skills lab notes, except the growth values, which are the WHO
-- Child Growth Standards (WHO `anthro` reference data).
return {
	-- Asia-Pacific BMI classes (kg/m2), lowest first. `below` is the first value
	-- that no longer belongs to the class; the last class has none.
	bmiClasses = {
		{ id = "underweight", below = 18.5, text = { ID = "Underweight", EN = "Underweight" } },
		{ id = "normal", below = 23, text = { ID = "Normal", EN = "Normal" } },
		{ id = "at_risk", below = 25, text = { ID = "Overweight: at risk", EN = "Overweight: at risk" } },
		{ id = "obese1", below = 30, text = { ID = "Obesitas kelas I", EN = "Obese class I" } },
		{ id = "obese2", text = { ID = "Obesitas kelas II", EN = "Obese class II" } },
	},

	-- Bray (1990): waist-to-hip ratio at or above which there is a risk.
	whrCutoff = { M = 0.95, F = 0.80 },
	whrRisks = {
		{ id = "normal", text = { ID = "Aman", EN = "Safe" } },
		{ id = "raised", text = { ID = "Berisiko", EN = "At risk" } },
	},

	-- Upper arm of women of childbearing age (cm).
	armCutoff = 23.5,
	armRisks = {
		{ id = "normal", text = { ID = "Normal", EN = "Normal" } },
		{ id = "raised", text = { ID = "Berisiko KEK", EN = "Risk of energy deficiency" } },
	},

	-- Height for age, 0–60 months. `below` and `upTo` are z-scores.
	heightForAge = {
		{ id = "severe", below = -3, text = { ID = "Sangat pendek", EN = "Severely stunted" } },
		{ id = "stunted", below = -2, text = { ID = "Pendek", EN = "Stunted" } },
		{ id = "normal", upTo = 3, text = { ID = "Normal", EN = "Normal" } },
		{ id = "tall", text = { ID = "Tinggi", EN = "Tall" } },
	},
	-- BMI for age, 0–60 months.
	bmiForAge = {
		{ id = "severe", below = -3, text = { ID = "Gizi buruk", EN = "Severely wasted" } },
		{ id = "wasted", below = -2, text = { ID = "Gizi kurang", EN = "Wasted" } },
		{ id = "normal", upTo = 1, text = { ID = "Gizi normal", EN = "Normal" } },
		{ id = "risk", upTo = 2, text = { ID = "Berisiko gizi lebih", EN = "Risk of overweight" } },
		{ id = "over", upTo = 3, text = { ID = "Gizi lebih", EN = "Overweight" } },
		{ id = "obese", text = { ID = "Obesitas", EN = "Obese" } },
	},

	readingLabels = {
		ScaleDisplay = { ID = "Berat", EN = "Weight" },
		BabyScaleDisplay = { ID = "Berat bayi", EN = "Baby weight" },
		HeadBar = { ID = "Tinggi", EN = "Height" },
		FootBoard = { ID = "Panjang badan", EN = "Length" },
	},
}
