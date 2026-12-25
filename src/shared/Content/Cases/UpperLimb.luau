-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `findings` replace the normal findings of the checklist; `answers` replace the
-- normal answers. Leave both out for a healthy patient.
-- `romStyle` is what the examiner asks for: "Active" or "Passive". `moves` replace
-- the normal result of a movement; that movement also looks limited.
return {
	{
		id = "upper_01",
		patient = {
			name = "Agus Wibowo",
			age = 28,
			sex = "M",
			job = { ID = "Pekerja tambang", EN = "Mine worker" },
			address = "Boyolali",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pemeriksaan rutin ekstremitas superior. Lakukan ROM aktif.",
			EN = "Routine check of the upper limbs. Test active movement.",
		},
		data = {
			romStyle = "Active",
			replies = {
				ask_complaint = { ID = "Tidak ada keluhan.", EN = "No complaints." },
			},
		},
	},
	{
		id = "upper_02",
		patient = {
			name = "Rina Kusuma",
			age = 52,
			sex = "F",
			job = { ID = "Pedagang", EN = "Shopkeeper" },
			address = "Sukoharjo",
			marital = { ID = "Janda", EN = "Widowed" },
		},
		intro = {
			ID = "Pasien sulit mengangkat lengan kanan. Periksa ekstremitas superior. Lakukan ROM pasif.",
			EN = "The patient struggles to lift the right arm. Examine the upper limbs. Test passive movement.",
		},
		data = {
			romStyle = "Passive",
			replies = {
				ask_complaint = {
					ID = "Bahu kanan saya kaku dan nyeri.",
					EN = "My right shoulder is stiff and painful.",
				},
			},
			findings = {
				["Palpate:ShoulderFront"] = {
					ID = "Nyeri tekan di bahu kanan depan.",
					EN = "Tender at the front of the right shoulder.",
				},
			},
			moves = {
				["Shoulder:FlexExt"] = {
					ID = "Fleksi kanan hanya 0–90°, kiri 0–180°.",
					EN = "Right flexion only 0–90°, left 0–180°.",
				},
				["Shoulder:AbdAdd"] = {
					ID = "Abduksi kanan hanya 0–80°, kiri 0–180°.",
					EN = "Right abduction only 0–80°, left 0–180°.",
				},
				["Shoulder:Rotation"] = {
					ID = "Rotasi eksternal kanan hanya 0–20°.",
					EN = "Right external rotation only 0–20°.",
				},
			},
			answers = { palpation_result = "shoulder_tender", rom_result = "shoulder_limited" },
		},
	},
	{
		id = "upper_03",
		patient = {
			name = "Joko Prasetyo",
			age = 60,
			sex = "M",
			job = { ID = "Petani", EN = "Farmer" },
			address = "Wonogiri",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien nyeri siku kanan saat mencangkul. Periksa ekstremitas superior. Lakukan ROM aktif.",
			EN = "Right elbow pain when hoeing. Examine the upper limbs. Test active movement.",
		},
		data = {
			romStyle = "Active",
			replies = {
				ask_complaint = { ID = "Siku kanan saya nyeri.", EN = "My right elbow hurts." },
			},
			findings = {
				["Palpate:ElbowSide"] = {
					ID = "“Aduh!” Nyeri tekan epikondilus lateral kanan.",
					EN = "“Ouch!” Tender over the right outer elbow.",
				},
			},
			answers = { palpation_result = "elbow_tender" },
		},
	},
}
