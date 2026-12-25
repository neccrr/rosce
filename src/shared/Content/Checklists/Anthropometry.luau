-- PLACEHOLDER CONTENT: replace with your faculty's checklist. See README.md.
return {
	station = "Anthropometry",
	title = { ID = "Antropometri", EN = "Anthropometry" },
	timeLimit = nil, -- seconds; nil uses the default in Config.luau

	tools = {
		{
			id = "Sanitizer",
			name = { ID = "Cuci tangan", EN = "Hand rub" },
			action = "UseTool",
			instant = true,
			targets = { "OwnHands" },
		},
		{
			id = "Hands",
			name = { ID = "Palpasi", EN = "Palpate" },
			action = "Examine",
			technique = "Palpate",
			targets = { "LowestRib", "IliacCrest", "Navel" },
		},
		{
			id = "Scale",
			name = { ID = "Timbangan", EN = "Scale" },
			action = "UseTool",
			targets = { "ZeroKnob", "ScalePlatform" },
		},
		{
			id = "Stadiometer",
			name = { ID = "Stadiometer", EN = "Stadiometer" },
			action = "UseTool",
			targets = { "HeadBar" },
		},
		{
			id = "TapeMeasure",
			name = { ID = "Pita ukur", EN = "Tape measure" },
			action = "UseTool",
			targets = {
				"LowestRib",
				"WaistMidpoint",
				"Navel",
				"IliacCrest",
				"HipWidest",
				"UpperThigh",
				"ArmNearShoulder",
				"ArmMidpoint",
				"ArmNearElbow",
			},
		},
	},

	-- What the player can say. Lines that no step uses are distractors.
	-- {name} and {age} in a reply are filled in from the case.
	dialogue = {
		{
			id = "greet",
			text = {
				ID = "Selamat pagi. Perkenalkan, saya mahasiswa kedokteran yang akan memeriksa Anda.",
				EN = "Good morning. I am a medical student and I will be examining you.",
			},
			reply = { ID = "Selamat pagi, Dok.", EN = "Good morning." },
		},
		{
			id = "identity",
			text = {
				ID = "Boleh sebutkan nama lengkap dan usia Anda?",
				EN = "Could you tell me your full name and age?",
			},
			reply = { ID = "Nama saya {name}, usia {age} tahun.", EN = "My name is {name}. I am {age}." },
		},
		{
			id = "start_now",
			text = { ID = "Langsung kita mulai saja, ya.", EN = "Let's just get started." },
			reply = { ID = "Eh, mau diperiksa apa, Dok?", EN = "Oh. What are you going to do?" },
		},
		{
			id = "consent",
			text = {
				ID = "Saya akan mengukur berat, tinggi, lingkar perut, panggul, dan lengan atas. Apakah Anda bersedia?",
				EN = "I will measure your weight, height, waist, hips and upper arm. Is that all right with you?",
			},
			reply = { ID = "Ya, saya bersedia.", EN = "Yes, that is fine." },
		},
		{
			id = "remove_shoes",
			text = {
				ID = "Tolong lepaskan alas kaki, jaket, dan isi saku Anda.",
				EN = "Please take off your shoes and jacket, and empty your pockets.",
			},
			reply = { ID = "Baik, sudah saya lepas.", EN = "All right, done." },
		},
		{
			id = "stand_straight",
			text = {
				ID = "Berdiri tegak membelakangi tiang, tumit rapat, pandangan lurus ke depan.",
				EN = "Stand straight with your back to the pole, heels together, looking straight ahead.",
			},
			reply = { ID = "Seperti ini, Dok?", EN = "Like this?" },
		},
		{
			id = "hold_breath_in",
			text = {
				ID = "Tarik napas dalam dan tahan selama saya mengukur perut.",
				EN = "Take a deep breath in and hold it while I measure your waist.",
			},
			reply = { ID = "(menahan napas)", EN = "(holds breath)" },
		},
		{
			id = "breathe_out",
			text = {
				ID = "Bernapas biasa saja. Saya mengukur di akhir embusan napas.",
				EN = "Just breathe normally. I will measure at the end of a breath out.",
			},
			reply = { ID = "Baik.", EN = "All right." },
		},
		{
			id = "close",
			text = {
				ID = "Pemeriksaan selesai. Ini hasilnya, apakah ada pertanyaan? Terima kasih.",
				EN = "We are finished. These are your results. Do you have any questions? Thank you.",
			},
			reply = { ID = "Tidak ada. Terima kasih, Dok.", EN = "No questions. Thank you." },
		},
	},

	steps = {
		{
			id = "greet",
			text = { ID = "Memberi salam dan memperkenalkan diri", EN = "Greet and introduce yourself" },
			action = { type = "Say", choice = "greet" },
			points = 1,
			hint = { ID = "Mulai dari tab Bicara.", EN = "Start in the Talk tab." },
			feedback = {
				ID = "Salam dan perkenalan membangun rasa percaya pasien.",
				EN = "A greeting and introduction build the patient's trust.",
			},
		},
		{
			id = "identity",
			text = { ID = "Memastikan identitas pasien", EN = "Check the patient's identity" },
			action = { type = "Say", choice = "identity" },
			points = 2,
			critical = true,
			hint = { ID = "Tanyakan nama lengkap dan usia.", EN = "Ask for the full name and age." },
			feedback = {
				ID = "Selalu cocokkan minimal dua identitas sebelum tindakan.",
				EN = "Always confirm at least two identifiers before you do anything.",
			},
		},
		{
			id = "consent",
			text = {
				ID = "Menjelaskan prosedur dan meminta persetujuan",
				EN = "Explain the procedure and obtain consent",
			},
			action = { type = "Say", choice = "consent" },
			points = 2,
			critical = true,
			after = { "identity" },
			hint = {
				ID = "Jelaskan apa yang akan diukur, lalu minta izin.",
				EN = "Say what you will measure, then ask permission.",
			},
			feedback = {
				ID = "Pasien harus paham dan setuju sebelum diperiksa.",
				EN = "The patient must understand and agree before the examination.",
			},
		},
		{
			id = "hand_hygiene",
			text = { ID = "Mencuci tangan sebelum kontak", EN = "Clean your hands before contact" },
			action = { type = "UseTool", tool = "Sanitizer", target = "OwnHands" },
			points = 2,
			critical = true,
			hint = { ID = "Pilih Cuci tangan di baris alat.", EN = "Pick Hand rub in the tool bar." },
			feedback = {
				ID = "Cuci tangan sebelum menyentuh pasien mencegah penularan infeksi.",
				EN = "Hand hygiene before touching the patient prevents infection.",
			},
		},
		{
			id = "remove_shoes",
			text = {
				ID = "Meminta pasien melepas alas kaki dan benda berat",
				EN = "Ask the patient to remove shoes and heavy items",
			},
			action = { type = "Say", choice = "remove_shoes" },
			points = 1,
			after = { "consent" },
			hint = {
				ID = "Benda apa yang membuat hasil timbangan terlalu besar?",
				EN = "What would make the weight read too high?",
			},
			feedback = {
				ID = "Alas kaki dan jaket menambah berat dan tinggi yang terukur.",
				EN = "Shoes and jackets add to the measured weight and height.",
			},
		},
		{
			id = "calibrate_scale",
			text = { ID = "Mengalibrasi timbangan ke angka nol", EN = "Calibrate the scale to zero" },
			action = { type = "UseTool", tool = "Scale", target = "ZeroKnob" },
			points = 2,
			hint = {
				ID = "Pilih Timbangan, lalu klik kenop di bagian depannya.",
				EN = "Pick Scale, then click the knob on its front.",
			},
			feedback = {
				ID = "Timbangan yang tidak menunjuk nol membuat semua hasil bergeser.",
				EN = "A scale that is not at zero shifts every reading.",
			},
		},
		{
			id = "weigh",
			text = { ID = "Menimbang berat badan (3 kali)", EN = "Weigh the patient (3 times)" },
			action = { type = "UseTool", tool = "Scale", target = "ScalePlatform" },
			points = 3,
			times = 3,
			after = { "consent", "remove_shoes", "calibrate_scale" },
			hint = {
				ID = "Dengan Timbangan, klik papan injaknya. Ulangi 3 kali.",
				EN = "With the Scale, click its platform. Repeat 3 times.",
			},
			feedback = {
				ID = "Ulangi 3 kali dan ambil rata-ratanya untuk mengurangi galat.",
				EN = "Repeat 3 times and average to reduce error.",
			},
		},
		{
			id = "stand_straight",
			text = {
				ID = "Mengatur posisi berdiri untuk tinggi badan",
				EN = "Position the patient for the height measurement",
			},
			action = { type = "Say", choice = "stand_straight" },
			points = 1,
			after = { "consent" },
			hint = {
				ID = "Atur posisi tumit, punggung, dan pandangan pasien.",
				EN = "Think about heels, back and gaze.",
			},
			feedback = {
				ID = "Tumit rapat, punggung lurus, dan pandangan ke depan membuat tinggi akurat.",
				EN = "Heels together, straight back and level gaze give an accurate height.",
			},
		},
		{
			id = "height",
			text = { ID = "Mengukur tinggi badan (3 kali)", EN = "Measure the height (3 times)" },
			action = { type = "UseTool", tool = "Stadiometer", target = "HeadBar" },
			points = 3,
			times = 3,
			after = { "consent", "hand_hygiene", "remove_shoes", "stand_straight" },
			hint = {
				ID = "Pilih Stadiometer, lalu klik papan geser di atas kepala.",
				EN = "Pick Stadiometer, then click the sliding bar at the top.",
			},
			feedback = {
				ID = "Turunkan papan sampai menyentuh puncak kepala, ulangi 3 kali.",
				EN = "Lower the bar to touch the top of the head, and repeat 3 times.",
			},
		},
		{
			id = "find_rib",
			text = { ID = "Meraba tepi bawah iga terakhir", EN = "Palpate the lower edge of the last rib" },
			action = { type = "Examine", technique = "Palpate", tool = "Hands", target = "LowestRib" },
			points = 1,
			after = { "consent", "hand_hygiene" },
			hint = {
				ID = "Pilih Palpasi dan tampilan Dekat, lalu klik tepi bawah iga di sisi tubuh.",
				EN = "Pick Palpate and the Close-up view, then click the lower rib edge at the side.",
			},
			feedback = {
				ID = "Iga terakhir adalah batas atas untuk menentukan titik tengah pinggang.",
				EN = "The last rib is the upper landmark for the waist midpoint.",
			},
		},
		{
			id = "find_iliac_crest",
			text = { ID = "Meraba krista iliaka", EN = "Palpate the iliac crest" },
			action = { type = "Examine", technique = "Palpate", tool = "Hands", target = "IliacCrest" },
			points = 1,
			after = { "consent", "hand_hygiene" },
			hint = {
				ID = "Dengan Palpasi, klik puncak tulang panggul di sisi tubuh.",
				EN = "With Palpate, click the top of the hip bone at the side.",
			},
			feedback = {
				ID = "Krista iliaka adalah batas bawah untuk menentukan titik tengah pinggang.",
				EN = "The iliac crest is the lower landmark for the waist midpoint.",
			},
		},
		{
			id = "breathe_out",
			text = {
				ID = "Meminta pasien bernapas biasa saat lingkar perut diukur",
				EN = "Ask the patient to breathe normally for the waist measurement",
			},
			action = { type = "Say", choice = "breathe_out" },
			points = 1,
			after = { "consent" },
			hint = {
				ID = "Kapan ukuran perut paling tepat dibaca saat bernapas?",
				EN = "At which point of breathing should you read the waist?",
			},
			feedback = {
				ID = "Lingkar perut dibaca pada akhir ekspirasi normal.",
				EN = "Read the waist at the end of a normal breath out.",
			},
		},
		{
			id = "waist",
			text = {
				ID = "Mengukur lingkar perut di titik tengah iga terakhir dan krista iliaka (3 kali)",
				EN = "Measure the waist midway between last rib and iliac crest (3 times)",
			},
			action = { type = "UseTool", tool = "TapeMeasure", target = "WaistMidpoint" },
			points = 3,
			times = 3,
			after = { "consent", "hand_hygiene", "find_rib", "find_iliac_crest", "breathe_out" },
			hint = {
				ID = "Pilih Pita ukur, lalu klik titik di tengah kedua patokan tadi. Ulangi 3 kali.",
				EN = "Pick Tape measure, then click halfway between the two landmarks. Repeat 3 times.",
			},
			feedback = {
				ID = "Ukur di titik tengah antara iga terakhir dan krista iliaka, bukan di pusar.",
				EN = "Measure midway between the last rib and the iliac crest, not at the navel.",
			},
		},
		{
			id = "hip",
			text = {
				ID = "Mengukur lingkar panggul di bagian terlebar (3 kali)",
				EN = "Measure the hips at their widest part (3 times)",
			},
			action = { type = "UseTool", tool = "TapeMeasure", target = "HipWidest" },
			points = 3,
			times = 3,
			after = { "consent", "hand_hygiene" },
			hint = {
				ID = "Dengan Pita ukur, klik bagian panggul yang paling lebar. Ulangi 3 kali.",
				EN = "With the Tape measure, click the widest part of the hips. Repeat 3 times.",
			},
			feedback = {
				ID = "Lingkar panggul diukur di bagian bokong yang paling lebar.",
				EN = "Measure the hips around the widest part of the buttocks.",
			},
		},
		{
			id = "arm",
			text = {
				ID = "Mengukur lingkar lengan atas di titik tengah (3 kali)",
				EN = "Measure the upper arm at its midpoint (3 times)",
			},
			action = { type = "UseTool", tool = "TapeMeasure", target = "ArmMidpoint" },
			points = 3,
			times = 3,
			after = { "consent", "hand_hygiene" },
			hint = {
				ID = "Dengan Pita ukur, klik titik tengah antara bahu dan siku. Ulangi 3 kali.",
				EN = "With the Tape measure, click halfway between shoulder and elbow. Repeat 3 times.",
			},
			feedback = {
				ID = "Gunakan titik tengah antara akromion dan olekranon.",
				EN = "Use the midpoint between the acromion and the olecranon.",
			},
		},
		{
			id = "avg_weight",
			text = { ID = "Rata-rata berat badan", EN = "Average weight" },
			action = { type = "Answer", field = "avgWeight" },
			points = 1,
			hint = {
				ID = "Lihat tab Hasil ukur, hitung rata-ratanya, lalu isi Lembar kerja.",
				EN = "Average the values in the Readings tab, then fill in the Worksheet.",
			},
			feedback = { ID = "Jumlahkan 3 hasil, lalu bagi 3.", EN = "Add the 3 readings and divide by 3." },
		},
		{
			id = "avg_height",
			text = { ID = "Rata-rata tinggi badan", EN = "Average height" },
			action = { type = "Answer", field = "avgHeight" },
			points = 1,
			feedback = { ID = "Jumlahkan 3 hasil, lalu bagi 3.", EN = "Add the 3 readings and divide by 3." },
		},
		{
			id = "avg_waist",
			text = { ID = "Rata-rata lingkar perut", EN = "Average waist" },
			action = { type = "Answer", field = "avgWaist" },
			points = 1,
			feedback = { ID = "Jumlahkan 3 hasil, lalu bagi 3.", EN = "Add the 3 readings and divide by 3." },
		},
		{
			id = "avg_hip",
			text = { ID = "Rata-rata lingkar panggul", EN = "Average hips" },
			action = { type = "Answer", field = "avgHip" },
			points = 1,
			feedback = { ID = "Jumlahkan 3 hasil, lalu bagi 3.", EN = "Add the 3 readings and divide by 3." },
		},
		{
			id = "avg_arm",
			text = { ID = "Rata-rata lingkar lengan atas", EN = "Average upper arm" },
			action = { type = "Answer", field = "avgArm" },
			points = 1,
			feedback = { ID = "Jumlahkan 3 hasil, lalu bagi 3.", EN = "Add the 3 readings and divide by 3." },
		},
		{
			id = "bmi",
			text = { ID = "Indeks massa tubuh (IMT)", EN = "Body mass index (BMI)" },
			action = { type = "Answer", field = "bmi" },
			points = 2,
			hint = {
				ID = "Berat (kg) dibagi kuadrat tinggi (meter, bukan cm).",
				EN = "Weight (kg) divided by height squared (metres, not cm).",
			},
			feedback = {
				ID = "IMT = berat (kg) / tinggi (m) x tinggi (m).",
				EN = "BMI = weight (kg) / (height (m) x height (m)).",
			},
		},
		{
			id = "bmi_class",
			text = { ID = "Klasifikasi IMT Asia-Pasifik", EN = "Asia-Pacific BMI class" },
			action = { type = "Answer", field = "bmiClass" },
			points = 2,
			hint = {
				ID = "Pada tabel Asia-Pasifik, berat badan lebih dimulai dari 23.",
				EN = "In the Asia-Pacific table, overweight starts at 23.",
			},
			feedback = {
				ID = "Asia-Pasifik: <18,5 kurang; 18,5-22,9 normal; 23-24,9 lebih; 25-29,9 obesitas I; >=30 obesitas II.",
				EN = "Asia-Pacific: <18.5 under; 18.5-22.9 normal; 23-24.9 over; 25-29.9 obese I; >=30 obese II.",
			},
		},
		{
			id = "whr",
			text = { ID = "Rasio lingkar perut-panggul", EN = "Waist-to-hip ratio" },
			action = { type = "Answer", field = "whr" },
			points = 2,
			hint = {
				ID = "Lingkar perut dibagi lingkar panggul, dua angka desimal.",
				EN = "Waist divided by hips, to two decimals.",
			},
			feedback = { ID = "Rasio = lingkar perut / lingkar panggul.", EN = "Ratio = waist / hips." },
		},
		{
			id = "whr_risk",
			text = {
				ID = "Risiko metabolik menurut rasio",
				EN = "Metabolic risk from the ratio",
			},
			action = { type = "Answer", field = "whrRisk" },
			points = 1,
			hint = {
				ID = "Batasnya 0,90 untuk laki-laki dan 0,85 untuk perempuan.",
				EN = "The cut-off is 0.90 for men and 0.85 for women.",
			},
			feedback = {
				ID = "Risiko meningkat bila rasio >=0,90 (laki-laki) atau >=0,85 (perempuan).",
				EN = "Risk is raised at >=0.90 for men and >=0.85 for women.",
			},
		},
		{
			id = "close",
			text = {
				ID = "Menyampaikan hasil dan menutup pemeriksaan",
				EN = "Share the results and close the examination",
			},
			action = { type = "Say", choice = "close" },
			points = 1,
			after = { "weigh", "height", "waist", "hip", "arm" },
			hint = {
				ID = "Tutup setelah semua pengukuran selesai.",
				EN = "Close once every measurement is done.",
			},
			feedback = {
				ID = "Sampaikan hasil dan beri kesempatan bertanya.",
				EN = "Share the results and invite questions.",
			},
		},
		{
			id = "hand_hygiene_end",
			text = { ID = "Mencuci tangan setelah kontak", EN = "Clean your hands after contact" },
			action = { type = "UseTool", tool = "Sanitizer", target = "OwnHands" },
			points = 2,
			critical = true,
			after = { "hand_hygiene", "weigh", "height", "waist", "hip", "arm" },
			hint = {
				ID = "Cuci tangan lagi setelah selesai.",
				EN = "Clean your hands again when you finish.",
			},
			feedback = {
				ID = "Cuci tangan setelah menyentuh pasien melindungi Anda dan pasien berikutnya.",
				EN = "Hand hygiene after contact protects you and the next patient.",
			},
		},
	},
}
