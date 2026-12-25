-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `findings` replace the normal findings of the checklist; `answers` replace the
-- normal answers. Leave both out for a healthy patient.
-- `romStyle` is what the examiner asks for: "Active" or "Passive". `moves` replace
-- the normal result of a movement; that movement also looks limited.
return {
	{
		id = "lower_01",
		patient = {
			name = "Dewi Lestari",
			age = 22,
			sex = "F",
			job = { ID = "Mahasiswi", EN = "Student" },
			address = "Surakarta",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pemeriksaan rutin ekstremitas inferior. Lakukan ROM aktif.",
			EN = "Routine check of the lower limbs. Test active movement.",
		},
		data = {
			romStyle = "Active",
			replies = {
				ask_complaint = { ID = "Tidak ada keluhan.", EN = "No complaints." },
			},
		},
	},
	{
		id = "lower_02",
		patient = {
			name = "Joko Prasetyo",
			age = 60,
			sex = "M",
			job = { ID = "Petani", EN = "Farmer" },
			address = "Wonogiri",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien nyeri lutut kanan saat naik tangga. Periksa ekstremitas inferior. Lakukan ROM pasif.",
			EN = "Right knee pain on stairs. Examine the lower limbs. Test passive movement.",
		},
		data = {
			romStyle = "Passive",
			replies = {
				ask_complaint = {
					ID = "Lutut kanan saya nyeri dan kaku.",
					EN = "My right knee is painful and stiff.",
				},
			},
			findings = {
				["Look:KneeFront"] = {
					ID = "Genu varum ringan di kedua lutut.",
					EN = "Mild bow legs on both sides.",
				},
				["Palpate:KneeFront"] = {
					ID = "Lutut kanan hangat dan nyeri tekan.",
					EN = "The right knee is warm and tender.",
				},
			},
			moves = {
				["Knee:FlexExt"] = {
					ID = "Fleksi kanan hanya 0–95° dengan krepitasi, kiri 0–135°.",
					EN = "Right flexion only 0–95° with crepitus, left 0–135°.",
				},
			},
			answers = { look_result = "varum", palpation_result = "knee_tender", rom_result = "knee_limited" },
		},
	},
	{
		id = "lower_03",
		patient = {
			name = "Agus Wibowo",
			age = 28,
			sex = "M",
			job = { ID = "Pekerja tambang", EN = "Mine worker" },
			address = "Boyolali",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien baru lepas gips kaki kanan. Periksa ekstremitas inferior. Lakukan ROM aktif.",
			EN = "The right leg just came out of a cast. Examine the lower limbs. Test active movement.",
		},
		data = {
			romStyle = "Active",
			replies = {
				ask_complaint = { ID = "Kaki kanan saya terasa lemah.", EN = "My right leg feels weak." },
			},
			findings = {
				["Look:KneeFront"] = {
					ID = "Paha kanan tampak lebih kecil dari kiri.",
					EN = "The right thigh looks smaller than the left.",
				},
				["TapeMeasure:ThighCircumference"] = {
					ID = "Lingkar paha 10 cm di atas patella: kanan 41 cm, kiri 46 cm.",
					EN = "Thigh 10 cm above the kneecap: right 41 cm, left 46 cm.",
				},
			},
			answers = { look_result = "wasting", palpation_result = "thigh_wasting" },
		},
	},
}
