local RIGHT_LUNG = { "ThoraxR1", "ThoraxR2", "ThoraxR3", "ThoraxR4", "ThoraxR5", "ThoraxR6" }
local LEFT_LUNG = { "ThoraxL1", "ThoraxL2", "ThoraxL3", "ThoraxL4", "ThoraxL5", "ThoraxL6" }

local sonor = { ID = "Sonor.", EN = "Resonant." }
local heartDull = { ID = "Redup (jantung).", EN = "Dull (heart)." }
local vesicular = { ID = "Suara napas vesikuler, normal.", EN = "Normal vesicular breath sounds." }

local findings = {
	["Look:Face"] = {
		ID = "Sadar penuh, tampak baik, gizi cukup, cara jalan normal.",
		EN = "Fully conscious, looks well, well nourished, normal gait.",
	},
	["Look:Chest"] = {
		ID = "Dada simetris. Tidak ada deformitas, inflamasi, muscle wasting, atau sikatrik.",
		EN = "Symmetrical chest. No deformity, inflammation, wasting or scars.",
	},
	["Palpate:Chest"] = {
		ID = "Tidak ada nyeri tekan, krepitasi, atau massa.",
		EN = "No tenderness, crepitus or masses.",
	},
	["Expansion:Chest"] = {
		ID = "Pengembangan dada kanan dan kiri sama.",
		EN = "Both sides expand equally.",
	},
	["Fremitus:Chest"] = {
		ID = "Pasien mengucapkan “77”. Getaran kanan dan kiri sama.",
		EN = "The patient says “ninety-nine”. Vibration is equal on both sides.",
	},
	["Percuss:ThoraxR6"] = { ID = "Pekak (hepar).", EN = "Flat (liver)." },
	["Percuss:ThoraxL4"] = heartDull,
	["Percuss:ThoraxL5"] = heartDull,
	["Percuss:ThoraxL6"] = heartDull,
	["Stethoscope:Bronchus"] = { ID = "Suara bronkial, normal.", EN = "Normal bronchial sounds." },
	["Stethoscope:HeartBase"] = {
		ID = "ICS 2: BJ II lebih keras dari BJ I, reguler, tanpa murmur.",
		EN = "ICS 2: S2 louder than S1, regular, no murmur.",
	},
	["Stethoscope:HeartApex"] = {
		ID = "ICS 5: BJ I lebih keras dari BJ II, reguler, tanpa murmur.",
		EN = "ICS 5: S1 louder than S2, regular, no murmur.",
	},
}
for _, side in { RIGHT_LUNG, LEFT_LUNG } do
	for _, place in side do
		findings["Percuss:" .. place] = findings["Percuss:" .. place] or sonor
		findings["Stethoscope:" .. place] = vesicular
	end
end

