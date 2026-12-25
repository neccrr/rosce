-- Findings describe both sides at once. `$romStyle` in a step is replaced by the
-- case's `romStyle`: Active or Passive.
return {
	station = "UpperLimb",
	title = { ID = "Ekstremitas Superior", EN = "Upper Limb" },
	timeLimit = 10 * 60,
	posture = "Sit",
	clothing = "arm",
	dialogue = { "start_now", "lie" },
	findings = {
		["Look:ShoulderFront"] = {
			ID = "Bahu simetris, tidak ada DIMS.",
			EN = "Symmetrical shoulders, no abnormality.",
		},
		["Look:ShoulderSide"] = { ID = "Kontur deltoid normal.", EN = "Normal deltoid contour." },
		["Look:ShoulderBack"] = {
			ID = "Tidak ada tanda skoliosis atau prominent scapula.",
			EN = "No scoliosis or prominent scapula.",
		},
		["Look:ElbowFront"] = {
			ID = "Carrying angle normal (pria 2–26°, wanita 2–22°).",
			EN = "Normal carrying angle (men 2–26°, women 2–22°).",
		},
		["Look:ElbowBack"] = {
			ID = "Tidak ada nodul, inflamasi, atau deformitas.",
			EN = "No nodules, inflammation or deformity.",
		},
		["Look:WristBack"] = { ID = "Tidak ada nodul, warna normal.", EN = "No nodules, normal colour." },
		["Look:WristPalm"] = {
			ID = "Tidak ada atrofi tenar, warna normal.",
			EN = "No thenar wasting, normal colour.",
		},
		Look = { ID = "Tidak ada kelainan.", EN = "Nothing abnormal." },
		Palpate = {
			ID = "Tidak ada nyeri tekan, pembengkakan, atau peningkatan suhu.",
			EN = "No tenderness, swelling or warmth.",
		},
	},
	rom = {
		Shoulder = {
			{
				id = "FlexExt",
				name = { ID = "Fleksi – ekstensi", EN = "Flexion – extension" },
				result = {
					ID = "Fleksi 0–180°, ekstensi 0–60°, kanan dan kiri sama.",
					EN = "Flexion 0–180°, extension 0–60°, equal on both sides.",
				},
			},
			{
				id = "AbdAdd",
				name = { ID = "Abduksi – adduksi", EN = "Abduction – adduction" },
				result = {
					ID = "Abduksi 0–180°, adduksi 0–45°, kanan dan kiri sama.",
					EN = "Abduction 0–180°, adduction 0–45°, equal on both sides.",
				},
			},
			{
				id = "Rotation",
				name = { ID = "Rotasi internal – eksternal", EN = "Internal – external rotation" },
				result = {
					ID = "Rotasi internal 0–70°, eksternal 0–90°, kanan dan kiri sama.",
					EN = "Internal 0–70°, external 0–90°, equal on both sides.",
				},
			},
		},
		Elbow = {
			{
				id = "FlexExt",
				name = { ID = "Fleksi – ekstensi", EN = "Flexion – extension" },
				result = {
					ID = "Fleksi 0–150°, ekstensi penuh, kanan dan kiri sama.",
					EN = "Flexion 0–150°, full extension, equal on both sides.",
				},
			},
			{
				id = "ProSup",
				name = { ID = "Pronasi – supinasi", EN = "Pronation – supination" },
				result = {
					ID = "Pronasi 0–75°, supinasi 0–80°.",
					EN = "Pronation 0–75°, supination 0–80°.",
				},
			},
		},
		Wrist = {
			{
				id = "FlexExt",
				name = { ID = "Fleksi – ekstensi", EN = "Flexion – extension" },
				result = {
					ID = "Fleksi 0–80°, ekstensi 0–70°.",
					EN = "Flexion 0–80°, extension 0–70°.",
				},
			},
			{
				id = "Deviation",
				name = { ID = "Deviasi radial – ulnar", EN = "Radial – ulnar deviation" },
				result = {
					ID = "Deviasi radial 0–20°, ulnar 0–35°.",
					EN = "Radial 0–20°, ulnar 0–35°.",
				},
			},
			{
				id = "ProSup",
				name = { ID = "Supinasi – pronasi", EN = "Supination – pronation" },
				result = {
					ID = "Gerakan penuh, kanan dan kiri sama.",
					EN = "Full movement, equal on both sides.",
				},
			},
		},
		Thumb = {
			{
				id = "FlexExt",
				name = { ID = "Fleksi – ekstensi", EN = "Flexion – extension" },
				result = {
					ID = "Gerakan penuh, kanan dan kiri sama.",
					EN = "Full movement, equal on both sides.",
				},
			},
			{
				id = "AbdAdd",
				name = { ID = "Abduksi – adduksi", EN = "Abduction – adduction" },
				result = {
					ID = "Gerakan penuh, kanan dan kiri sama.",
					EN = "Full movement, equal on both sides.",
				},
			},
			{
				id = "Opposition",
				name = { ID = "Oposisi", EN = "Opposition" },
				result = {
					ID = "Ibu jari dapat menyentuh semua ujung jari.",
					EN = "The thumb reaches every fingertip.",
				},
			},
		},
	},
	fields = {
		look_result = {
			default = "normal",
			options = {
				{ id = "normal", text = { ID = "Tidak ada DIMS", EN = "No abnormality" } },
				{ id = "wasting", text = { ID = "Muscle wasting", EN = "Muscle wasting" } },
				{ id = "swelling", text = { ID = "Bengkak dan kemerahan", EN = "Swelling and redness" } },
			},
		},
		palpation_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = {
						ID = "Tidak ada nyeri, fraktur, DIMS; suhu normal",
						EN = "No pain, fracture or abnormality; normal warmth",
					},
				},
				{
					id = "elbow_tender",
					text = { ID = "Nyeri tekan siku lateral", EN = "Tender outer elbow" },
				},
				{ id = "shoulder_tender", text = { ID = "Nyeri tekan bahu", EN = "Tender shoulder" } },
			},
		},
		rom_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = { ID = "ROM penuh, kanan dan kiri sama", EN = "Full range, equal on both sides" },
				},
				{
					id = "shoulder_limited",
					text = { ID = "ROM bahu kanan terbatas", EN = "Limited right shoulder" },
				},
				{
					id = "wrist_limited",
					text = { ID = "ROM pergelangan tangan terbatas", EN = "Limited wrist" },
				},
			},
		},
	},
	sections = {
		{
			id = "opening",
			title = { ID = "Pembukaan", EN = "Opening" },
			steps = { "greet", "identity", "complaint", "consent", "undress", "wash" },
		},
		{
			id = "look",
			title = { ID = "Inspeksi (Look)", EN = "Look" },
			after = { "consent", "undress" },
			steps = {
				{
					id = "stand",
					text = {
						ID = "Pasien berdiri dengan posisi anatomis",
						EN = "Patient stands in the anatomical position",
					},
					action = { type = "Say", choice = "stand" },
				},
				{
					id = "explain_look",
					text = { ID = "Jelaskan mau ngapain (inspeksi)", EN = "Explain inspection" },
					action = { type = "Say", choice = "explain_look" },
				},
				{
					id = "look_shoulder",
					text = {
						ID = "Bahu dari anterior, lateral, posterior",
						EN = "Shoulder from the front, side and back",
					},
					action = {
						type = "UseTool",
						tool = "Look",
						target = { "ShoulderFront", "ShoulderSide", "ShoulderBack" },
					},
				},
				{
					id = "look_elbow",
					text = { ID = "Siku dari anterior dan posterior", EN = "Elbow from the front and back" },
					action = { type = "UseTool", tool = "Look", target = { "ElbowFront", "ElbowBack" } },
				},
				{
					id = "look_wrist",
					text = {
						ID = "Pergelangan dan tangan dari dorsal dan palmar",
						EN = "Wrist and hand, back and palm",
					},
					action = { type = "UseTool", tool = "Look", target = { "WristBack", "WristPalm" } },
				},
				{
					id = "look_result",
					text = {
						ID = "Interpretasi inspeksi: ada/tidak ada DIMS",
						EN = "Interpret the inspection",
					},
					action = { type = "Answer", field = "look_result" },
				},
			},
		},
		{
			id = "feel",
			title = { ID = "Palpasi (Feel)", EN = "Feel" },
			after = { "consent", "wash", "look_shoulder" },
			steps = {
				{
					id = "explain_palpation",
					text = { ID = "Jelaskan mau ngapain (palpasi)", EN = "Explain palpation" },
					action = { type = "Say", choice = "explain_palpation" },
				},
				"warm_hands",
				"tell_pain",
				{
					id = "feel_shoulder",
					text = {
						ID = "Bahu: anterior, posterior, lateral",
						EN = "Shoulder: front, back and side",
					},
					action = {
						type = "UseTool",
						tool = "Palpate",
						target = { "ShoulderFront", "ShoulderBack", "ShoulderSide" },
					},
				},
				{
					id = "feel_elbow",
					text = { ID = "Siku: anterior, posterior, lateral", EN = "Elbow: front, back and side" },
					action = {
						type = "UseTool",
						tool = "Palpate",
						target = { "ElbowFront", "ElbowBack", "ElbowSide" },
					},
				},
				{
					id = "feel_wrist",
					text = {
						ID = "Pergelangan dan tangan: dorsal dan palmar",
						EN = "Wrist and hand: back and palm",
					},
					action = { type = "UseTool", tool = "Palpate", target = { "WristBack", "WristPalm" } },
				},
				{
					id = "palpation_result",
					text = { ID = "Interpretasi palpasi", EN = "Interpret the palpation" },
					action = { type = "Answer", field = "palpation_result" },
				},
			},
		},
		{
			id = "move",
			title = { ID = "ROM (Move)", EN = "Move" },
			after = { "consent", "wash", "feel_shoulder" },
			steps = {
				{
					id = "explain_rom",
					text = {
						ID = "Jelaskan mau ngapain (ROM), mulai dari sisi yang sehat",
						EN = "Explain the movements, starting with the healthy side",
					},
					action = { type = "Say", choice = "explain_rom" },
				},
				{
					id = "demonstrate",
					text = {
						ID = "Aktif: contohkan gerakannya. Pasif: stabilkan sendi, tangan lain menggerakkan",
						EN = "Active: show the movement. Passive: steady the joint and move it",
					},
					action = { type = "Say", choice = "demonstrate_rom" },
				},
				{
					id = "rom_shoulder_flexext",
					text = { ID = "Bahu: fleksi – ekstensi", EN = "Shoulder: flexion – extension" },
					action = {
						type = "MoveJoint",
						joint = "Shoulder",
						movement = "FlexExt",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_shoulder_abdadd",
					text = { ID = "Bahu: abduksi – adduksi", EN = "Shoulder: abduction – adduction" },
					action = {
						type = "MoveJoint",
						joint = "Shoulder",
						movement = "AbdAdd",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_shoulder_rotation",
					text = {
						ID = "Bahu: rotasi internal – eksternal",
						EN = "Shoulder: internal – external rotation",
					},
					action = {
						type = "MoveJoint",
						joint = "Shoulder",
						movement = "Rotation",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_elbow_flexext",
					text = { ID = "Siku: fleksi – ekstensi", EN = "Elbow: flexion – extension" },
					action = {
						type = "MoveJoint",
						joint = "Elbow",
						movement = "FlexExt",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_elbow_prosup",
					text = {
						ID = "Siku: pronasi – supinasi (siku fleksi 90°)",
						EN = "Elbow: pronation – supination (elbow at 90°)",
					},
					action = { type = "MoveJoint", joint = "Elbow", movement = "ProSup", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "sit",
					text = {
						ID = "Pasien duduk, tangan ditaruh di bed",
						EN = "Patient sits with the hand supported",
					},
					action = { type = "Say", choice = "sit" },
					after = { "rom_shoulder_flexext" },
				},
				{
					id = "rom_wrist_flexext",
					text = { ID = "Pergelangan: fleksi – ekstensi", EN = "Wrist: flexion – extension" },
					action = {
						type = "MoveJoint",
						joint = "Wrist",
						movement = "FlexExt",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_wrist_deviation",
					text = {
						ID = "Pergelangan: deviasi radial – ulnar",
						EN = "Wrist: radial – ulnar deviation",
					},
					action = {
						type = "MoveJoint",
						joint = "Wrist",
						movement = "Deviation",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_wrist_prosup",
					text = {
						ID = "Pergelangan: supinasi – pronasi",
						EN = "Wrist: supination – pronation",
					},
					action = { type = "MoveJoint", joint = "Wrist", movement = "ProSup", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_thumb_flexext",
					text = { ID = "Ibu jari: fleksi – ekstensi", EN = "Thumb: flexion – extension" },
					action = {
						type = "MoveJoint",
						joint = "Thumb",
						movement = "FlexExt",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_thumb_abdadd",
					text = { ID = "Ibu jari: abduksi – adduksi", EN = "Thumb: abduction – adduction" },
					action = { type = "MoveJoint", joint = "Thumb", movement = "AbdAdd", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_thumb_opposition",
					text = { ID = "Ibu jari: oposisi", EN = "Thumb: opposition" },
					action = {
						type = "MoveJoint",
						joint = "Thumb",
						movement = "Opposition",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_result",
					text = { ID = "Interpretasi ROM", EN = "Interpret the movements" },
					action = { type = "Answer", field = "rom_result" },
				},
			},
		},
		{
			id = "closing",
			title = { ID = "Penutup", EN = "Closing" },
			after = { "consent" },
			steps = {
				"dress",
				{ use = "wash_end", after = { "wash", "feel_shoulder", "rom_shoulder_flexext" } },
				"exam_done",
				"brief_result",
				"anything_to_add",
				"thanks",
			},
		},
	},
}
