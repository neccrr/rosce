-- Rule from the skills lab: what goes on first comes off last.
return {
	station = "PPE",
	title = { ID = "Alat Pelindung Diri", EN = "PPE" },
	noPatient = true,
	-- Things to wear, laid out on the table.
	items = {
		Apron = { ID = "Apron", EN = "Apron" },
		Headcap = { ID = "Headcap", EN = "Head cap" },
		Mask = { ID = "Masker", EN = "Mask" },
		Goggles = { ID = "Goggles", EN = "Goggles" },
		FaceShield = { ID = "Faceshield", EN = "Face shield" },
		Gloves = { ID = "Handscoon steril", EN = "Sterile gloves" },
	},
	dialogue = {
		{
			id = "ppe_start",
			topic = "opening",
			to = "examiner",
			text = { ID = "Baik, izin memulai, dokter.", EN = "May I begin, doctor?" },
			reply = { ID = "Silakan.", EN = "Go ahead." },
		},
		{
			id = "ppe_jewellery",
			topic = "opening",
			to = "examiner",
			text = {
				ID = "Pertama-tama saya melepaskan segala aksesoris, baik pada tangan dan leher.",
				EN = "First I take off all accessories from my hands and neck.",
			},
			reply = { ID = "(mencatat)", EN = "(takes a note)" },
		},
		{
			id = "ppe_done",
			topic = "closing",
			to = "examiner",
			text = { ID = "Baik, saya sudah selesai, dokter.", EN = "I have finished, doctor." },
			reply = { ID = "Baik, terima kasih.", EN = "Thank you." },
		},
		{
			id = "wash_palms",
			topic = "wash",
			text = {
				ID = "Ratakan sabun dengan mengatupkan dan memutar kedua telapak",
				EN = "Spread the soap, palm to palm in circles",
			},
		},
		{
			id = "wash_backs",
			topic = "wash",
			text = {
				ID = "Punggung tangan kanan dengan telapak kiri, dan sebaliknya",
				EN = "Back of the right hand with the left palm, then swap",
			},
		},
		{
			id = "wash_between",
			topic = "wash",
			text = { ID = "Sela-sela jari", EN = "Between the fingers" },
		},
		{
			id = "wash_knuckles",
			topic = "wash",
			text = { ID = "Belakang jari, posisi saling mengunci", EN = "Backs of the fingers, interlocked" },
		},
		{
			id = "wash_thumbs",
			topic = "wash",
			text = {
				ID = "Ibu jari: genggam dan putar, bergantian",
				EN = "Thumbs: grip and rotate, then swap",
			},
		},
		{
			id = "wash_tips",
			topic = "wash",
			text = {
				ID = "Ujung jari diputar di telapak berlawanan arah jarum jam, bergantian",
				EN = "Fingertips in the palm, anticlockwise, then swap",
			},
		},
	},
	sections = {
		{
			id = "donning",
			title = { ID = "Memasang PPE", EN = "Putting on PPE" },
			steps = {
				{
					id = "start",
					text = { ID = "“Baik, izin memulai, dokter.”", EN = "Ask to begin" },
					action = { type = "Say", choice = "ppe_start" },
				},
				{
					id = "jewellery",
					text = {
						ID = "Lepas semua perhiasan sambil menyebutkannya",
						EN = "Take off all jewellery",
					},
					action = { type = "Say", choice = "ppe_jewellery" },
					feedback = {
						ID = "Aksesoris menyimpan kuman dan dapat merobek handscoon.",
						EN = "Accessories hold germs and can tear gloves.",
					},
				},
				{
					id = "wash_six",
					text = {
						ID = "Cuci tangan 6 langkah WHO, berurutan",
						EN = "WHO six-step handwash, in order",
					},
					action = {
						type = "Say",
						choice = {
							"wash_palms",
							"wash_backs",
							"wash_between",
							"wash_knuckles",
							"wash_thumbs",
							"wash_tips",
						},
					},
					inOrder = true,
					points = 3,
					critical = true,
					after = { "jewellery" },
					hint = {
						ID = "Tekan wastafel, lalu pilih 6 gerakan secara berurutan.",
						EN = "Use the sink, then pick the six moves in order.",
					},
					feedback = {
						ID = "Urutan: telapak, punggung tangan, sela jari, belakang jari, ibu jari, ujung jari.",
						EN = "Order: palms, backs, between fingers, knuckles, thumbs, fingertips.",
					},
				},
				{
					id = "apron_on",
					text = { ID = "Pakai apron", EN = "Put on the apron" },
					action = { type = "Equip", item = "Apron" },
					after = { "wash_six" },
				},
				{
					id = "headcap_on",
					text = { ID = "Pakai headcap", EN = "Put on the head cap" },
					action = { type = "Equip", item = "Headcap" },
					after = { "apron_on" },
				},
				{
					id = "mask_on",
					text = { ID = "Pakai masker", EN = "Put on the mask" },
					action = { type = "Equip", item = "Mask" },
					after = { "headcap_on" },
				},
				{
					id = "goggles_on",
					text = { ID = "Pakai goggles", EN = "Put on the goggles" },
					action = { type = "Equip", item = "Goggles" },
					after = { "mask_on" },
				},
				{
					id = "faceshield_on",
					only = "faceshield",
					text = { ID = "Pakai faceshield (sesuai soal)", EN = "Put on the face shield (if asked)" },
					action = { type = "Equip", item = "FaceShield" },
					after = { "goggles_on" },
				},
				{
					id = "open_gloves",
					text = {
						ID = "Buka kemasan handscoon steril, buang kemasan ke sampah medis",
						EN = "Open the sterile gloves and discard the wrapper as medical waste",
					},
					action = { type = "UseTool", tool = "Hand", target = "GlovePack" },
					after = { "goggles_on" },
					feedback = {
						ID = "Kemasan dibuka sebelum cuci tangan kedua agar tangan tetap bersih.",
						EN = "Open the pack before the second wash, so your hands stay clean.",
					},
				},
				{
					id = "wash_before_gloves",
					text = {
						ID = "Cuci tangan 6 langkah WHO (handrub/handscrub, sesuai soal)",
						EN = "Clean your hands again (hand rub or scrub, as the case requires)",
					},
					action = { type = "UseTool", tool = "$washMethod", target = "OwnHands" },
					points = 2,
					critical = true,
					after = { "open_gloves" },
					hint = {
						ID = "Tangan bersih: handrub (alkohol). Tangan kotor: handscrub (sabun) di wastafel.",
						EN = "Clean hands: alcohol rub. Dirty hands: soap scrub at the sink.",
					},
					feedback = {
						ID = "Tangan bersih memakai handrub (alkohol), tangan kotor memakai handscrub (sabun).",
						EN = "Use alcohol rub for clean hands and a soap scrub for dirty hands.",
					},
				},
				{
					id = "gloves_on",
					text = {
						ID = "Pakai sarung tangan (dalam ketemu dalam, luar ketemu luar)",
						EN = "Put on the gloves (inside to inside, outside to outside)",
					},
					action = { type = "Equip", item = "Gloves" },
					after = { "wash_before_gloves" },
					feedback = {
						ID = "Handscoon dipakai terakhir.",
						EN = "Gloves go on last.",
					},
				},
			},
		},
		{
			id = "doffing",
			title = { ID = "Melepas PPE", EN = "Taking off PPE" },
			steps = {
				{
					id = "gloves_off",
					text = {
						ID = "Lepas sarung tangan (skin to skin, glove to glove), buang ke sampah medis",
						EN = "Take off the gloves (skin to skin, glove to glove) into medical waste",
					},
					action = { type = "Remove", item = "Gloves" },
					after = { "gloves_on" },
					feedback = {
						ID = "Handscoon paling terkontaminasi, jadi dilepas pertama.",
						EN = "Gloves are the most contaminated, so they come off first.",
					},
				},
				{
					id = "rub_after_gloves",
					text = { ID = "Cuci tangan 6 langkah WHO (handrub)", EN = "Clean your hands (hand rub)" },
					action = { type = "UseTool", tool = "HandRub", target = "OwnHands" },
					points = 2,
					critical = true,
					after = { "gloves_off" },
				},
				{
					id = "faceshield_off",
					only = "faceshield",
					text = {
						ID = "Lepas faceshield (sesuai soal)",
						EN = "Take off the face shield (if worn)",
					},
					action = { type = "Remove", item = "FaceShield" },
					after = { "faceshield_on", "rub_after_gloves" },
				},
				{
					id = "goggles_off",
					text = { ID = "Lepas goggles", EN = "Take off the goggles" },
					action = { type = "Remove", item = "Goggles" },
					after = { "rub_after_gloves", "faceshield_off" },
				},
				{
					id = "mask_off",
					text = { ID = "Lepas masker", EN = "Take off the mask" },
					action = { type = "Remove", item = "Mask" },
					after = { "goggles_off" },
				},
				{
					id = "headcap_off",
					text = { ID = "Lepas headcap", EN = "Take off the head cap" },
					action = { type = "Remove", item = "Headcap" },
					after = { "mask_off" },
				},
				{
					id = "apron_off",
					text = { ID = "Lepas apron", EN = "Take off the apron" },
					action = { type = "Remove", item = "Apron" },
					after = { "headcap_off" },
				},
				{
					id = "rub_end",
					text = { ID = "Cuci tangan 6 langkah WHO (handrub)", EN = "Clean your hands (hand rub)" },
					action = { type = "UseTool", tool = "HandRub", target = "OwnHands" },
					points = 2,
					critical = true,
					after = { "rub_after_gloves", "apron_off" },
				},
				{
					id = "done",
					text = {
						ID = "“Baik, saya sudah selesai, dokter.”",
						EN = "Report that you have finished",
					},
					action = { type = "Say", choice = "ppe_done" },
					after = { "apron_off" },
				},
			},
		},
	},
}
