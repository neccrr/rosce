local tympanic = { ID = "Timpani.", EN = "Tympanic." }
local liver = { ID = "Pekak (hepar).", EN = "Flat (liver)." }
local bowel = { ID = "Bising usus 18x/menit, normal.", EN = "Bowel sounds 18 per minute, normal." }
local soft = { ID = "Supel, tidak ada nyeri tekan.", EN = "Soft, no tenderness." }
local deep = { ID = "Tidak ada massa atau pembesaran organ.", EN = "No mass or enlarged organ." }

return {
	station = "Abdomen",
	title = { ID = "Pemeriksaan Fisik Abdomen", EN = "Abdominal Examination" },
	posture = "Lie",
	clothing = "top",
	dialogue = { "start_now", "sit", "stand" },
	findings = {
		["Look:Face"] = {
			ID = "Sadar penuh, tampak baik, gizi cukup.",
			EN = "Fully conscious, looks well, well nourished.",
		},
		["Look:Abdomen"] = {
			ID = "Perut datar. Tidak ada deformitas, inflamasi, muscle wasting, atau sikatrik.",
			EN = "Flat abdomen. No deformity, inflammation, wasting or scars.",
		},
		["Percuss:RightHypochondrium"] = liver,
		["Percuss:Epigastrium"] = liver,
		Percuss = tympanic,
		["Stethoscope:Epigastrium"] = {
			ID = "Tidak terdengar bruit aorta abdominalis.",
			EN = "No bruit over the abdominal aorta.",
		},
		Stethoscope = bowel,
		Palpate = soft,
		PalpateDeep = deep,
	},
	fields = {
		inspection_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = { ID = "Tidak ada DIMS, kesadaran baik", EN = "No abnormality, fully conscious" },
				},
				{ id = "distended", text = { ID = "Perut tampak membuncit", EN = "Distended abdomen" } },
				{ id = "scar", text = { ID = "Ada sikatrik bekas operasi", EN = "Surgical scar" } },
			},
		},
		auscultation_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = {
						ID = "Bising usus 16–23x, tidak ada ruptur aorta abdominal",
						EN = "Bowel sounds 16–23, no sign of aortic rupture",
					},
				},
				{ id = "increased", text = { ID = "Bising usus meningkat", EN = "Increased bowel sounds" } },
				{ id = "absent", text = { ID = "Bising usus tidak terdengar", EN = "Absent bowel sounds" } },
			},
		},
		palpation_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = {
						ID = "Tidak ada nyeri tekan dan abnormalitas organ",
						EN = "No tenderness or organ abnormality",
					},
				},
				{
					id = "ruq_tender",
					text = {
						ID = "Nyeri tekan kanan atas, hepar membesar",
						EN = "Right upper tenderness, enlarged liver",
					},
				},
				{
					id = "rlq_tender",
					text = { ID = "Nyeri tekan kanan bawah", EN = "Right lower tenderness" },
				},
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
					text = { ID = "Inspeksi (general survey)", EN = "General survey" },
					action = { type = "UseTool", tool = "Look", target = { "Face", "Abdomen" } },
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
				{
					id = "bend_knees",
					text = { ID = "Kaki pasien ditekuk (jangan lupa!)", EN = "Bend the patient's knees" },
					action = { type = "Say", choice = "bend_knees" },
					points = 2,
					after = { "lie" },
					feedback = {
						ID = "Menekuk kaki membuat dinding perut rileks.",
						EN = "Bent knees relax the abdominal wall.",
					},
				},
			},
		},
		{
			id = "auscultation",
			title = { ID = "Auskultasi", EN = "Auscultation" },
			after = { "consent", "look_general" },
			steps = {
				{
					id = "explain_auscultation",
					text = { ID = "Jelaskan mau ngapain (auskultasi)", EN = "Explain auscultation" },
					action = { type = "Say", choice = "explain_auscultation" },
				},
				{
					id = "listen",
					text = {
						ID = "Auskultasi 5 titik: 4 regio perut dan bagian bawah epigastrium",
						EN = "Listen at 5 points: 4 quadrants and the lower epigastrium",
					},
					action = {
						type = "UseTool",
						tool = "Stethoscope",
						target = { "RightUpper", "LeftUpper", "RightLower", "LeftLower", "Epigastrium" },
					},
					points = 2,
					after = { "wash_before" },
					feedback = {
						ID = "Auskultasi abdomen dilakukan sebelum perkusi dan palpasi agar bising usus tidak berubah.",
						EN = "Listen before you percuss or palpate, because touching changes the bowel sounds.",
					},
				},
				{
					id = "auscultation_result",
					text = { ID = "Interpretasi auskultasi", EN = "Interpret the auscultation" },
					action = { type = "Answer", field = "auscultation_result" },
				},
			},
		},
		{
			id = "percussion",
			title = { ID = "Perkusi", EN = "Percussion" },
			after = { "consent", "listen" },
			steps = {
				{
					id = "explain_percussion",
					text = { ID = "Jelaskan mau ngapain (perkusi)", EN = "Explain percussion" },
					action = { type = "Say", choice = "explain_percussion" },
				},
				"warm_hands",
				{
					id = "percuss",
					text = { ID = "Perkusi 9 regio", EN = "Percuss all 9 regions" },
					action = {
						type = "UseTool",
						tool = "Percuss",
						target = {
							"RightHypochondrium",
							"Epigastrium",
							"LeftHypochondrium",
							"RightLumbar",
							"Umbilical",
							"LeftLumbar",
							"RightIliac",
							"Hypogastrium",
							"LeftIliac",
						},
					},
					points = 3,
					after = { "warm_hands" },
					feedback = {
						ID = "Hipokondrium dekstra dan epigastrium pekak (hepar), sisanya timpani.",
						EN = "The right hypochondrium and epigastrium are flat (liver); the rest is tympanic.",
					},
				},
			},
		},
		{
			id = "palpation",
			title = { ID = "Palpasi", EN = "Palpation" },
			after = { "consent", "percuss" },
			steps = {
				{
					id = "explain_palpation",
					text = { ID = "Jelaskan mau ngapain (palpasi)", EN = "Explain palpation" },
					action = { type = "Say", choice = "explain_palpation" },
				},
				"tell_pain",
				{
					id = "palpate_light",
					text = {
						ID = "Palpasi superfisial (1 tangan, di 4 regio)",
						EN = "Light palpation (one hand, 4 quadrants)",
					},
					action = {
						type = "UseTool",
						tool = "Palpate",
						target = { "RightUpper", "LeftUpper", "RightLower", "LeftLower" },
					},
					points = 2,
				},
				{
					id = "palpate_deep",
					text = {
						ID = "Palpasi dalam (2 tangan, di 4 regio)",
						EN = "Deep palpation (two hands, 4 quadrants)",
					},
					action = {
						type = "UseTool",
						tool = "PalpateDeep",
						target = { "RightUpper", "LeftUpper", "RightLower", "LeftLower" },
					},
					points = 2,
					after = { "palpate_light" },
				},
				{
					id = "palpation_result",
					text = { ID = "Interpretasi palpasi", EN = "Interpret the palpation" },
					action = { type = "Answer", field = "palpation_result" },
				},
			},
		},
		{
			id = "closing",
			title = { ID = "Penutup", EN = "Closing" },
			after = { "consent" },
			steps = {
				"exam_done",
				"dress",
				{ use = "wash_end", after = { "wash_before", "listen", "percuss", "palpate_deep" } },
				"brief_result",
				"anything_to_add",
				"thanks",
			},
		},
	},
}
