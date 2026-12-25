--!strict
-- Everything the doctor can ask, order, diagnose and prescribe.

return {
	questions = {
		{
			id = "duration",
			text = { ID = "Sudah berapa lama batuknya?", EN = "How long have you had the cough?" },
		},
		{ id = "sputum", text = { ID = "Ada dahak atau darah?", EN = "Any phlegm or blood?" } },
		{ id = "fever", text = { ID = "Apakah demam?", EN = "Any fever?" } },
		{ id = "sweat", text = { ID = "Berkeringat malam?", EN = "Any night sweats?" } },
		{ id = "weight", text = { ID = "Berat badan turun?", EN = "Any weight loss?" } },
		{ id = "breath", text = { ID = "Apakah sesak?", EN = "Any breathlessness?" } },
		{ id = "contact", text = { ID = "Ada orang serumah yang sakit?", EN = "Is anyone at home ill?" } },
		{ id = "history", text = { ID = "Pernah berobat TB?", EN = "Ever treated for TB?" } },
		{
			id = "smoking",
			text = { ID = "Merokok atau kena asap?", EN = "Do you smoke, or live with smoke?" },
		},
		{ id = "illness", text = { ID = "Punya penyakit lain?", EN = "Any other illness?" } },
	},

	-- Used when a condition has no answer of its own.
	defaultAnswers = {
		duration = { ID = "Sekitar seminggu.", EN = "About a week." },
		sputum = { ID = "Tidak ada darah.", EN = "No blood." },
		fever = { ID = "Tidak demam.", EN = "No fever." },
		sweat = { ID = "Tidak.", EN = "No." },
		weight = { ID = "Tidak, masih sama.", EN = "No, it is the same." },
		breath = { ID = "Tidak sesak.", EN = "No." },
		contact = { ID = "Tidak ada.", EN = "No one." },
		history = { ID = "Belum pernah.", EN = "Never." },
		smoking = { ID = "Tidak.", EN = "No." },
		illness = { ID = "Tidak ada.", EN = "None." },
	},

	orders = {
		{
			id = "Xray",
			room = "Radiology",
			icon = "☢",
			name = { ID = "Foto Toraks", EN = "Chest X-ray" },
			info = { ID = "Melihat paru dan jantung", EN = "Shows the lungs and heart" },
		},
		{
			id = "Sputum",
			room = "Lab",
			icon = "🧪",
			name = { ID = "Tes Dahak (TCM)", EN = "Sputum test (TCM)" },
			info = {
				ID = "Mencari kuman TB dan resistansi rifampisin",
				EN = "Finds TB bacteria and rifampicin resistance",
			},
		},
		{
			id = "Vitals",
			room = "Vitals",
			icon = "⚖",
			name = { ID = "Timbang & Vital", EN = "Weight & vitals" },
			info = {
				ID = "Berat, suhu, napas, SpO₂, suara napas",
				EN = "Weight, temperature, breathing, SpO₂, lung sounds",
			},
		},
	},

	diagnoses = {
		{ id = "TBSO", text = { ID = "TB paru sensitif obat", EN = "Drug-susceptible lung TB" } },
		{ id = "TBRO", text = { ID = "TB resistan rifampisin", EN = "Rifampicin-resistant TB" } },
		{ id = "TBBlood", text = { ID = "TB dengan batuk darah masif", EN = "TB with massive haemoptysis" } },
		{ id = "Pneumonia", text = { ID = "Pneumonia", EN = "Pneumonia" } },
		{ id = "Flu", text = { ID = "Influenza", EN = "Influenza" } },
		{ id = "Bronchitis", text = { ID = "Bronkitis akut", EN = "Acute bronchitis" } },
		{ id = "Asthma", text = { ID = "Asma eksaserbasi", EN = "Asthma attack" } },
		{ id = "Tumour", text = { ID = "Curiga tumor paru", EN = "Suspected lung tumour" } },
	},

	therapies = {
		{ id = "OAT", text = { ID = "Mulai OAT KDT", EN = "Start fixed-dose TB drugs" } },
		{ id = "ReferTBRO", text = { ID = "Rujuk layanan TB RO", EN = "Refer to the resistant-TB service" } },
		{ id = "ReferER", text = { ID = "Oksigen, rujuk IGD", EN = "Give oxygen, send to emergency" } },
		{ id = "Antibiotic", text = { ID = "Antibiotik rawat jalan", EN = "Outpatient antibiotics" } },
		{ id = "Symptomatic", text = { ID = "Obat gejala dan istirahat", EN = "Symptom relief and rest" } },
		{ id = "Inhaler", text = { ID = "Bronkodilator inhalasi", EN = "Inhaled bronchodilator" } },
		{ id = "ReferLung", text = { ID = "Rujuk spesialis paru", EN = "Refer to a lung specialist" } },
	},

	formulas = {
		{ id = "Adult", text = { ID = "Dewasa 4KDT", EN = "Adult 4FDC" } },
		{ id = "Child", text = { ID = "Anak 3KDT", EN = "Child 3FDC" } },
	},

	gear = {
		N95 = { ID = "Masker N95", EN = "N95 respirator" },
		FaceShield = { ID = "Pelindung Wajah", EN = "Face shield" },
		Gloves = { ID = "Sarung Tangan", EN = "Gloves" },
	},

	-- Clinic rooms, in the order they are built.
	rooms = {
		{ id = "Consult1", name = { ID = "Poli Paru 1", EN = "Lung Clinic 1" } },
		{ id = "Decon", name = { ID = "Ruang APD & Dekontaminasi", EN = "PPE & Decontamination" } },
		{ id = "Consult2", name = { ID = "Poli Paru 2", EN = "Lung Clinic 2" } },
		{ id = "Vitals", name = { ID = "Timbang & Vital", EN = "Weight & Vitals" } },
		{ id = "Radiology", name = { ID = "Radiologi", EN = "Radiology" } },
		{ id = "Lab", name = { ID = "Laboratorium", EN = "Laboratory" } },
	},
}
