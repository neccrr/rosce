-- PLACEHOLDER CONTENT: replace with your faculty's cases.
-- weightKg, heightCm, waistCm, hipCm and armCm are the patient's true values.
return {
	{
		id = "anthro_01",
		patient = { name = "Budi Santoso", age = 21, sex = "M" },
		intro = {
			ID = "Mahasiswa datang untuk pemeriksaan kesehatan rutin. Lakukan pemeriksaan antropometri.",
			EN = "A student attends a routine health check. Perform an anthropometric examination.",
		},
		data = { weightKg = 63.4, heightCm = 170.2, waistCm = 78.0, hipCm = 94.0, armCm = 27.5 },
	},
	{
		id = "anthro_02",
		patient = { name = "Siti Rahmawati", age = 34, sex = "F" },
		intro = {
			ID = "Pasien ingin menurunkan berat badan. Lakukan pemeriksaan antropometri.",
			EN = "The patient would like to lose weight. Perform an anthropometric examination.",
		},
		data = { weightKg = 68.2, heightCm = 155.4, waistCm = 91.0, hipCm = 101.0, armCm = 32.0 },
	},
	{
		id = "anthro_03",
		patient = { name = "Dewi Lestari", age = 19, sex = "F" },
		intro = {
			ID = "Pasien mengeluh berat badannya sulit naik. Lakukan pemeriksaan antropometri.",
			EN = "The patient finds it hard to gain weight. Perform an anthropometric examination.",
		},
		data = { weightKg = 42.6, heightCm = 158.6, waistCm = 62.0, hipCm = 84.0, armCm = 21.5 },
	},
}
