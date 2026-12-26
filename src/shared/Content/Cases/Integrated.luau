-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `replies` are the answers to questions. Questions left out get the usual answer
-- from Common.luau.
-- `findings` replace the normal findings of the checklist; `answers` replace the
-- normal answers. Leave both out for a healthy patient.
-- `include` chooses the physical examination: "thorax" or "abdomen", never both.
return {
	{
		id = "integrated_dengue",
		patient = {
			name = "Dewi Lestari",
			age = 22,
			sex = "F",
			job = { ID = "Mahasiswi", EN = "Student" },
			address = "Surakarta",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien demam empat hari. Lakukan anamnesis, TTV, dan pemeriksaan thorax.",
			EN = "Four days of fever. Take a history and vital signs, and examine the chest.",
		},
		data = {
			include = { "thorax" },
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
				ask_red_flags = { ID = "Gusi saya berdarah tadi pagi.", EN = "My gums bled this morning." },
				ask_environment = {
					ID = "Tetangga ada yang sakit DBD, dan banyak genangan air.",
					EN = "A neighbour has dengue, and there is a lot of standing water.",
				},
			},
			findings = {
				["Stethoscope:ElbowCrease"] = {
					ID = "Tekanan darah 110/80 mmHg.",
					EN = "Blood pressure 110/80 mmHg.",
				},
				["CountPulse:RadialPulse"] = {
					ID = "Nadi 112x/menit, reguler.",
					EN = "Pulse 112 per minute, regular.",
				},
				["CountBreaths:Chest"] = {
					ID = "Napas 20x/menit, reguler.",
					EN = "Breathing 20 per minute, regular.",
				},
				["Thermometer:Axilla"] = { ID = "Suhu 38,9 °C.", EN = "Temperature 38.9 °C." },
				["Oximeter:Fingertip"] = { ID = "SpO2 98%.", EN = "SpO2 98%." },
				["Look:Chest"] = {
					ID = "Dada kanan tertinggal saat bernapas.",
					EN = "The right chest lags when breathing.",
				},
				["Expansion:Chest"] = {
					ID = "Pengembangan dada kanan tertinggal.",
					EN = "The right side expands less.",
				},
				["Fremitus:Chest"] = {
					ID = "Getaran di basal kanan menurun.",
					EN = "Vibration is reduced at the right base.",
				},
				["Percuss:ThoraxR5"] = { ID = "Redup.", EN = "Dull." },
				["Stethoscope:ThoraxR5"] = { ID = "Suara napas menurun.", EN = "Reduced breath sounds." },
				["Percuss:ThoraxR6"] = { ID = "Redup.", EN = "Dull." },
				["Stethoscope:ThoraxR6"] = { ID = "Suara napas menurun.", EN = "Reduced breath sounds." },
				["Look:Face"] = {
					ID = "Tampak sakit sedang, ada petekie di lengan.",
					EN = "Moderately ill, with small red spots on the arms.",
				},
			},
			answers = {
				vitals_result = "fever_fast",
				diagnosis = "dengue",
				inspection_result = "asymmetric",
				palpation_result = "right_reduced",
				percussion_result = "right_dull",
				auscultation_result = "right_reduced",
			},
		},
	},
	{
		id = "integrated_malaria",
		patient = {
			name = "Agus Wibowo",
			age = 28,
			sex = "M",
			job = { ID = "Pekerja tambang", EN = "Mine worker" },
			address = "Boyolali",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien demam menggigil seminggu. Lakukan anamnesis, TTV, dan pemeriksaan abdomen.",
			EN = "A week of fever with chills. Take a history and vital signs, and examine the abdomen.",
		},
		data = {
			include = { "abdomen" },
			replies = {
				ask_complaint = { ID = "Saya demam menggigil, Dok.", EN = "I have a fever with chills." },
				ask_location = { ID = "Seluruh badan.", EN = "All over." },
				ask_onset = {
					ID = "Sejak seminggu lalu, muncul tiap dua hari.",
					EN = "For a week, every second day.",
				},
				ask_quality = {
					ID = "Menggigil dulu, lalu panas, lalu berkeringat.",
					EN = "First chills, then heat, then sweating.",
				},
				ask_quantity = {
					ID = "8 dari 10 saat serangan, beberapa jam.",
					EN = "8 out of 10 in an attack, for a few hours.",
				},
				ask_worse = { ID = "Datang sendiri, tidak tentu pemicunya.", EN = "It comes by itself." },
				ask_better = {
					ID = "Setelah berkeringat jadi lebih enak.",
					EN = "I feel better after sweating.",
				},
				ask_other = {
					ID = "Sakit kepala, nyeri otot, mual.",
					EN = "Headache, muscle pain and nausea.",
				},
				ask_environment = {
					ID = "Saya baru pulang kerja dua bulan di Papua.",
					EN = "I just came back from two months of work in Papua.",
				},
			},
			findings = {
				["Stethoscope:ElbowCrease"] = {
					ID = "Tekanan darah 110/70 mmHg.",
					EN = "Blood pressure 110/70 mmHg.",
				},
				["CountPulse:RadialPulse"] = {
					ID = "Nadi 108x/menit, reguler.",
					EN = "Pulse 108 per minute, regular.",
				},
				["CountBreaths:Chest"] = {
					ID = "Napas 20x/menit, reguler.",
					EN = "Breathing 20 per minute, regular.",
				},
				["Thermometer:Axilla"] = { ID = "Suhu 39,4 °C.", EN = "Temperature 39.4 °C." },
				["Oximeter:Fingertip"] = { ID = "SpO2 98%.", EN = "SpO2 98%." },
				["Look:Face"] = {
					ID = "Tampak sakit sedang, konjungtiva pucat.",
					EN = "Moderately ill, with pale inner eyelids.",
				},
				["Palpate:Spleen"] = {
					ID = "Lien membesar, teraba di Schuffner II.",
					EN = "The spleen is enlarged (Schuffner II).",
				},
			},
			answers = { vitals_result = "fever_fast", diagnosis = "malaria" },
		},
	},
	{
		id = "integrated_typhoid",
		patient = {
			name = "Budi Santoso",
			age = 45,
			sex = "M",
			job = { ID = "Pegawai kantor", EN = "Office worker" },
			address = "Solo",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien demam delapan hari. Lakukan anamnesis, TTV, dan pemeriksaan abdomen.",
			EN = "Eight days of fever. Take a history and vital signs, and examine the abdomen.",
		},
		data = {
			include = { "abdomen" },
			replies = {
				ask_complaint = { ID = "Saya demam sudah lama, Dok.", EN = "I have had a fever for a while." },
				ask_location = {
					ID = "Seluruh badan, perut juga tidak enak.",
					EN = "All over, and my stomach is upset.",
				},
				ask_onset = {
					ID = "Sudah delapan hari, naik pelan-pelan.",
					EN = "For eight days, rising slowly.",
				},
				ask_quality = {
					ID = "Panas, lebih tinggi sore dan malam.",
					EN = "Hot, and higher in the evening and at night.",
				},
				ask_quantity = { ID = "7 dari 10, setiap hari.", EN = "7 out of 10, every day." },
				ask_worse = { ID = "Sore dan malam hari.", EN = "Evenings and nights." },
				ask_better = { ID = "Turun sedikit dengan parasetamol.", EN = "Paracetamol helps a little." },
				ask_other = {
					ID = "Sulit buang air besar, mual, tidak nafsu makan.",
					EN = "Constipation, nausea and no appetite.",
				},
				ask_diet = { ID = "Sering jajan di pinggir jalan.", EN = "I often eat street food." },
			},
			findings = {
				["Stethoscope:ElbowCrease"] = {
					ID = "Tekanan darah 110/70 mmHg.",
					EN = "Blood pressure 110/70 mmHg.",
				},
				["CountPulse:RadialPulse"] = {
					ID = "Nadi 76x/menit, reguler.",
					EN = "Pulse 76 per minute, regular.",
				},
				["CountBreaths:Chest"] = {
					ID = "Napas 18x/menit, reguler.",
					EN = "Breathing 18 per minute, regular.",
				},
				["Thermometer:Axilla"] = { ID = "Suhu 39,1 °C.", EN = "Temperature 39.1 °C." },
				["Oximeter:Fingertip"] = { ID = "SpO2 98%.", EN = "SpO2 98%." },
				["Look:Face"] = {
					ID = "Tampak sakit sedang, lidah kotor dengan tepi merah.",
					EN = "Moderately ill, coated tongue with red edges.",
				},
				["Look:Abdomen"] = { ID = "Perut tampak sedikit kembung.", EN = "Slightly bloated abdomen." },
				["Palpate:Liver"] = {
					ID = "Hepar teraba 1 cm di bawah arkus kosta.",
					EN = "The liver is 1 cm below the ribs.",
				},
			},
			answers = { vitals_result = "fever_slow", diagnosis = "typhoid", inspection_result = "distended" },
		},
	},
	{
		id = "integrated_vertigo",
		patient = {
			name = "Rina Kusuma",
			age = 52,
			sex = "F",
			job = { ID = "Pedagang", EN = "Shopkeeper" },
			address = "Sukoharjo",
			marital = { ID = "Janda", EN = "Widowed" },
		},
		intro = {
			ID = "Pasien pusing berputar. Lakukan anamnesis, TTV, dan pemeriksaan thorax.",
			EN = "A spinning dizziness. Take a history and vital signs, and examine the chest.",
		},
		data = {
			include = { "thorax" },
			replies = {
				ask_complaint = {
					ID = "Kepala saya pusing berputar, Dok.",
					EN = "I feel dizzy, as if everything spins.",
				},
				ask_location = {
					ID = "Di kepala, ruangan terasa berputar.",
					EN = "In my head. The room spins.",
				},
				ask_onset = {
					ID = "Sejak kemarin pagi waktu bangun tidur.",
					EN = "Since yesterday morning when I got up.",
				},
				ask_quality = { ID = "Berputar, bukan melayang.", EN = "Spinning, not light-headed." },
				ask_quantity = {
					ID = "7 dari 10, kurang dari satu menit tiap serangan.",
					EN = "7 out of 10, for under a minute each time.",
				},
				ask_worse = {
					ID = "Kalau menoleh atau bangun dari tidur.",
					EN = "Turning my head or getting out of bed.",
				},
				ask_better = { ID = "Diam dan menutup mata.", EN = "Keeping still with my eyes closed." },
				ask_other = { ID = "Mual. Telinga tidak berdenging.", EN = "Nausea. No ringing in my ears." },
			},
			findings = {
				["Look:Face"] = {
					ID = "Tampak sakit ringan, ada nistagmus saat kepala menoleh.",
					EN = "Mildly ill, with flickering eyes on turning the head.",
				},
			},
			answers = { diagnosis = "vertigo" },
		},
	},
	{
		id = "integrated_tension",
		patient = {
			name = "Siti Rahmawati",
			age = 34,
			sex = "F",
			job = { ID = "Guru", EN = "Teacher" },
			address = "Klaten",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien nyeri kepala dua hari. Lakukan anamnesis, TTV, dan pemeriksaan abdomen.",
			EN = "Two days of headache. Take a history and vital signs, and examine the abdomen.",
		},
		data = {
			include = { "abdomen" },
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
			findings = {
				["Look:Face"] = {
					ID = "Tampak sakit ringan, otot leher dan bahu tegang.",
					EN = "Mildly ill, with tight neck and shoulder muscles.",
				},
			},
			answers = { diagnosis = "tension" },
		},
	},
	{
		id = "integrated_migraine",
		patient = {
			name = "Siti Rahmawati",
			age = 34,
			sex = "F",
			job = { ID = "Guru", EN = "Teacher" },
			address = "Klaten",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pasien nyeri kepala sebelah. Lakukan anamnesis, TTV, dan pemeriksaan thorax.",
			EN = "A one-sided headache. Take a history and vital signs, and examine the chest.",
		},
		data = {
			include = { "thorax" },
			replies = {
				ask_complaint = {
					ID = "Kepala saya nyeri sebelah, Dok.",
					EN = "I have a one-sided headache.",
				},
				ask_location = { ID = "Di sisi kanan saja.", EN = "Only on the right." },
				ask_onset = {
					ID = "Sejak tadi malam, sudah dua belas jam.",
					EN = "Since last night, about twelve hours.",
				},
				ask_quality = { ID = "Berdenyut.", EN = "Throbbing." },
				ask_quantity = { ID = "8 dari 10, sebulan dua kali.", EN = "8 out of 10, twice a month." },
				ask_worse = {
					ID = "Cahaya terang, suara keras, dan naik tangga.",
					EN = "Bright light, loud noise and climbing stairs.",
				},
				ask_better = { ID = "Tidur di kamar gelap.", EN = "Sleeping in a dark room." },
				ask_other = {
					ID = "Mual, dan sebelumnya melihat kilatan cahaya.",
					EN = "Nausea, and I saw flashes of light before it.",
				},
				ask_similar = { ID = "Sering, sejak kuliah.", EN = "Often, since university." },
				ask_family_same = { ID = "Ibu saya juga begitu.", EN = "My mother has it too." },
			},
			findings = {
				["Look:Face"] = {
					ID = "Tampak sakit sedang, menghindari cahaya.",
					EN = "Moderately ill and avoiding the light.",
				},
			},
			answers = { diagnosis = "migraine" },
		},
	},
}
