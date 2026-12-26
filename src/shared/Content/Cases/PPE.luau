-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- washMethod is the second hand wash: "HandRub" (alcohol) or "Sink" (soap scrub).
return {
	{
		id = "ppe_01",
		patient = {
			name = "-",
			age = 0,
			sex = "M",
			job = { ID = "-", EN = "-" },
			address = "-",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Tangan Anda bersih. Pasang lalu lepas PPE tanpa faceshield.",
			EN = "Your hands are clean. Put on and take off PPE without a face shield.",
		},
		data = {
			washMethod = "HandRub",
		},
	},
	{
		id = "ppe_02",
		patient = {
			name = "-",
			age = 0,
			sex = "M",
			job = { ID = "-", EN = "-" },
			address = "-",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Tangan Anda kotor. Pasang lalu lepas PPE dengan faceshield.",
			EN = "Your hands are dirty. Put on and take off PPE with a face shield.",
		},
		data = {
			washMethod = "Sink",
			include = { "faceshield" },
		},
	},
	{
		id = "ppe_03",
		patient = {
			name = "-",
			age = 0,
			sex = "M",
			job = { ID = "-", EN = "-" },
			address = "-",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Tangan Anda bersih dan ada risiko percikan. Pasang lalu lepas PPE dengan faceshield.",
			EN = "Your hands are clean and there is a splash risk. Put on and take off PPE with a face shield.",
		},
		data = {
			washMethod = "HandRub",
			include = { "faceshield" },
		},
	},
}
