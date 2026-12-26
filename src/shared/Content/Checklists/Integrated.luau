-- `Station.section` in `borrow` brings in a whole section of another checklist,
-- with its findings and answer options. `only` limits it to some cases.
return {
	station = "Integrated",
	title = { ID = "Integrasi", EN = "Integrated Station" },
	timeLimit = 15 * 60,
	posture = "Sit",
	clothing = "top",
	dialogue = { "start_now", "stand", "explain_look" },
	findings = {
		["Look:Face"] = { ID = "Tampak sakit ringan, tidak ada distress.", EN = "Mildly ill, no distress." },
		["Cuff:UpperArm"] = {
			ID = "Manset terpasang 3 jari di atas fossa cubiti.",
			EN = "The cuff sits three fingers above the elbow crease.",
		},
		["Thermometer:Axilla"] = { ID = "Suhu 36,8 °C.", EN = "Temperature 36.8 °C." },
		["Oximeter:Fingertip"] = { ID = "SpO2 98%.", EN = "SpO2 98%." },
		["CountPulse:RadialPulse"] = {
			ID = "Nadi 80x/menit, reguler, kuat.",
			EN = "Pulse 80 per minute, regular, strong.",
		},
		["CountBreaths:Chest"] = {
			ID = "Napas 16x/menit, reguler.",
			EN = "Breathing 16 per minute, regular.",
		},
		["Stethoscope:ElbowCrease"] = {
			ID = "Tekanan darah 120/80 mmHg.",
			EN = "Blood pressure 120/80 mmHg.",
		},
		["Palpate:Liver"] = { ID = "Hepar tidak teraba.", EN = "The liver cannot be felt." },
		["Palpate:Spleen"] = { ID = "Lien tidak teraba.", EN = "The spleen cannot be felt." },
	},
	fields = {
		gcs = { kind = "number", default = 15, tolerance = 0 },
		vitals_result = {
			default = "normal",
			options = {
				{ id = "normal", text = { ID = "Semua TTV normal", EN = "All vital signs normal" } },
				{
					id = "fever_fast",
					text = { ID = "Demam dengan nadi cepat", EN = "Fever with a fast pulse" },
				},
				{
					id = "fever_slow",
					text = {
						ID = "Demam dengan bradikardia relatif",
						EN = "Fever with a relatively slow pulse",
					},
				},
			},
		},
		diagnosis = {
			options = {
				{ id = "dengue", text = { ID = "Demam berdarah dengue", EN = "Dengue haemorrhagic fever" } },
				{ id = "malaria", text = { ID = "Malaria", EN = "Malaria" } },
				{ id = "typhoid", text = { ID = "Demam tifoid", EN = "Typhoid fever" } },
				{ id = "vertigo", text = { ID = "Vertigo (BPPV)", EN = "Vertigo (BPPV)" } },
				{ id = "tension", text = { ID = "Tension-type headache", EN = "Tension-type headache" } },
				{ id = "migraine", text = { ID = "Migrain", EN = "Migraine" } },
			},
		},
	},
	sections = {
		{
			id = "opening",
			title = { ID = "Pembukaan", EN = "Opening" },
			steps = { "greet", "consent", "comfortable", "identity" },
		},
		{ borrow = "Anamnesis.illness" },
		{
			id = "red_flags",
			title = { ID = "Red flag", EN = "Red flags" },
			after = { "consent" },
			steps = {
				{
					id = "red_flags",
					text = { ID = "Tanyakan red flag sesuai keluhan", EN = "Ask about warning signs" },
					action = { type = "Say", choice = "ask_red_flags" },
					points = 2,
				},
			},
		},
		{ borrow = "Anamnesis.past" },
		{ borrow = "Anamnesis.family" },
		{ borrow = "Anamnesis.social" },
		{
			id = "general",
			title = { ID = "Persiapan & keadaan umum", EN = "Preparation and general state" },
			after = { "consent", "complaint" },
			steps = {
				{
					id = "summary",
					text = { ID = "Rangkuman anamnesis", EN = "Summarise the history" },
					action = { type = "Say", choice = "summarise" },
				},
				"undress",
				{ use = "wash", id = "wash_before", after = { "undress" } },
				{
					id = "general_look",
					text = {
						ID = "Kesan umum: tampak sakit ringan/sedang/berat, tanda distress",
						EN = "General impression: how ill, any distress",
					},
					action = { type = "UseTool", tool = "Look", target = "Face" },
				},
				{
					id = "gcs",
					text = {
						ID = "Kesadaran (GCS): total Eye + Verbal + Motorik",
						EN = "Consciousness (GCS): total of eye, verbal and motor",
					},
					action = { type = "Answer", field = "gcs" },
					feedback = {
						ID = "Total 15 = compos mentis.",
						EN = "A total of 15 means fully conscious.",
					},
				},
			},
		},
		{
			id = "vitals",
			title = { ID = "Tanda vital (TTV)", EN = "Vital signs" },
			after = { "consent", "wash_before" },
			steps = {
				{
					id = "cuff",
					text = {
						ID = "Pasang manset di lengan atas, 3 jari di atas fossa cubiti",
						EN = "Put the cuff on the upper arm, three fingers above the elbow crease",
					},
					action = { type = "UseTool", tool = "Cuff", target = "UpperArm" },
				},
				{
					id = "blood_pressure",
					text = {
						ID = "Tekanan darah: stetoskop di a. brachialis",
						EN = "Blood pressure: stethoscope on the brachial artery",
					},
					action = { type = "UseTool", tool = "Stethoscope", target = "ElbowCrease" },
					points = 2,
					after = { "cuff" },
					feedback = {
						ID = "Pompa sampai denyut hilang, tambah 30 mmHg, lalu turunkan 2–3 mmHg/detik.",
						EN = "Pump until the pulse is gone, add 30 mmHg, then release 2–3 mmHg per second.",
					},
				},
				{
					id = "pulse",
					text = { ID = "Nadi: raba a. radialis", EN = "Pulse: feel the radial artery" },
					action = { type = "UseTool", tool = "CountPulse", target = "RadialPulse" },
					feedback = {
						ID = "Hitung 1 menit. Normal 60–100x/menit; nilai irama dan kekuatan.",
						EN = "Count for 1 minute. Normal is 60–100; note rhythm and strength.",
					},
				},
				{
					id = "breaths",
					text = {
						ID = "Laju napas: hitung tanpa memberi tahu pasien",
						EN = "Breathing rate: count without telling the patient",
					},
					action = { type = "UseTool", tool = "CountBreaths", target = "Chest" },
					feedback = { ID = "Normal 12–20x/menit.", EN = "Normal is 12–20 per minute." },
				},
				{
					id = "temperature",
					text = {
						ID = "Suhu: termometer di aksila yang kering",
						EN = "Temperature: in a dry armpit",
					},
					action = { type = "UseTool", tool = "Thermometer", target = "Axilla" },
					feedback = { ID = "Normal 36,5–37,5 °C.", EN = "Normal is 36.5–37.5 °C." },
				},
				{
					id = "oxygen",
					text = { ID = "SpO2: oksimeter di ujung jari", EN = "SpO2: oximeter on a fingertip" },
					action = { type = "UseTool", tool = "Oximeter", target = "Fingertip" },
					feedback = { ID = "Normal ≥95%.", EN = "Normal is 95% or more." },
				},
				{
					id = "vitals_result",
					text = { ID = "Interpretasi TTV", EN = "Interpret the vital signs" },
					action = { type = "Answer", field = "vitals_result" },
					points = 2,
				},
			},
		},
		{ borrow = "Thorax.inspection", only = "thorax" },
		{ borrow = "Thorax.palpation", only = "thorax" },
		{ borrow = "Thorax.percussion", only = "thorax" },
		{ borrow = "Thorax.auscultation", only = "thorax" },
		{ borrow = "Abdomen.inspection", only = "abdomen" },
		{ borrow = "Abdomen.auscultation", only = "abdomen" },
		{ borrow = "Abdomen.percussion", only = "abdomen" },
		{ borrow = "Abdomen.palpation", only = "abdomen" },
		{
			id = "organs",
			title = { ID = "Hepar dan lien", EN = "Liver and spleen" },
			only = "abdomen",
			after = { "consent", "palpate_light" },
			steps = {
				{
					id = "palpate_organs",
					text = { ID = "Palpasi hepar dan lien", EN = "Feel the liver and spleen" },
					action = { type = "UseTool", tool = "Palpate", target = { "Liver", "Spleen" } },
					points = 2,
				},
			},
		},
		{
			id = "closing",
			title = { ID = "Penutup", EN = "Closing" },
			after = { "consent" },
			steps = {
				"dress",
				{ use = "wash_end", after = { "wash_before", "pulse", "palpate_light" } },
				{
					id = "diagnosis",
					text = {
						ID = "Interpretasi seluruh hasil: diagnosis yang paling mungkin",
						EN = "Interpret everything: the most likely diagnosis",
					},
					action = { type = "Answer", field = "diagnosis" },
					points = 3,
				},
				"brief_result",
				"anything_to_add",
				"any_questions",
				"thanks",
			},
		},
	},
}
