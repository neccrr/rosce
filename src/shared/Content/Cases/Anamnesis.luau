-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `replies` are the answers to questions. Questions left out get the usual answer
-- from Common.luau.
return {
	{
		id = "anamnesis_01",
		patient = {
			name = "Budi Santoso",
			age = 45,
			sex = "M",
			job = { ID = "Pegawai kantor", EN = "Office worker" },
			address = "Solo",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien datang dengan nyeri ulu hati. Lakukan anamnesis lengkap.",
			EN = "The patient has upper stomach pain. Take a full history.",
		},
		data = {
			replies = {
				ask_complaint = { ID = "Ulu hati saya sakit, Dok.", EN = "The top of my stomach hurts." },
				ask_location = {
					ID = "Di ulu hati, tidak menjalar.",
					EN = "In the upper middle of my belly. It does not spread.",
				},
				ask_onset = {
					ID = "Sejak tiga hari lalu, makin sering.",
					EN = "For three days, and it keeps coming more often.",
				},
				ask_quality = { ID = "Perih seperti terbakar.", EN = "A burning pain." },
				ask_quantity = {
					ID = "Sekitar 5 dari 10, tiga kali sehari.",
					EN = "About 5 out of 10, three times a day.",
				},
				ask_worse = {
					ID = "Kalau telat makan atau makan pedas.",
					EN = "When I skip meals or eat spicy food.",
				},
				ask_better = { ID = "Setelah minum obat maag.", EN = "After I take an antacid." },
				ask_other = { ID = "Mual dan kembung.", EN = "Nausea and bloating." },
				ask_similar = { ID = "Pernah, setahun lalu.", EN = "Yes, a year ago." },
				ask_diet = {
					ID = "Sering telat makan, tidur lima jam.",
					EN = "I often skip meals and sleep five hours.",
				},
			},
		},
	},
	{
		id = "anamnesis_02",
		patient = {
			name = "Siti Rahmawati",
			age = 34,
			sex = "F",
			job = { ID = "Guru", EN = "Teacher" },
			address = "Klaten",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien datang dengan nyeri kepala. Lakukan anamnesis lengkap.",
			EN = "The patient has a headache. Take a full history.",
		},
		data = {
			replies = {
				ask_complaint = { ID = "Kepala saya nyeri, Dok.", EN = "I have a headache." },
				ask_location = {
					ID = "Di kedua sisi kepala, sampai tengkuk.",
					EN = "On both sides, down to my neck.",
				},
				ask_onset = { ID = "Sejak dua hari lalu, hilang timbul.", EN = "For two days, on and off." },
				ask_quality = {
					ID = "Seperti diikat atau ditekan, tidak berdenyut.",
					EN = "Like a tight band. It does not throb.",
				},
				ask_quantity = {
					ID = "Sekitar 4 dari 10, muncul sore hari.",
					EN = "About 4 out of 10, in the afternoons.",
				},
				ask_worse = {
					ID = "Kalau kurang tidur dan lama di depan komputer.",
					EN = "Lack of sleep and long hours at the computer.",
				},
				ask_better = { ID = "Istirahat dan dipijat.", EN = "Rest and massage." },
				ask_other = { ID = "Tidak ada mual atau muntah.", EN = "No nausea or vomiting." },
				ask_diet = {
					ID = "Makan teratur, tapi hanya tidur empat jam.",
					EN = "I eat regularly but only sleep four hours.",
				},
			},
		},
	},
	{
		id = "anamnesis_03",
		patient = {
			name = "Dewi Lestari",
			age = 22,
			sex = "F",
			job = { ID = "Mahasiswi", EN = "Student" },
			address = "Surakarta",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien datang dengan demam. Lakukan anamnesis lengkap.",
			EN = "The patient has a fever. Take a full history.",
		},
		data = {
			replies = {
				ask_complaint = { ID = "Saya demam tinggi, Dok.", EN = "I have a high fever." },
				ask_location = {
					ID = "Seluruh badan, kepala, dan belakang mata.",
					EN = "All over, plus my head and behind my eyes.",
				},
				ask_onset = {
					ID = "Mendadak sejak empat hari lalu, hari ini agak turun.",
					EN = "It started suddenly four days ago and eased a little today.",
				},
				ask_quality = {
					ID = "Panas terus, badan pegal, sendi nyeri.",
					EN = "Constant heat, with aching muscles and joints.",
				},
				ask_quantity = { ID = "Berat, 8 dari 10, sepanjang hari.", EN = "Bad, 8 out of 10, all day." },
				ask_worse = { ID = "Kalau banyak bergerak.", EN = "Moving around." },
				ask_better = {
					ID = "Turun sebentar setelah minum parasetamol.",
					EN = "Paracetamol helps for a short while.",
				},
				ask_other = {
					ID = "Mual, dan ada bintik merah di lengan.",
					EN = "Nausea, and red spots on my arms.",
				},
				ask_environment = {
					ID = "Tetangga ada yang sakit DBD, dan banyak genangan air.",
					EN = "A neighbour has dengue, and there is a lot of standing water.",
				},
			},
		},
	},
}