return {
	station = "Thorax",
	title = { ID = "Pemeriksaan Fisik Thorax", EN = "Chest Examination" },
	posture = "Sit",
	clothing = "top",
	dialogue = { "start_now", "stand", "bend_knees" },
	findings = findings,
	fields = {
		inspection_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = { ID = "Tidak ada DIMS, kesadaran baik", EN = "No abnormality, fully conscious" },
				},
				{
					id = "asymmetric",
					text = { ID = "Gerak dada tertinggal di satu sisi", EN = "One side of the chest lags" },
				},
				{
					id = "retraction",
					text = { ID = "Tampak sesak dengan retraksi", EN = "Breathless with chest retractions" },
				},
			},
		},
		palpation_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = {
						ID = "Tidak ada fraktur atau nyeri, getaran sama kanan-kiri",
						EN = "No fracture or pain, equal vibration",
					},
				},
				{
					id = "right_reduced",
					text = { ID = "Fremitus kanan menurun", EN = "Reduced fremitus on the right" },
				},
				{ id = "tender", text = { ID = "Nyeri tekan dinding dada", EN = "Chest wall tenderness" } },
			},
		},
		percussion_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = {
						ID = "Sonor, pekak hepar dan redup jantung sesuai tempatnya",
						EN = "Resonant, with liver and heart dullness in place",
					},
				},
				{
					id = "right_dull",
					text = { ID = "Redup di basal paru kanan", EN = "Dull at the right lung base" },
				},
				{
					id = "hyper",
					text = { ID = "Hipersonor di kedua paru", EN = "Hyperresonant on both sides" },
				},
			},
		},
		auscultation_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = {
						ID = "Suara paru, bronkus, dan jantung normal",
						EN = "Normal lung, bronchial and heart sounds",
					},
				},
				{
					id = "right_reduced",
					text = {
						ID = "Suara napas menurun di basal kanan",
						EN = "Reduced breath sounds at the right base",
					},
				},
				{ id = "wheeze", text = { ID = "Wheezing di kedua paru", EN = "Wheeze on both sides" } },
			},
		},
	},
	sections = {
		{
			id = "opening",
			title = { ID = "Pembukaan", EN = "Opening" },
			steps = {
				"wash",
				"greet",
				"handshake",
				"identity",
				"complaint",
				"consent",
				"undress",
				{
					use = "wash",
					id = "wash_before",
					text = {
						ID = "Cuci tangan sebelum pemeriksaan",
						EN = "Clean your hands before examining",
					},
					after = { "wash", "undress" },
				},
			},
		},
		{
			id = "inspection",
			title = { ID = "Inspeksi", EN = "Inspection" },
			after = { "consent", "undress" },
			steps = {
				{
					id = "look_general",
					text = {
						ID = "Inspeksi (general survey), pasien duduk",
						EN = "General survey with the patient sitting",
					},
					action = { type = "UseTool", tool = "Look", target = { "Face", "Chest" } },
				},
				{
					id = "look_result",
					text = {
						ID = "Interpretasi inspeksi: DIMS, gizi, cara jalan, habitus, kesadaran",
						EN = "Interpret: deformity, inflammation, wasting, scars, nutrition, gait, consciousness",
					},
					action = { type = "Answer", field = "inspection_result" },
				},
				{
					id = "lie",
					text = { ID = "Pasien berbaring", EN = "Ask the patient to lie down" },
					action = { type = "Say", choice = "lie" },
				},
			},
		},
		{
			id = "palpation",
			title = { ID = "Palpasi", EN = "Palpation" },
			after = { "consent", "look_general" },
			steps = {
				{
					id = "explain_palpation",
					text = { ID = "Jelaskan mau ngapain (palpasi)", EN = "Explain palpation" },
					action = { type = "Say", choice = "explain_palpation" },
				},
				"warm_hands",
				{
					id = "palpate_light",
					text = { ID = "Palpasi superfisial", EN = "Light palpation" },
					action = { type = "UseTool", tool = "Palpate", target = "Chest" },
					after = { "wash_before", "warm_hands" },
				},
				{
					id = "expansion",
					text = { ID = "Palpasi pengembangan dinding dada", EN = "Chest expansion" },
					action = { type = "UseTool", tool = "Expansion", target = "Chest" },
				},
				{
					id = "fremitus",
					text = {
						ID = "Palpasi fremitus (pasien bilang “77/88/99”)",
						EN = "Fremitus (the patient says “ninety-nine”)",
					},
					action = { type = "UseTool", tool = "Fremitus", target = "Chest" },
				},
				{
					id = "palpation_result",
					text = { ID = "Interpretasi palpasi", EN = "Interpret the palpation" },
					action = { type = "Answer", field = "palpation_result" },
				},
			},
		},
		{
			id = "percussion",
			title = { ID = "Perkusi", EN = "Percussion" },
			after = { "consent", "palpate_light" },
			steps = {
				{
					id = "explain_percussion",
					text = { ID = "Jelaskan mau ngapain (perkusi)", EN = "Explain percussion" },
					action = { type = "Say", choice = "explain_percussion" },
				},
				{
					id = "percuss",
					text = {
						ID = "Perkusi 6 titik kanan-kiri, mengular",
						EN = "Percuss 6 points on each side, zigzag",
					},
					action = {
						type = "UseTool",
						tool = "Percuss",
						target = {
							"ThoraxR1",
							"ThoraxL1",
							"ThoraxL2",
							"ThoraxR2",
							"ThoraxR3",
							"ThoraxL3",
							"ThoraxL4",
							"ThoraxR4",
							"ThoraxR5",
							"ThoraxL5",
							"ThoraxL6",
							"ThoraxR6",
						},
					},
					points = 3,
					hint = {
						ID = "Mulai dari atas dan selalu bandingkan kanan dengan kiri.",
						EN = "Start at the top and always compare right with left.",
					},
					feedback = {
						ID = "No. 6 kanan pekak (hepar); no. 4, 5, 6 kiri redup (jantung); sisanya sonor.",
						EN = "Right 6 is flat (liver); left 4, 5, 6 are dull (heart); the rest is resonant.",
					},
				},
				{
					id = "percussion_result",
					text = { ID = "Interpretasi perkusi", EN = "Interpret the percussion" },
					action = { type = "Answer", field = "percussion_result" },
				},
			},
		},
		{
			id = "auscultation",
			title = { ID = "Auskultasi", EN = "Auscultation" },
			after = { "consent", "percuss" },
			steps = {
				{
					id = "explain_auscultation",
					text = { ID = "Jelaskan mau ngapain (auskultasi)", EN = "Explain auscultation" },
					action = { type = "Say", choice = "explain_auscultation" },
				},
				{
					id = "listen_lungs",
					text = {
						ID = "Auskultasi vesikuler: 6 titik kanan-kiri",
						EN = "Listen to the lungs: 6 points on each side",
					},
					action = {
						type = "UseTool",
						tool = "Stethoscope",
						target = {
							"ThoraxR1",
							"ThoraxL1",
							"ThoraxL2",
							"ThoraxR2",
							"ThoraxR3",
							"ThoraxL3",
							"ThoraxL4",
							"ThoraxR4",
							"ThoraxR5",
							"ThoraxL5",
							"ThoraxL6",
							"ThoraxR6",
						},
					},
					points = 3,
				},
				{
					id = "listen_bronchus",
					text = {
						ID = "Auskultasi bronkus: dekat sternum atas",
						EN = "Listen to the bronchi near the upper sternum",
					},
					action = { type = "UseTool", tool = "Stethoscope", target = "Bronchus" },
				},
				{
					id = "listen_heart",
					text = {
						ID = "Auskultasi jantung, BJ I dan II: ICS 2 dan ICS 5",
						EN = "Listen to the heart, S1 and S2: ICS 2 and ICS 5",
					},
					action = { type = "UseTool", tool = "Stethoscope", target = { "HeartBase", "HeartApex" } },
				},
				{
					id = "auscultation_result",
					text = { ID = "Interpretasi auskultasi", EN = "Interpret the auscultation" },
					action = { type = "Answer", field = "auscultation_result" },
				},
			},
		},
		{
			id = "closing",
			title = { ID = "Penutup", EN = "Closing" },
			after = { "consent" },
			steps = {
				"dress",
				{ use = "wash_end", after = { "wash_before", "palpate_light", "percuss", "listen_lungs" } },
				"exam_done",
				"brief_result",
				"anything_to_add",
				"thanks",
			},
		},
	},
}
