-- Tools, sentences and steps that several stations share. A checklist refers to
-- them by id, so a change here changes every station that uses them.
return {
	-- `hands = true`: always available. Other tools lie on the trolley.
	-- `instant`: used as soon as it is chosen, on this target.
	-- `moves = true`: opens the list of movements of the joint that is clicked.
	tools = {
		Look = { name = { ID = "Inspeksi", EN = "Inspect" }, hands = true },
		Palpate = { name = { ID = "Palpasi", EN = "Palpate" }, hands = true },
		PalpateDeep = { name = { ID = "Palpasi dalam", EN = "Deep palpation" }, hands = true },
		Expansion = { name = { ID = "Pengembangan dada", EN = "Chest expansion" }, hands = true },
		Fremitus = { name = { ID = "Fremitus", EN = "Fremitus" }, hands = true },
		Percuss = { name = { ID = "Perkusi", EN = "Percuss" }, hands = true },
		WarmHands = { name = { ID = "Hangatkan tangan", EN = "Warm hands" }, hands = true, instant = "Warm" },
		Active = { name = { ID = "ROM aktif", EN = "Active ROM" }, hands = true, moves = true },
		Passive = { name = { ID = "ROM pasif", EN = "Passive ROM" }, hands = true, moves = true },
		CountPulse = { name = { ID = "Hitung nadi", EN = "Count pulse" }, hands = true },
		CountBreaths = { name = { ID = "Hitung napas", EN = "Count breaths" }, hands = true },
		Stethoscope = { name = { ID = "Stetoskop", EN = "Stethoscope" } },
		Cuff = { name = { ID = "Tensimeter", EN = "BP cuff" } },
		Thermometer = { name = { ID = "Termometer", EN = "Thermometer" } },
		Oximeter = { name = { ID = "Oksimeter", EN = "Oximeter" } },
		TapeMeasure = { name = { ID = "Pita ukur", EN = "Tape measure" } },
	},

	-- What the player can say.
	--   topic    the tab it is listed under
	--   to       "examiner" if it is said to the examiner instead of the patient
	--   posture  the position the patient takes afterwards
	--   clothes  "off" uncovers the area to examine, "on" covers it again
	-- {name}, {age}, {job}, {address} and {marital} come from the case.
	dialogue = {
		greet = {
			topic = "opening",
			text = {
				ID = "Selamat pagi. Perkenalkan, saya dokter muda yang akan memeriksa Bapak/Ibu.",
				EN = "Good morning. I am the student doctor who will be seeing you.",
			},
			reply = { ID = "Selamat pagi, Dok.", EN = "Good morning, doctor." },
		},
		handshake = {
			topic = "opening",
			text = { ID = "(Berjabat tangan)", EN = "(Shake hands)" },
			reply = { ID = "(menjabat tangan Anda)", EN = "(shakes your hand)" },
		},
		explain_anamnesis = {
			topic = "opening",
			text = {
				ID = "Anamnesis adalah tanya jawab tentang keluhan Anda untuk membantu diagnosis.",
				EN = "History taking means I ask about your complaint to help find the cause.",
			},
			reply = { ID = "Oh, begitu. Baik, Dok.", EN = "I see. All right." },
		},
		consent = {
			topic = "opening",
			text = {
				ID = "Saya akan menjelaskan dan melakukan pemeriksaan. Hasilnya dirahasiakan. Apakah Anda bersedia?",
				EN = "I will explain and carry out the examination. It stays confidential. Do you agree?",
			},
			reply = { ID = "Ya, saya bersedia.", EN = "Yes, I agree." },
		},
		comfortable = {
			topic = "opening",
			text = { ID = "Apakah posisi Anda sudah nyaman?", EN = "Are you comfortable?" },
			reply = { ID = "Sudah nyaman, Dok.", EN = "Yes, I am comfortable." },
		},
		start_now = {
			topic = "opening",
			text = { ID = "Langsung kita mulai saja, ya.", EN = "Let's just get started." },
			reply = { ID = "Eh, mau diapakan, Dok?", EN = "Oh. What are you going to do?" },
		},
		ask_name = {
			topic = "identity",
			text = { ID = "Siapa nama lengkap Anda?", EN = "What is your full name?" },
			reply = { ID = "Nama saya {name}.", EN = "My name is {name}." },
		},
		ask_age = {
			topic = "identity",
			text = { ID = "Berapa usia Anda?", EN = "How old are you?" },
			reply = { ID = "{age} tahun.", EN = "I am {age}." },
		},
		ask_job = {
			topic = "identity",
			text = { ID = "Apa pekerjaan Anda?", EN = "What is your occupation?" },
			reply = { ID = "{job}.", EN = "{job}." },
		},
		ask_address = {
			topic = "identity",
			text = { ID = "Di mana alamat Anda?", EN = "Where do you live?" },
			reply = { ID = "Di {address}.", EN = "In {address}." },
		},
		ask_marital = {
			topic = "identity",
			text = { ID = "Apa status pernikahan Anda?", EN = "What is your marital status?" },
			reply = { ID = "{marital}.", EN = "{marital}." },
		},

		ask_complaint = {
			topic = "illness",
			text = { ID = "Apa keluhan yang membuat Anda datang?", EN = "What brings you here today?" },
		},
		ask_location = {
			topic = "illness",
			text = { ID = "Di bagian mana keluhannya? Apakah menjalar?", EN = "Where is it? Does it spread?" },
		},
		ask_onset = {
			topic = "illness",
			text = {
				ID = "Sejak kapan, dan bagaimana perjalanannya?",
				EN = "When did it start, and how has it changed?",
			},
		},
		ask_quality = {
			topic = "illness",
			text = { ID = "Rasanya seperti apa?", EN = "What does it feel like?" },
		},
		ask_quantity = {
			topic = "illness",
			text = {
				ID = "Seberapa berat dari 1 sampai 10, dan seberapa sering?",
				EN = "How bad is it from 1 to 10, and how often?",
			},
		},
		ask_worse = {
			topic = "illness",
			text = { ID = "Apa yang memperberat keluhan?", EN = "What makes it worse?" },
		},
		ask_better = {
			topic = "illness",
			text = { ID = "Apa yang meringankan keluhan?", EN = "What makes it better?" },
		},
		ask_other = {
			topic = "illness",
			text = { ID = "Apakah ada keluhan lain?", EN = "Do you have any other complaints?" },
		},
		ask_red_flags = {
			topic = "illness",
			text = {
				ID = "Apakah ada tanda bahaya, seperti perdarahan, kelemahan sesisi, bicara pelo, atau pingsan?",
				EN = "Any warning signs, such as bleeding, one-sided weakness, slurred speech or fainting?",
			},
			reply = { ID = "Tidak ada, Dok.", EN = "No, none." },
		},
		ask_similar = {
			topic = "past",
			text = {
				ID = "Apakah pernah merasakan hal serupa sebelumnya?",
				EN = "Have you had anything like this before?",
			},
			reply = { ID = "Belum pernah.", EN = "Never." },
		},
		ask_chronic = {
			topic = "past",
			text = {
				ID = "Apakah punya riwayat hipertensi atau diabetes?",
				EN = "Do you have high blood pressure or diabetes?",
			},
			reply = { ID = "Tidak ada.", EN = "No." },
		},
		ask_admission = {
			topic = "past",
			text = {
				ID = "Apakah pernah dirawat inap atau mengalami trauma?",
				EN = "Have you been admitted to hospital or injured?",
			},
			reply = { ID = "Tidak pernah.", EN = "No, never." },
		},
		ask_allergy = {
			topic = "past",
			text = {
				ID = "Apakah ada alergi, dan obat apa yang sedang diminum?",
				EN = "Any allergies, and what medicines are you taking?",
			},
			reply = {
				ID = "Tidak ada alergi dan tidak minum obat rutin.",
				EN = "No allergies and no regular medicines.",
			},
		},
		ask_family_same = {
			topic = "family",
			text = {
				ID = "Apakah ada keluarga yang merasakan hal yang sama?",
				EN = "Does anyone in your family have the same problem?",
			},
			reply = { ID = "Tidak ada.", EN = "No." },
		},
		ask_family_chronic = {
			topic = "family",
			text = {
				ID = "Apakah ada riwayat hipertensi atau diabetes di keluarga?",
				EN = "Is there high blood pressure or diabetes in your family?",
			},
			reply = { ID = "Tidak ada.", EN = "No." },
		},
		ask_habits = {
			topic = "social",
			text = {
				ID = "Apakah Anda merokok, minum alkohol, atau berolahraga?",
				EN = "Do you smoke, drink alcohol or exercise?",
			},
			reply = {
				ID = "Tidak merokok, tidak minum alkohol, jarang olahraga.",
				EN = "I don't smoke or drink, and I rarely exercise.",
			},
		},
		ask_diet = {
			topic = "social",
			text = { ID = "Bagaimana pola makan dan pola tidur Anda?", EN = "How are your diet and sleep?" },
			reply = {
				ID = "Makan tiga kali sehari, tidur cukup.",
				EN = "Three meals a day, and I sleep enough.",
			},
		},
		ask_environment = {
			topic = "social",
			text = {
				ID = "Bagaimana kondisi lingkungan tempat tinggal Anda?",
				EN = "What are the conditions like where you live?",
			},
			reply = { ID = "Bersih, tidak ada masalah.", EN = "Clean, no problems." },
		},

		explain_look = {
			topic = "explain",
			text = {
				ID = "Saya akan melihat bagian yang diperiksa terlebih dahulu (inspeksi).",
				EN = "First I will look at the area (inspection).",
			},
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		explain_palpation = {
			topic = "explain",
			text = {
				ID = "Saya akan meraba bagian yang diperiksa (palpasi).",
				EN = "Now I will feel the area with my hands (palpation).",
			},
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		explain_percussion = {
			topic = "explain",
			text = {
				ID = "Saya akan mengetuk-ngetuk dengan jari (perkusi).",
				EN = "Now I will tap with my fingers (percussion).",
			},
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		explain_auscultation = {
			topic = "explain",
			text = {
				ID = "Saya akan mendengarkan dengan stetoskop (auskultasi).",
				EN = "Now I will listen with the stethoscope (auscultation).",
			},
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		explain_rom = {
			topic = "explain",
			text = {
				ID = "Saya akan memeriksa gerakan sendi, dimulai dari sisi yang sehat.",
				EN = "Now I will check how your joints move, starting with the healthy side.",
			},
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		demonstrate_rom = {
			topic = "explain",
			text = {
				ID = "Saya contohkan gerakannya, lalu tirukan. Bila pasif, saya yang menggerakkan sambil menahan sendi.",
				EN = "I will show you each movement to copy. If passive, I will move the joint while I steady it.",
			},
			reply = { ID = "Baik, saya ikuti.", EN = "All right, I will follow." },
		},
		tell_pain = {
			topic = "explain",
			text = { ID = "Kalau ada nyeri bilang ya, Pak/Bu.", EN = "Please tell me if anything hurts." },
			reply = { ID = "Baik, Dok.", EN = "I will." },
		},
		undress = {
			topic = "position",
			clothes = "off",
			text = {
				ID = "Mohon izin, bagian yang diperiksa perlu dibuka. Apakah Anda bersedia?",
				EN = "I need to uncover the area to examine it. Is that all right?",
			},
			reply = { ID = "Ya, silakan.", EN = "Yes, go ahead." },
		},
		dress = {
			topic = "position",
			clothes = "on",
			text = { ID = "Silakan pakai kembali baju Anda.", EN = "You can get dressed again." },
			reply = { ID = "Baik, terima kasih.", EN = "Thank you." },
		},
		stand = {
			topic = "position",
			posture = "Stand",
			text = {
				ID = "Silakan berdiri dalam posisi anatomis.",
				EN = "Please stand in the anatomical position.",
			},
			reply = { ID = "Seperti ini, Dok?", EN = "Like this?" },
		},
		sit = {
			topic = "position",
			posture = "Sit",
			text = { ID = "Silakan duduk di tepi tempat tidur.", EN = "Please sit on the edge of the bed." },
			reply = { ID = "Baik.", EN = "All right." },
		},
		lie = {
			topic = "position",
			posture = "Lie",
			text = { ID = "Silakan berbaring telentang.", EN = "Please lie on your back." },
			reply = { ID = "Baik.", EN = "All right." },
		},
		bend_knees = {
			topic = "position",
			posture = "LieBent",
			text = { ID = "Tolong tekuk kedua kaki Anda.", EN = "Please bend your knees." },
			reply = { ID = "Sudah, Dok.", EN = "Done." },
		},

		exam_done = {
			topic = "closing",
			text = { ID = "Pemeriksaan sudah selesai.", EN = "The examination is finished." },
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		brief_result = {
			topic = "closing",
			text = {
				ID = "Saya sampaikan hasil pemeriksaan Anda secara singkat.",
				EN = "Let me briefly tell you what I found.",
			},
			reply = { ID = "Baik, saya mengerti.", EN = "I understand." },
		},
		summarise = {
			topic = "closing",
			text = {
				ID = "Saya rangkum keluhan Anda. Mohon koreksi bila ada yang keliru.",
				EN = "Let me sum up. Please correct me if anything is wrong.",
			},
			reply = { ID = "Ya, sudah benar.", EN = "Yes, that is right." },
		},
		anything_to_add = {
			topic = "closing",
			text = { ID = "Ada yang ingin ditambahkan?", EN = "Is there anything you want to add?" },
			reply = { ID = "Tidak ada, Dok.", EN = "No, nothing." },
		},
		any_questions = {
			topic = "closing",
			text = { ID = "Ada yang perlu ditanyakan?", EN = "Do you have any questions?" },
			reply = { ID = "Tidak ada, Dok.", EN = "No, none." },
		},
		thanks = {
			topic = "closing",
			text = { ID = "Terima kasih dan sehat selalu.", EN = "Thank you, and take care." },
			reply = { ID = "Terima kasih, Dok.", EN = "Thank you, doctor." },
		},
	},

	steps = {
		greet = {
			text = { ID = "Salam dan perkenalan diri", EN = "Greet and introduce yourself" },
			action = { type = "Say", choice = "greet" },
		},
		handshake = {
			text = { ID = "Berjabat tangan dengan pasien", EN = "Shake the patient's hand" },
			action = { type = "Say", choice = "handshake" },
		},
		identity = {
			text = {
				ID = "NUPAS: nama, umur, pekerjaan, alamat, status pernikahan",
				EN = "Identity: name, age, job, address, marital status",
			},
			action = {
				type = "Say",
				choice = { "ask_name", "ask_age", "ask_job", "ask_address", "ask_marital" },
			},
			points = 2,
			critical = true,
			feedback = {
				ID = "Tanyakan kelima bagian NUPAS untuk memastikan identitas pasien.",
				EN = "Ask all five questions to be sure who the patient is.",
			},
		},
		complaint = {
			text = { ID = "Tanyakan keluhan utama", EN = "Ask about the main complaint" },
			action = { type = "Say", choice = "ask_complaint" },
		},
		consent = {
			text = {
				ID = "Informed consent (jelaskan juga mau ngapain)",
				EN = "Informed consent (also explain what you will do)",
			},
			action = { type = "Say", choice = "consent" },
			points = 2,
			critical = true,
			feedback = {
				ID = "Pasien harus paham dan setuju sebelum tindakan apa pun.",
				EN = "The patient must understand and agree before you do anything.",
			},
		},
		comfortable = {
			text = { ID = "Tanyakan pasien nyaman atau tidak", EN = "Ask whether the patient is comfortable" },
			action = { type = "Say", choice = "comfortable" },
		},
		undress = {
			text = {
				ID = "Informed consent membuka baju/area yang diperiksa",
				EN = "Consent to uncover the area",
			},
			action = { type = "Say", choice = "undress" },
			after = { "consent" },
		},
		wash = {
			text = { ID = "Cuci tangan", EN = "Clean your hands" },
			action = { type = "UseTool", target = "OwnHands" },
			points = 2,
			critical = true,
			feedback = {
				ID = "Cuci tangan sebelum menyentuh pasien mencegah penularan infeksi.",
				EN = "Hand hygiene before touching the patient prevents infection.",
			},
		},
		wash_end = {
			text = { ID = "Cuci tangan setelah pemeriksaan", EN = "Clean your hands afterwards" },
			action = { type = "UseTool", target = "OwnHands" },
			points = 2,
			critical = true,
			feedback = {
				ID = "Cuci tangan setelah kontak melindungi Anda dan pasien berikutnya.",
				EN = "Hand hygiene after contact protects you and the next patient.",
			},
		},
		warm_hands = {
			text = {
				ID = "Hangatkan tangan sebelum menempel ke pasien",
				EN = "Warm your hands before touching the patient",
			},
			action = { type = "UseTool", tool = "WarmHands", target = "Warm" },
		},
		tell_pain = {
			text = {
				ID = "“Kalau ada nyeri bilang ya, Pak/Bu”",
				EN = "Ask the patient to say if it hurts",
			},
			action = { type = "Say", choice = "tell_pain" },
		},
		dress = {
			text = { ID = "Pasien pakai baju lagi", EN = "Let the patient get dressed" },
			action = { type = "Say", choice = "dress" },
			after = { "undress" },
		},
		exam_done = {
			text = { ID = "Bilang pemeriksaan sudah selesai", EN = "Say the examination is finished" },
			action = { type = "Say", choice = "exam_done" },
		},
		brief_result = {
			text = {
				ID = "Interpretasi hasil singkat ke pasien",
				EN = "Briefly explain the result to the patient",
			},
			action = { type = "Say", choice = "brief_result" },
		},
		anything_to_add = {
			text = { ID = "“Ada yang ingin ditambahkan?”", EN = "Ask whether there is anything to add" },
			action = { type = "Say", choice = "anything_to_add" },
		},
		any_questions = {
			text = { ID = "“Ada yang perlu ditanyakan?”", EN = "Ask whether there are any questions" },
			action = { type = "Say", choice = "any_questions" },
		},
		thanks = {
			text = { ID = "Terima kasih dan sehat selalu", EN = "Thank the patient and wish them well" },
			action = { type = "Say", choice = "thanks" },
		},
	},
}
