-- Findings describe both sides at once. `$romStyle` in a step is replaced by the
-- case's `romStyle`: Active or Passive.
return {
	station = "LowerLimb",
	title = { ID = "Ekstremitas Inferior", EN = "Lower Limb" },
	timeLimit = 10 * 60,
	posture = "Sit",
	clothing = "leg",
	dialogue = {
		"start_now",
		{
			id = "walk",
			topic = "position",
			posture = "Stand",
			text = { ID = "Silakan berjalan beberapa langkah.", EN = "Please walk a few steps." },
			reply = { ID = "Cara jalan normal, tidak pincang.", EN = "Normal gait, no limp." },
		},
		{
			id = "prone",
			topic = "position",
			posture = "Prone",
			text = { ID = "Silakan tengkurap.", EN = "Please lie on your front." },
			reply = { ID = "Baik.", EN = "All right." },
		},
	},
	findings = {
		["Look:HipFront"] = {
			ID = "Tidak ada pelvic tilt, SIAS sejajar.",
			EN = "No pelvic tilt, hip bones level.",
		},
		["Look:HipSide"] = { ID = "Kontur panggul lateral normal.", EN = "Normal side contour." },
		["Look:HipBack"] = {
			ID = "Tidak ada pelvic tilt atau muscle wasting gluteus.",
			EN = "No pelvic tilt or gluteal wasting.",
		},
		["Look:KneeFront"] = { ID = "Tidak ada genu valgum atau varum.", EN = "No knock knees or bow legs." },
		["Look:KneeSide"] = { ID = "Tidak ada genu recurvatum.", EN = "No backward bend of the knee." },
		["Look:KneeBack"] = { ID = "Fossa poplitea normal.", EN = "Normal back of the knee." },
		["Look:Foot"] = {
			ID = "Jari, kuku, dan tumit normal dan sejajar.",
			EN = "Toes, nails and heels normal and aligned.",
		},
		["Look:Sole"] = {
			ID = "Normal, tidak ada jamur atau hiperhidrosis.",
			EN = "Normal, no fungus or excess sweating.",
		},
		Look = { ID = "Tidak ada kelainan.", EN = "Nothing abnormal." },
		["TapeMeasure:LegTrue"] = {
			ID = "True leg length (SIAS – maleolus medialis): kanan 86 cm, kiri 86 cm.",
			EN = "True leg length (hip bone to inner ankle): right 86 cm, left 86 cm.",
		},
		["TapeMeasure:LegApparent"] = {
			ID = "Apparent leg length (umbilikus – maleolus medialis): kanan 94 cm, kiri 94 cm.",
			EN = "Apparent leg length (navel to inner ankle): right 94 cm, left 94 cm.",
		},
		["TapeMeasure:ThighCircumference"] = {
			ID = "Lingkar paha 10 cm di atas patella: kanan 46 cm, kiri 46 cm.",
			EN = "Thigh 10 cm above the kneecap: right 46 cm, left 46 cm.",
		},
		TapeMeasure = { ID = "Bukan titik ukur yang diminta.", EN = "That is not a measuring point." },
		Palpate = { ID = "Tidak ada nyeri tekan, suhu normal.", EN = "No tenderness, normal warmth." },
	},
	rom = {
		Hip = {
			{
				id = "FlexExt",
				name = { ID = "Fleksi – ekstensi", EN = "Flexion – extension" },
				result = {
					ID = "Fleksi 0–135°, ekstensi 0–20°, kanan dan kiri sama.",
					EN = "Flexion 0–135°, extension 0–20°, equal on both sides.",
				},
			},
			{
				id = "AbdAdd",
				name = { ID = "Abduksi – adduksi", EN = "Abduction – adduction" },
				result = {
					ID = "Abduksi 0–45°, adduksi 0–30°, kanan dan kiri sama.",
					EN = "Abduction 0–45°, adduction 0–30°, equal on both sides.",
				},
			},
			{
				id = "Rotation",
				name = { ID = "Rotasi internal – eksternal", EN = "Internal – external rotation" },
				result = {
					ID = "Rotasi internal 0–40°, eksternal 0–45°.",
					EN = "Internal 0–40°, external 0–45°.",
				},
			},
		},
		Knee = {
			{
				id = "FlexExt",
				name = { ID = "Fleksi – ekstensi", EN = "Flexion – extension" },
				result = {
					ID = "Fleksi 0–135°, ekstensi penuh, tanpa krepitasi.",
					EN = "Flexion 0–135°, full extension, no crepitus.",
				},
			},
			{
				id = "Rotation",
				name = { ID = "Rotasi internal – eksternal", EN = "Internal – external rotation" },
				result = {
					ID = "Rotasi ringan, kanan dan kiri sama.",
					EN = "Slight rotation, equal on both sides.",
				},
			},
		},
		Ankle = {
			{
				id = "ProSup",
				name = { ID = "Supinasi – pronasi", EN = "Supination – pronation" },
				result = {
					ID = "Gerakan penuh, kanan dan kiri sama.",
					EN = "Full movement, equal on both sides.",
				},
			},
			{
				id = "DorsiPlantar",
				name = { ID = "Dorsofleksi – plantarfleksi", EN = "Dorsiflexion – plantarflexion" },
				result = {
					ID = "Dorsofleksi 0–20°, plantarfleksi 0–50°.",
					EN = "Dorsiflexion 0–20°, plantarflexion 0–50°.",
				},
			},
		},
	},
	fields = {
		look_result = {
			default = "normal",
			options = {
				{ id = "normal", text = { ID = "Tidak ada DIMS", EN = "No abnormality" } },
				{ id = "varum", text = { ID = "Genu varum", EN = "Bow legs" } },
				{ id = "wasting", text = { ID = "Muscle wasting paha", EN = "Thigh wasting" } },
			},
		},
		palpation_result = {
			default = "normal",
			options = {
				{
					id = "normal",
					text = { ID = "Tidak ada nyeri, suhu normal", EN = "No pain, normal warmth" },
				},
				{
					id = "knee_tender",
					text = { ID = "Nyeri tekan dan hangat di lutut", EN = "Tender, warm knee" },
				},
				{
					id = "thigh_wasting",
					text = { ID = "Lingkar paha kanan mengecil", EN = "Smaller right thigh" },
				},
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
					id = "knee_limited",
					text = { ID = "ROM lutut kanan terbatas", EN = "Limited right knee" },
				},
				{ id = "hip_limited", text = { ID = "ROM panggul terbatas", EN = "Limited hip" } },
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
			title = { ID = "Inspeksi berdiri (Look)", EN = "Look, standing" },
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
					id = "look_hip",
					text = {
						ID = "Hip anterior, lateral, posterior",
						EN = "Hip from the front, side and back",
					},
					action = {
						type = "UseTool",
						tool = "Look",
						target = { "HipFront", "HipSide", "HipBack" },
					},
				},
				{
					id = "gait",
					text = { ID = "Walking gait (posisi jalan)", EN = "Watch the patient walk" },
					action = { type = "Say", choice = "walk" },
				},
				{
					id = "look_knee",
					text = {
						ID = "Knee anterior, posterior, lateral",
						EN = "Knee from the front, back and side",
					},
					action = {
						type = "UseTool",
						tool = "Look",
						target = { "KneeFront", "KneeBack", "KneeSide" },
					},
				},
				{
					id = "look_foot",
					text = {
						ID = "Ankle dan kaki: jari, kuku, tumit",
						EN = "Ankle and foot: toes, nails, heels",
					},
					action = { type = "UseTool", tool = "Look", target = "Foot" },
				},
				{
					id = "look_result",
					text = { ID = "Interpretasi inspeksi: DIMS", EN = "Interpret the inspection" },
					action = { type = "Answer", field = "look_result" },
				},
			},
		},
		{
			id = "look_lying",
			title = { ID = "Inspeksi telentang", EN = "Look, lying down" },
			after = { "consent", "look_hip" },
			steps = {
				{
					id = "lie",
					text = { ID = "Suruh pasien tiduran", EN = "Ask the patient to lie down" },
					action = { type = "Say", choice = "lie" },
				},
				{
					id = "leg_length",
					text = {
						ID = "Ukur panjang kaki: true dan apparent leg length",
						EN = "Measure true and apparent leg length",
					},
					action = { type = "UseTool", tool = "TapeMeasure", target = { "LegTrue", "LegApparent" } },
					points = 2,
					after = { "lie" },
					feedback = {
						ID = "True: SIAS ke maleolus medialis. Apparent: umbilikus ke maleolus medialis.",
						EN = "True: hip bone to inner ankle. Apparent: navel to inner ankle.",
					},
				},
				{
					id = "look_sole",
					text = { ID = "Sisi plantar", EN = "Look at the soles" },
					action = { type = "UseTool", tool = "Look", target = "Sole" },
				},
			},
		},
		{
			id = "feel",
			title = { ID = "Palpasi (Feel)", EN = "Feel" },
			after = { "consent", "wash", "look_hip" },
			steps = {
				{
					id = "explain_palpation",
					text = { ID = "Jelaskan mau ngapain (palpasi)", EN = "Explain palpation" },
					action = { type = "Say", choice = "explain_palpation" },
				},
				"warm_hands",
				"tell_pain",
				{
					id = "feel_adductor",
					text = {
						ID = "Panggul: palpasi m. adductor longus",
						EN = "Hip: feel the adductor longus",
					},
					action = { type = "UseTool", tool = "Palpate", target = "Adductor" },
				},
				{
					id = "feel_trochanter",
					text = {
						ID = "Panggul: rotasi eksternal, palpasi trochanter minor",
						EN = "Hip: rotate outwards and feel the lesser trochanter",
					},
					action = { type = "UseTool", tool = "Palpate", target = "Trochanter" },
				},
				{
					id = "feel_knee",
					text = { ID = "Lutut: suhu, nyeri tekan", EN = "Knee: warmth and tenderness" },
					action = { type = "UseTool", tool = "Palpate", target = "KneeFront" },
				},
				{
					id = "thigh",
					text = {
						ID = "Ukur lingkar paha 10 cm di atas patella",
						EN = "Measure the thigh 10 cm above the kneecap",
					},
					action = { type = "UseTool", tool = "TapeMeasure", target = "ThighCircumference" },
				},
				{
					id = "feel_ankle",
					text = {
						ID = "Tumit dan kaki: maleolus, nyeri, suhu",
						EN = "Ankle and foot: ankle bones, pain, warmth",
					},
					action = { type = "UseTool", tool = "Palpate", target = "Malleolus" },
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
			after = { "consent", "wash", "feel_knee" },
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
					id = "rom_hip_flexext",
					text = { ID = "Panggul: fleksi – ekstensi", EN = "Hip: flexion – extension" },
					action = { type = "MoveJoint", joint = "Hip", movement = "FlexExt", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_hip_abdadd",
					text = { ID = "Panggul: abduksi – adduksi", EN = "Hip: abduction – adduction" },
					action = { type = "MoveJoint", joint = "Hip", movement = "AbdAdd", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_hip_rotation",
					text = {
						ID = "Panggul: rotasi internal – eksternal (fleksi 90°)",
						EN = "Hip: internal – external rotation (at 90°)",
					},
					action = { type = "MoveJoint", joint = "Hip", movement = "Rotation", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_knee_flexext",
					text = { ID = "Lutut: fleksi – ekstensi", EN = "Knee: flexion – extension" },
					action = { type = "MoveJoint", joint = "Knee", movement = "FlexExt", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_knee_rotation",
					text = {
						ID = "Lutut: rotasi internal – eksternal",
						EN = "Knee: internal – external rotation",
					},
					action = {
						type = "MoveJoint",
						joint = "Knee",
						movement = "Rotation",
						style = "$romStyle",
					},
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "sit",
					text = {
						ID = "Pasien duduk sebelum pemeriksaan tumit dan kaki",
						EN = "Patient sits before the ankle movements",
					},
					action = { type = "Say", choice = "sit" },
					after = { "rom_knee_flexext" },
				},
				{
					id = "rom_ankle_prosup",
					text = {
						ID = "Tumit dan kaki: supinasi – pronasi",
						EN = "Ankle: supination – pronation",
					},
					action = { type = "MoveJoint", joint = "Ankle", movement = "ProSup", style = "$romStyle" },
					feedback = {
						ID = "Pilih ROM aktif atau pasif sesuai instruksi penguji.",
						EN = "Use active or passive movement as the examiner asked.",
					},
				},
				{
					id = "rom_ankle_dorsiplantar",
					text = {
						ID = "Tumit dan kaki: dorsofleksi – plantarfleksi",
						EN = "Ankle: dorsiflexion – plantarflexion",
					},
					action = {
						type = "MoveJoint",
						joint = "Ankle",
						movement = "DorsiPlantar",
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
				{ use = "wash_end", after = { "wash", "feel_knee", "rom_hip_flexext" } },
				"exam_done",
				"brief_result",
				"anything_to_add",
				"thanks",
			},
		},
	},
}
