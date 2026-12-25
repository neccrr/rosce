-- `only` limits a step to cases that list that word in `include`.
return {
	station = "Anthropometry",
	title = { ID = "Antropometri dan Status Gizi", EN = "Anthropometry and Nutrition" },
	posture = "Stand",
	clothing = "arm",
	dialogue = {
		"start_now",
		{
			id = "explain_purpose",
			topic = "explain",
			text = {
				ID = "Pengukuran ini untuk menilai status gizi.",
				EN = "These measurements show your nutritional status.",
			},
			reply = { ID = "Baik, Dok.", EN = "All right." },
		},
		{
			id = "explain_weight",
			topic = "explain",
			text = { ID = "Sekarang saya akan mengukur berat badan.", EN = "Now I will measure the weight." },
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "explain_height",
			topic = "explain",
			text = {
				ID = "Sekarang saya akan mengukur tinggi atau panjang badan.",
				EN = "Now I will measure the height or length.",
			},
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "explain_arm",
			topic = "explain",
			text = {
				ID = "Sekarang saya akan mengukur lingkar lengan atas.",
				EN = "Now I will measure the upper arm.",
			},
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "remove_shoes",
			topic = "position",
			text = {
				ID = "Mohon lepas alas kaki, jaket, aksesoris kepala, dan isi kantong.",
				EN = "Please take off shoes, jacket and head accessories, and empty the pockets.",
			},
			reply = { ID = "Sudah, Dok.", EN = "Done." },
		},
		{
			id = "on_scale",
			topic = "position",
			posture = "OnScale",
			text = {
				ID = "Silakan naik timbangan: berdiri tegak, lihat lurus ke depan, jangan berpegangan.",
				EN = "Please step on the scale: stand straight, look ahead, don't hold on.",
			},
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "on_stadiometer",
			topic = "position",
			posture = "OnStadiometer",
			text = {
				ID = "Berdiri membelakangi alat: oksiput, skapula, bokong, dan tumit menempel.",
				EN = "Stand with your back to the pole: head, shoulder blades, buttocks and heels touching.",
			},
			reply = { ID = "Seperti ini, Dok?", EN = "Like this?" },
		},
		{
			id = "breathe_in",
			topic = "position",
			text = { ID = "Tarik napas dan pertahankan sebentar.", EN = "Breathe in and hold for a moment." },
			reply = { ID = "(menarik napas)", EN = "(breathes in)" },
		},
		{
			id = "ask_arm",
			topic = "position",
			text = {
				ID = "Lengan mana yang jarang dipakai? Mohon singsingkan lengan bajunya.",
				EN = "Which arm do you use less? Please roll up that sleeve.",
			},
			reply = { ID = "Yang kiri, Dok.", EN = "The left one." },
			clothes = "off",
		},
		{
			id = "relax_arm",
			topic = "position",
			text = { ID = "Luruskan dan lemaskan lengannya.", EN = "Straighten and relax the arm." },
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "breathe_out",
			topic = "position",
			text = {
				ID = "Bernapas biasa saja. Saya mengukur di akhir embusan napas.",
				EN = "Breathe normally. I will measure at the end of a breath out.",
			},
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "baby_undress",
			only = "baby",
			topic = "position",
			clothes = "off",
			text = {
				ID = "Bu, mohon lepas pakaian tebal, topi, dan sepatu bayinya.",
				EN = "Please take off the baby's thick clothes, hat and shoes.",
			},
			reply = { ID = "(Ibu) Sudah, Dok.", EN = "(Mother) Done." },
		},
		{
			id = "baby_on_scale",
			only = "baby",
			topic = "position",
			posture = "OnBabyScale",
			text = {
				ID = "Saya baringkan bayi di tengah timbangan, tangan saya menjaga tanpa menyentuh.",
				EN = "I lay the baby in the middle of the scale, with my hands close but not touching.",
			},
			reply = { ID = "(Ibu) Baik, Dok.", EN = "(Mother) All right." },
		},
		{
			id = "baby_on_board",
			only = "baby",
			topic = "position",
			posture = "OnInfantometer",
			text = {
				ID = "Bu, tolong pegang kepala bayi agar menempel di papan kepala.",
				EN = "Please hold the baby's head against the headboard.",
			},
			reply = { ID = "(Ibu) Seperti ini, Dok?", EN = "(Mother) Like this?" },
		},
		{
			id = "baby_straighten",
			only = "baby",
			topic = "position",
			text = {
				ID = "Saya tekan ringan lutut bayi agar lurus, telapak kaki tegak.",
				EN = "I gently press the knees straight, with the soles upright.",
			},
			reply = { ID = "(Ibu) Baik.", EN = "(Mother) All right." },
		},
	},
	findings = {
		["Palpate:Acromion"] = {
			ID = "Teraba acromion, batas atas pengukuran.",
			EN = "You feel the acromion, the upper landmark.",
		},
		["Palpate:Olecranon"] = {
			ID = "Teraba olecranon, batas bawah pengukuran.",
			EN = "You feel the olecranon, the lower landmark.",
		},
		["Palpate:LowestRib"] = {
			ID = "Teraba batas bawah iga terakhir.",
			EN = "You feel the lower border of the last rib.",
		},
		["Palpate:IliacCrest"] = { ID = "Teraba krista iliaka.", EN = "You feel the iliac crest." },
		["Palpate:Vertex"] = {
			ID = "Vertex adalah titik tertinggi kepala. Frankfort plane sudah mendatar.",
			EN = "The vertex is the highest point of the head. The Frankfort plane is level.",
		},
	},
	sections = {
		{
			id = "opening",
			title = { ID = "Pembukaan", EN = "Opening" },
			steps = {
				"greet",
				"identity",
				{
					use = "consent",
					text = {
						ID = "Informed consent: jelaskan tujuan pengukuran dan penilaian status gizi",
						EN = "Informed consent: explain the purpose of the measurements",
					},
					action = { type = "Say", choice = { "explain_purpose", "consent" } },
				},
			},
		},
		{
			id = "weight",
			title = { ID = "Berat badan", EN = "Weight" },
			only = "weight",
			after = { "consent" },
			steps = {
				{
					id = "explain_weight",
					text = { ID = "Jelaskan mau ngapain (ukur berat badan)", EN = "Explain the weighing" },
					action = { type = "Say", choice = "explain_weight" },
				},
				{
					id = "calibrate_scale",
					text = {
						ID = "Siapkan timbangan: kalibrasi ke angka 0",
						EN = "Prepare the scale: calibrate it to 0",
					},
					action = { type = "UseTool", tool = "Hand", target = "ZeroKnob" },
					points = 2,
					feedback = {
						ID = "Timbangan yang tidak menunjuk 0 membuat semua hasil bergeser.",
						EN = "A scale that is not at 0 shifts every reading.",
					},
				},
				{
					id = "remove_shoes",
					text = {
						ID = "Siapkan pasien: pakaian minimal, lepas alas kaki, keluarkan isi kantong",
						EN = "Prepare the patient: light clothes, no shoes, empty pockets",
					},
					action = { type = "Say", choice = "remove_shoes" },
				},
				{
					id = "on_scale",
					text = {
						ID = "Pasien naik timbangan: tegak, pandangan lurus, tidak berpegangan",
						EN = "Patient on the scale: upright, looking ahead, not holding on",
					},
					action = { type = "Say", choice = "on_scale" },
					after = { "remove_shoes", "calibrate_scale" },
				},
				{
					id = "weigh",
					text = {
						ID = "Baca skala dengan mata sejajar, ulangi 3x",
						EN = "Read the scale at eye level, 3 times",
					},
					action = { type = "UseTool", tool = "Hand", target = "ScaleDisplay" },
					times = 3,
					points = 3,
					after = { "on_scale", "calibrate_scale" },
				},
				{
					id = "avg_weight",
					text = { ID = "Rata-rata berat badan", EN = "Average weight" },
					action = { type = "Answer", field = "avgWeight" },
				},
			},
		},
		{
			id = "height",
			title = { ID = "Tinggi badan", EN = "Height" },
			only = "height",
			after = { "consent" },
			steps = {
				{
					id = "explain_height",
					text = {
						ID = "Jelaskan mau ngapain (ukur tinggi badan)",
						EN = "Explain the height measurement",
					},
					action = { type = "Say", choice = "explain_height" },
				},
				{
					id = "on_stadiometer",
					text = {
						ID = "Posisi antropometri: oksiput, skapula, bokong, tumit menempel",
						EN = "Position: head, shoulder blades, buttocks and heels touching",
					},
					action = { type = "Say", choice = "on_stadiometer" },
					after = { "remove_shoes" },
				},
				{
					id = "show_vertex",
					text = {
						ID = "Tunjukkan vertex dan Frankfort plane",
						EN = "Point out the vertex and the Frankfort plane",
					},
					action = { type = "UseTool", tool = "Palpate", target = "Vertex" },
				},
				{
					id = "breathe_in",
					text = { ID = "Pasien tarik napas saat diukur", EN = "Ask the patient to breathe in" },
					action = { type = "Say", choice = "breathe_in" },
				},
				{
					id = "measure_height",
					text = {
						ID = "Baca skala dengan mata sejajar garis indeks, ulangi 3x",
						EN = "Read the scale at eye level, 3 times",
					},
					action = { type = "UseTool", tool = "Hand", target = "HeadBar" },
					times = 3,
					points = 3,
					after = { "on_stadiometer", "breathe_in" },
				},
				{
					id = "avg_height",
					text = { ID = "Rata-rata tinggi badan", EN = "Average height" },
					action = { type = "Answer", field = "avgHeight" },
				},
			},
		},
		{
			id = "bmi",
			title = { ID = "IMT", EN = "BMI" },
			only = "bmi",
			steps = {
				{
					id = "bmi",
					text = {
						ID = "Hitung IMT = BB (kg) ÷ TB² (m)",
						EN = "Calculate BMI = weight ÷ height²",
					},
					action = { type = "Answer", field = "bmi" },
					points = 2,
					feedback = {
						ID = "Tinggi dipakai dalam meter, bukan sentimeter, lalu dikuadratkan.",
						EN = "Use the height in metres, not centimetres, and square it.",
					},
				},
				{
					id = "bmi_class",
					text = { ID = "Interpretasi IMT (Asia Pasifik)", EN = "Interpret the BMI (Asia-Pacific)" },
					action = { type = "Answer", field = "bmiClass" },
					points = 2,
					feedback = {
						ID = "<18,5 underweight; 18,5–22,9 normal; 23–24,9 at risk; 25–29,9 obesitas I; ≥30 obesitas II.",
						EN = "<18.5 underweight; 18.5–22.9 normal; 23–24.9 at risk; 25–29.9 obese I; ≥30 obese II.",
					},
				},
			},
		},
		{
			id = "waist",
			title = { ID = "Rasio pinggang-panggul (RLPP)", EN = "Waist-to-hip ratio" },
			only = "waist",
			after = { "consent" },
			steps = {
				{
					id = "find_waist",
					text = {
						ID = "Tentukan iga terakhir dan krista iliaka",
						EN = "Find the last rib and the iliac crest",
					},
					action = { type = "UseTool", tool = "Palpate", target = { "LowestRib", "IliacCrest" } },
				},
				{
					id = "breathe_out",
					text = { ID = "Pasien bernapas biasa", EN = "Ask the patient to breathe normally" },
					action = { type = "Say", choice = "breathe_out" },
				},
				{
					id = "measure_waist",
					text = {
						ID = "Ukur lingkar pinggang di titik tengahnya, 3x",
						EN = "Measure the waist midway between them, 3 times",
					},
					action = { type = "UseTool", tool = "TapeMeasure", target = "WaistMidpoint" },
					times = 3,
					points = 3,
					after = { "find_waist", "breathe_out" },
				},
				{
					id = "measure_hip",
					text = {
						ID = "Ukur lingkar panggul di bagian terlebar, 3x",
						EN = "Measure the hips at their widest, 3 times",
					},
					action = { type = "UseTool", tool = "TapeMeasure", target = "HipWidest" },
					times = 3,
					points = 3,
				},
				{
					id = "avg_waist",
					text = { ID = "Rata-rata lingkar pinggang", EN = "Average waist" },
					action = { type = "Answer", field = "avgWaist" },
				},
				{
					id = "avg_hip",
					text = { ID = "Rata-rata lingkar panggul", EN = "Average hips" },
					action = { type = "Answer", field = "avgHip" },
				},
				{
					id = "whr",
					text = {
						ID = "Hitung RLPP = pinggang ÷ panggul",
						EN = "Calculate the ratio = waist ÷ hips",
					},
					action = { type = "Answer", field = "whr" },
					points = 2,
				},
				{
					id = "whr_risk",
					text = { ID = "Interpretasi RLPP (Bray)", EN = "Interpret the ratio (Bray)" },
					action = { type = "Answer", field = "whrRisk" },
					feedback = {
						ID = "Bray: berisiko bila ≥0,95 (pria) atau ≥0,80 (wanita).",
						EN = "Bray: at risk from 0.95 in men and 0.80 in women.",
					},
				},
			},
		},
		{
			id = "arm",
			title = { ID = "LILA", EN = "Upper arm" },
			only = "arm",
			after = { "consent" },
			steps = {
				{
					id = "explain_arm",
					text = {
						ID = "Jelaskan mau ngapain (ukur lingkar lengan atas)",
						EN = "Explain the arm measurement",
					},
					action = { type = "Say", choice = "explain_arm" },
				},
				{
					id = "ask_arm",
					text = {
						ID = "Tanyakan lengan yang tidak aktif, lengan baju disingsingkan",
						EN = "Ask for the less active arm and roll up the sleeve",
					},
					action = { type = "Say", choice = "ask_arm" },
				},
				{
					id = "find_arm",
					text = {
						ID = "Tunjukkan letak acromion dan olecranon",
						EN = "Find the acromion and olecranon",
					},
					action = { type = "UseTool", tool = "Palpate", target = { "Acromion", "Olecranon" } },
					after = { "ask_arm" },
				},
				{
					id = "relax_arm",
					text = { ID = "Lengan lurus dan rileks", EN = "Arm straight and relaxed" },
					action = { type = "Say", choice = "relax_arm" },
				},
				{
					id = "measure_arm",
					text = {
						ID = "Lingkarkan pita di titik tengah: pas, tidak menekan; ulangi 3x",
						EN = "Tape around the midpoint: snug, not tight; 3 times",
					},
					action = { type = "UseTool", tool = "TapeMeasure", target = "ArmMidpoint" },
					times = 3,
					points = 3,
					after = { "find_arm", "relax_arm" },
				},
				{
					id = "avg_arm",
					text = { ID = "Rata-rata LILA", EN = "Average upper arm" },
					action = { type = "Answer", field = "avgArm" },
				},
				{
					id = "arm_risk",
					text = {
						ID = "Interpretasi LILA (WUS)",
						EN = "Interpret the result (women of childbearing age)",
					},
					action = { type = "Answer", field = "armRisk" },
					points = 2,
					feedback = {
						ID = "WUS: normal ≥23,5 cm; berisiko KEK bila <23,5 cm.",
						EN = "Normal from 23.5 cm; below that there is a risk of chronic energy deficiency.",
					},
				},
			},
		},
		{
			id = "baby_weight",
			title = { ID = "Berat badan bayi", EN = "Baby weight" },
			only = "baby",
			after = { "consent" },
			steps = {
				{
					id = "explain_baby_weight",
					text = {
						ID = "Jelaskan mau ngapain ke ibu/pendamping",
						EN = "Explain the weighing to the mother",
					},
					action = { type = "Say", choice = "explain_weight" },
				},
				{
					id = "lay_cloth",
					text = { ID = "Taruh alas kain di atas timbangan", EN = "Lay a cloth on the scale" },
					action = { type = "UseTool", tool = "Hand", target = "Cloth" },
				},
				{
					id = "calibrate_baby",
					text = { ID = "Kalibrasi/tara ke angka 0", EN = "Set the scale to 0" },
					action = { type = "UseTool", tool = "Hand", target = "BabyZero" },
					points = 2,
					after = { "lay_cloth" },
					feedback = {
						ID = "Tara dilakukan setelah alas kain dipasang, supaya berat kain tidak terhitung.",
						EN = "Set it to 0 after laying the cloth, so the cloth is not weighed.",
					},
				},
				{
					id = "undress_baby",
					text = {
						ID = "Lepas pakaian tebal, sepatu, dan aksesoris bayi",
						EN = "Take off thick clothes, shoes and accessories",
					},
					action = { type = "Say", choice = "baby_undress" },
				},
				{
					id = "baby_on_scale",
					text = {
						ID = "Baringkan bayi di tengah timbangan, tangan menjaga tanpa menyentuh",
						EN = "Lay the baby in the middle, hands close but not touching",
					},
					action = { type = "Say", choice = "baby_on_scale" },
					after = { "calibrate_baby", "undress_baby" },
				},
				{
					id = "weigh_baby",
					text = {
						ID = "Baca angka saat stabil, mata sejajar, ulangi 3x",
						EN = "Read the steady value at eye level, 3 times",
					},
					action = { type = "UseTool", tool = "Hand", target = "BabyScaleDisplay" },
					times = 3,
					points = 3,
					after = { "baby_on_scale" },
				},
				{
					id = "avg_baby_weight",
					text = { ID = "Rata-rata berat bayi", EN = "Average baby weight" },
					action = { type = "Answer", field = "avgWeight" },
				},
			},
		},
		{
			id = "baby_length",
			title = { ID = "Panjang badan bayi", EN = "Baby length" },
			only = "baby",
			after = { "consent" },
			steps = {
				{
					id = "explain_baby_length",
					text = {
						ID = "Jelaskan mau ngapain ke ibu; butuh 2 orang",
						EN = "Explain it; two people are needed",
					},
					action = { type = "Say", choice = "explain_height" },
				},
				{
					id = "baby_on_board",
					text = {
						ID = "Baringkan telentang, pendamping menahan kepala di papan kepala",
						EN = "Lay the baby on its back, with the mother holding the head to the board",
					},
					action = { type = "Say", choice = "baby_on_board" },
					after = { "undress_baby" },
				},
				{
					id = "baby_straighten",
					text = {
						ID = "Luruskan lutut dengan tekanan ringan, telapak kaki tegak",
						EN = "Gently straighten the knees, soles upright",
					},
					action = { type = "Say", choice = "baby_straighten" },
					after = { "baby_on_board" },
				},
				{
					id = "measure_length",
					text = {
						ID = "Geser papan kaki sampai menempel, baca skala, ulangi 3x",
						EN = "Slide the footboard to the soles and read, 3 times",
					},
					action = { type = "UseTool", tool = "Hand", target = "FootBoard" },
					times = 3,
					points = 3,
					after = { "baby_straighten" },
				},
				{
					id = "avg_length",
					text = { ID = "Rata-rata panjang badan", EN = "Average length" },
					action = { type = "Answer", field = "avgHeight" },
				},
			},
		},
		{
			id = "child",
			title = { ID = "Anak: TB/U dan IMT/U", EN = "Child: height and BMI for age" },
			only = "child",
			steps = {
				{
					id = "age_months",
					text = {
						ID = "Hitung umur anak dalam bulan penuh",
						EN = "Calculate the age in full months",
					},
					action = { type = "Answer", field = "ageMonths" },
					points = 2,
					feedback = {
						ID = "Hitung bulan penuh saja; selisih hari yang belum genap sebulan diabaikan.",
						EN = "Count full months only and ignore the days left over.",
					},
				},
				{
					id = "child_bmi",
					text = { ID = "Hitung IMT", EN = "Calculate the BMI" },
					action = { type = "Answer", field = "bmi" },
					points = 2,
				},
				{
					id = "height_for_age",
					text = {
						ID = "Plot TB/U dan sebutkan statusnya",
						EN = "Plot height for age and give the class",
					},
					action = { type = "Answer", field = "heightForAge" },
					points = 2,
					feedback = {
						ID = "TB/U: < −3 SD sangat pendek; −3 s.d. < −2 SD pendek; −2 s.d. +3 SD normal; > +3 SD tinggi.",
						EN = "Below −3 SD severely stunted; −3 to −2 stunted; −2 to +3 normal; above +3 tall.",
					},
				},
				{
					id = "bmi_for_age",
					text = {
						ID = "Plot IMT/U dan sebutkan statusnya",
						EN = "Plot BMI for age and give the class",
					},
					action = { type = "Answer", field = "bmiForAge" },
					points = 2,
					feedback = {
						ID = "IMT/U 0–60 bulan: −2 s.d. +1 SD gizi normal; > +1 s.d. +2 SD berisiko gizi lebih.",
						EN = "At 0–60 months, −2 to +1 SD is normal and +1 to +2 is a risk of overweight.",
					},
				},
			},
		},
		{
			id = "closing",
			title = { ID = "Penutup", EN = "Closing" },
			after = { "consent" },
			steps = {
				"brief_result",
				{
					use = "dress",
					text = {
						ID = "Pemeriksaan selesai, pasien pakai alas kaki/baju lagi",
						EN = "Finish and let the patient get dressed",
					},
					action = { type = "Say", choice = { "exam_done", "dress" } },
					after = {},
				},
				{ use = "wash_end", after = { "brief_result" } },
				"anything_to_add",
				"thanks",
			},
		},
	},
}
