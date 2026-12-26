--!strict
-- Tropical and infectious diseases: five cases.

local CaseTypes = require(script.Parent.Parent.CaseTypes)

local conditions: { CaseTypes.Condition } = {
	{
		id = "dengue",
		department = "Tropical",
		urgent = false,
		name = { ID = "Demam berdarah dengue (DBD)", EN = "Dengue with warning signs" },
		complaints = {
			{ ID = "Demam tinggi dan muntah terus", EN = "High fever and constant vomiting" },
			{ ID = "Demam empat hari, gusi berdarah", EN = "Four days of fever, bleeding gums" },
		},
		ages = { 17, 45 },
		weights = { 45, 78 },
		temperature = { 37.5, 38.4 },
		breaths = { 20, 24 },
		pulse = { 100, 116 },
		oxygen = { 97, 99 },
		pressure = { { 100, 110 }, { 72, 78 } },
		answers = {
			duration = { { ID = "Hari keempat, Dok.", EN = "This is the fourth day." } },
			fever = { { ID = "Mendadak tinggi sejak hari pertama.", EN = "Suddenly high from day one." } },
			pain = {
				{
					ID = "Perut sakit terus, juga di belakang mata.",
					EN = "My belly hurts all the time, and behind my eyes.",
				},
			},
			bleeding = { { ID = "Gusi berdarah saat sikat gigi.", EN = "My gums bleed when I brush." } },
			vomit = { { ID = "Muntah lebih dari tiga kali hari ini.", EN = "More than three times today." } },
			drink = { { ID = "Sedikit, langsung muntah.", EN = "A little, but it comes back up." } },
			contact = { { ID = "Tetangga ada yang kena DBD.", EN = "A neighbour has dengue." } },
		},
		key = { "duration", "pain", "bleeding", "vomit" },
		needs = { "Vitals", "Blood" },
		useful = { "Exam" },
		blood = {
			ID = "NS1 positif. Trombosit 62.000, hematokrit 49% (naik). Malaria negatif.",
			EN = "NS1 positive. Platelets 62,000, haematocrit 49% (rising). Malaria negative.",
		},
		exam = {
			ID = "Petekie di lengan, nyeri tekan perut kanan atas.",
			EN = "Petechiae on the arms, tender right upper belly.",
		},
		diagnosis = "Dengue",
		therapy = "FluidIV",
		lesson = {
			ID = "Nyeri perut, muntah terus, gusi berdarah dan hematokrit naik adalah tanda bahaya. Rawat inap, kristaloid 5-7 mL/kg/jam untuk 1-2 jam pertama, lalu nilai ulang. Hindari aspirin dan ibuprofen.",
			EN = "Belly pain, constant vomiting, bleeding gums and a rising haematocrit are warning signs. Admit, give crystalloid 5-7 mL/kg/hour for the first 1-2 hours, then reassess. Avoid aspirin and ibuprofen.",
		},
	},
	{
		id = "malaria",
		department = "Tropical",
		urgent = false,
		name = { ID = "Malaria", EN = "Malaria" },
		complaints = {
			{ ID = "Demam menggigil hilang timbul", EN = "Fever with chills that comes and goes" },
		},
		ages = { 19, 50 },
		weights = { 48, 80 },
		temperature = { 38.6, 39.8 },
		breaths = { 18, 22 },
		pulse = { 98, 114 },
		oxygen = { 96, 99 },
		answers = {
			duration = { { ID = "Enam hari, hilang timbul.", EN = "Six days, on and off." } },
			fever = {
				{
					ID = "Menggigil, panas, lalu berkeringat banyak.",
					EN = "Chills, then heat, then heavy sweating.",
				},
			},
			pain = { { ID = "Kepala dan otot pegal semua.", EN = "My head and all my muscles ache." } },
			vomit = { { ID = "Mual saja.", EN = "Just nausea." } },
			travel = {
				{ ID = "Baru pulang kerja dari Papua.", EN = "I just came back from work in Papua." },
				{ ID = "Dua minggu lalu dari Sumba.", EN = "I was in Sumba two weeks ago." },
			},
		},
		key = { "duration", "fever", "travel" },
		needs = { "Vitals", "Blood" },
		useful = { "Exam", "Glucose" },
		blood = {
			ID = "Malaria positif: P. vivax. Hb 11,2. NS1 negatif.",
			EN = "Malaria positive: P. vivax. Hb 11.2. NS1 negative.",
		},
		exam = { ID = "Konjungtiva pucat, limpa teraba.", EN = "Pale conjunctivae, spleen can be felt." },
		diagnosis = "Malaria",
		therapy = "Antimalarial",
		lesson = {
			ID = "Demam setelah pulang dari daerah endemis: periksa malaria hari itu juga. DHP sekali sehari 3 hari, ditambah primakuin 14 hari untuk P. vivax, 1 hari untuk P. falciparum. Dosis menurut berat badan.",
			EN = "Fever after a stay in an endemic area: test for malaria the same day. DHP once a day for 3 days, plus primaquine for 14 days in P. vivax or 1 day in P. falciparum, dosed by weight.",
		},
	},
	{
		id = "typhoid",
		department = "Tropical",
		urgent = false,
		name = { ID = "Demam tifoid", EN = "Typhoid fever" },
		complaints = {
			{ ID = "Demam seminggu lebih, naik tiap sore", EN = "Over a week of fever, higher each evening" },
		},
		ages = { 18, 40 },
		weights = { 44, 74 },
		temperature = { 38.7, 39.5 },
		breaths = { 18, 22 },
		pulse = { 78, 90 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Sudah sembilan hari.", EN = "Nine days now." } },
			fever = {
				{
					ID = "Makin hari makin tinggi, terutama malam.",
					EN = "Higher every day, mostly at night.",
				},
			},
			pain = { { ID = "Perut tidak enak, kepala pusing.", EN = "My belly is sore and my head aches." } },
			stool = {
				{ ID = "Sembelit empat hari ini.", EN = "Constipated for four days." },
				{ ID = "Awalnya sembelit, sekarang mencret.", EN = "Constipated first, now loose." },
			},
			travel = {
				{ ID = "Tidak, tapi sering jajan di jalan.", EN = "No, but I often eat street food." },
			},
		},
		key = { "duration", "fever", "stool" },
		needs = { "Vitals", "Blood" },
		useful = { "Exam" },
		blood = {
			ID = "Leukosit 4.100. Kultur darah: Salmonella Typhi. NS1 dan malaria negatif.",
			EN = "White cells 4,100. Blood culture: Salmonella Typhi. NS1 and malaria negative.",
		},
		exam = {
			ID = "Lidah kotor dengan tepi merah, hati sedikit membesar.",
			EN = "Coated tongue with red edges, slightly large liver.",
		},
		diagnosis = "Typhoid",
		therapy = "TyphoidDrug",
		lesson = {
			ID = "Demam yang naik bertahap lebih dari 7 hari dengan nadi relatif lambat mengarah ke tifoid. Pastikan dengan kultur; tes Widal sering menyesatkan. Azitromisin atau sefiksim untuk rawat jalan.",
			EN = "A fever that climbs for over 7 days with a relatively slow pulse suggests typhoid. Confirm with a culture; the Widal test often misleads. Azithromycin or cefixime for outpatients.",
		},
	},
	{
		id = "leptospirosis",
		department = "Tropical",
		urgent = false,
		name = { ID = "Leptospirosis", EN = "Leptospirosis" },
		complaints = {
			{ ID = "Demam dan betis sangat nyeri", EN = "Fever and very sore calves" },
		},
		ages = { 20, 58 },
		weights = { 48, 80 },
		temperature = { 38.4, 39.4 },
		breaths = { 18, 22 },
		pulse = { 94, 108 },
		oxygen = { 96, 99 },
		answers = {
			duration = { { ID = "Lima hari, mendadak.", EN = "Five days. It came suddenly." } },
			fever = { { ID = "Tinggi dan menggigil.", EN = "High, with chills." } },
			pain = {
				{
					ID = "Betis nyeri sekali, ditekan sedikit saja sakit.",
					EN = "My calves. Even a light touch hurts.",
				},
			},
			flood = {
				{
					ID = "Minggu lalu bersih-bersih rumah setelah banjir.",
					EN = "I cleaned the house after a flood last week.",
				},
				{ ID = "Saya kerja di sawah, banyak tikus.", EN = "I work in rice fields full of rats." },
			},
		},
		key = { "fever", "pain", "flood" },
		needs = { "Vitals", "Blood" },
		useful = { "Exam" },
		blood = {
			ID = "IgM Leptospira positif. Leukosit 13.900, kreatinin 1,2. NS1 dan malaria negatif.",
			EN = "Leptospira IgM positive. White cells 13,900, creatinine 1.2. NS1 and malaria negative.",
		},
		exam = {
			ID = "Mata merah tanpa kotoran, nyeri tekan betis, tidak kuning.",
			EN = "Red eyes without discharge, tender calves, no jaundice.",
		},
		diagnosis = "Leptospirosis",
		therapy = "Doxycycline",
		lesson = {
			ID = "Demam, nyeri betis, mata merah dan kontak banjir atau tikus: pikirkan leptospirosis. Bentuk ringan diberi doksisiklin 7 hari. Kuning, kencing sedikit atau sesak berarti berat dan harus dirujuk.",
			EN = "Fever, sore calves, red eyes and contact with floods or rats: think of leptospirosis. The mild form gets doxycycline for 7 days. Jaundice, little urine or breathlessness mean severe disease and referral.",
		},
	},
	{
		id = "gastroenteritis",
		department = "Tropical",
		urgent = false,
		name = {
			ID = "Gastroenteritis akut dengan dehidrasi",
			EN = "Gastroenteritis with dehydration",
		},
		child = true,
		complaints = { { ID = "Anak mencret dan muntah", EN = "A child with diarrhoea and vomiting" } },
		ages = { 2, 4 },
		temperature = { 37.2, 38 },
		breaths = { 24, 30 },
		pulse = { 112, 130 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Dua hari ini.", EN = "For two days." } },
			vomit = { { ID = "Muntah tiga kali sejak pagi.", EN = "Three times since this morning." } },
			stool = {
				{ ID = "Cair, delapan kali, tidak ada darah.", EN = "Watery, eight times, no blood." },
			},
			drink = {
				{
					ID = "Haus sekali, minta minum terus. Kencingnya sedikit.",
					EN = "Very thirsty, always asking for water. Little urine.",
				},
			},
		},
		key = { "vomit", "stool", "drink" },
		needs = { "Vitals", "Exam" },
		useful = { "Glucose", "Blood" },
		exam = {
			ID = "Rewel, mata cekung, cubitan kulit perut kembali lambat.",
			EN = "Irritable, sunken eyes, skin pinch goes back slowly.",
		},
		diagnosis = "Gastroenteritis",
		therapy = "Rehydration",
		lesson = {
			ID = "Rewel, mata cekung, haus dan turgor lambat adalah dehidrasi ringan-sedang. Beri oralit 75 mL/kg dalam 3-4 jam, nilai ulang, dan zink 10 hari.",
			EN = "Irritability, sunken eyes, thirst and a slow skin pinch mean some dehydration. Give oral rehydration 75 mL/kg over 3-4 hours, reassess, and zinc for 10 days.",
		},
	},
}

return conditions
