-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `findings` replace the normal findings of the checklist; `answers` replace the
-- normal answers. Leave both out for a healthy patient.
return {
	{
		id = "abdomen_01",
		patient = {
			name = "Siti Rahmawati",
			age = 34,
			sex = "F",
			job = { ID = "Guru", EN = "Teacher" },
			address = "Klaten",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pemeriksaan kesehatan rutin. Lakukan pemeriksaan fisik abdomen.",
			EN = "Routine check. Examine the abdomen.",
		},
		data = {
			replies = {
				ask_complaint = {
					ID = "Tidak ada keluhan, hanya periksa rutin.",
					EN = "No complaints, just a check-up.",
				},
			},
		},
	},
	{
		id = "abdomen_02",
		patient = {
			name = "Agus Wibowo",
			age = 28,
			sex = "M",
			job = { ID = "Pekerja tambang", EN = "Mine worker" },
			address = "Boyolali",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien demam dan nyeri perut kanan atas. Lakukan pemeriksaan fisik abdomen.",
			EN = "Fever and right upper belly pain. Examine the abdomen.",
		},
		data = {
			replies = {
				ask_complaint = {
					ID = "Perut kanan atas saya nyeri.",
					EN = "The upper right of my belly hurts.",
				},
			},
			findings = {
				["Palpate:RightUpper"] = {
					ID = "“Aduh!” Nyeri tekan kanan atas.",
					EN = "“Ouch!” Tender in the right upper quadrant.",
				},
				["PalpateDeep:RightUpper"] = {
					ID = "Hepar teraba 3 cm di bawah arkus kosta, nyeri.",
					EN = "The liver is 3 cm below the ribs and tender.",
				},
			},
			answers = { palpation_result = "ruq_tender" },
		},
	},
	{
		id = "abdomen_03",
		patient = {
			name = "Dewi Lestari",
			age = 22,
			sex = "F",
			job = { ID = "Mahasiswi", EN = "Student" },
			address = "Surakarta",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien nyeri perut kanan bawah sejak kemarin. Lakukan pemeriksaan fisik abdomen.",
			EN = "Right lower belly pain since yesterday. Examine the abdomen.",
		},
		data = {
			replies = {
				ask_complaint = {
					ID = "Perut kanan bawah saya nyeri.",
					EN = "The lower right of my belly hurts.",
				},
			},
			findings = {
				["Palpate:RightLower"] = {
					ID = "“Aduh!” Nyeri tekan kanan bawah.",
					EN = "“Ouch!” Tender in the right lower quadrant.",
				},
				["PalpateDeep:RightLower"] = {
					ID = "Nyeri tekan dan nyeri lepas, tidak ada massa.",
					EN = "Tender, with rebound pain. No mass.",
				},
			},
			answers = { palpation_result = "rlq_tender" },
		},
	},
}
