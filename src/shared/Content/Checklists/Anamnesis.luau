return {
	station = "Anamnesis",
	title = { ID = "Anamnesis", EN = "History Taking" },
	posture = "Sit",
	dialogue = { "start_now" },
	sections = {
		{
			id = "opening",
			title = { ID = "Pembukaan", EN = "Opening" },
			steps = {
				"greet",
				{
					id = "explain_anamnesis",
					text = { ID = "Jelaskan apa itu anamnesis", EN = "Explain what history taking is" },
					action = { type = "Say", choice = "explain_anamnesis" },
				},
				"consent",
				"comfortable",
				"identity",
			},
		},
		{
			id = "illness",
			title = { ID = "RPS", EN = "Present illness" },
			after = { "consent" },
			steps = {
				{
					id = "complaint",
					text = { ID = "RPS: keluhan utama", EN = "Main complaint" },
					action = { type = "Say", choice = "ask_complaint" },
					points = 2,
				},
				{
					id = "location",
					text = { ID = "Lokasi", EN = "Location" },
					action = { type = "Say", choice = "ask_location" },
				},
				{
					id = "onset",
					text = { ID = "Onset dan kronologi", EN = "Onset and course" },
					action = { type = "Say", choice = "ask_onset" },
				},
				{
					id = "quality",
					text = { ID = "Kualitas", EN = "Quality" },
					action = { type = "Say", choice = "ask_quality" },
				},
				{
					id = "quantity",
					text = { ID = "Kuantitas", EN = "Severity and frequency" },
					action = { type = "Say", choice = "ask_quantity" },
				},
				{
					id = "worse",
					text = { ID = "Faktor pemberat", EN = "Aggravating factors" },
					action = { type = "Say", choice = "ask_worse" },
				},
				{
					id = "better",
					text = { ID = "Faktor peringan", EN = "Relieving factors" },
					action = { type = "Say", choice = "ask_better" },
				},
				{
					id = "other",
					text = { ID = "Keluhan lain", EN = "Other complaints" },
					action = { type = "Say", choice = "ask_other" },
				},
			},
		},
		{
			id = "past",
			title = { ID = "RPD", EN = "Past history" },
			after = { "consent" },
			steps = {
				{
					id = "similar",
					text = {
						ID = "Pernah merasakan hal serupa sebelumnya?",
						EN = "Has this happened before?",
					},
					action = { type = "Say", choice = "ask_similar" },
				},
				{
					id = "chronic",
					text = { ID = "Hipertensi, diabetes", EN = "High blood pressure, diabetes" },
					action = { type = "Say", choice = "ask_chronic" },
				},
				{
					id = "admission",
					text = {
						ID = "Riwayat rawat inap, trauma, alergi, obat",
						EN = "Admissions, injuries, allergies, medicines",
					},
					action = { type = "Say", choice = { "ask_admission", "ask_allergy" } },
				},
			},
		},
		{
			id = "family",
			title = { ID = "RPK", EN = "Family history" },
			after = { "consent" },
			steps = {
				{
					id = "family_same",
					text = { ID = "Ada yang merasakan hal yang sama?", EN = "Anyone with the same problem?" },
					action = { type = "Say", choice = "ask_family_same" },
				},
				{
					id = "family_chronic",
					text = {
						ID = "Riwayat hipertensi, diabetes di keluarga",
						EN = "Family history of high blood pressure, diabetes",
					},
					action = { type = "Say", choice = "ask_family_chronic" },
				},
			},
		},
		{
			id = "social",
			title = { ID = "Sosial ekonomi & kebiasaan", EN = "Social history and habits" },
			after = { "consent" },
			steps = {
				{
					id = "habits",
					text = { ID = "Merokok, alkohol, olahraga?", EN = "Smoking, alcohol, exercise" },
					action = { type = "Say", choice = "ask_habits" },
				},
				{
					id = "diet",
					text = { ID = "Pola makan, pola tidur?", EN = "Diet and sleep" },
					action = { type = "Say", choice = "ask_diet" },
				},
				{
					id = "environment",
					text = { ID = "Kondisi lingkungan?", EN = "Living conditions" },
					action = { type = "Say", choice = "ask_environment" },
				},
			},
		},
		{
			id = "closing",
			title = { ID = "Penutupan", EN = "Closing" },
			after = { "complaint" },
			steps = {
				{
					id = "summary",
					text = { ID = "Rangkuman", EN = "Summary" },
					action = { type = "Say", choice = "summarise" },
				},
				"anything_to_add",
				"any_questions",
				"thanks",
			},
		},
	},
}
