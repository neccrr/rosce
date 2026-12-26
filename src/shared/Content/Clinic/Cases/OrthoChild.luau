--!strict
-- Orthopaedics and children: four cases. The ankle injury comes in two versions, so
-- the doctor has to tell a fracture from a sprain.

local CaseTypes = require(script.Parent.Parent.CaseTypes)

local ANKLE = { ID = "Pergelangan kaki bengkak setelah jatuh", EN = "Swollen ankle after a fall" }

local conditions: { CaseTypes.Condition } = {
	{
		id = "knee_osteoarthritis",
		department = "OrthoChild",
		urgent = false,
		name = { ID = "Osteoartritis lutut", EN = "Knee osteoarthritis" },
		complaints = {
			{ ID = "Lutut nyeri saat naik tangga", EN = "Knee pain on the stairs" },
		},
		ages = { 52, 74 },
		weights = { 62, 92 },
		temperature = { 36.3, 36.9 },
		breaths = { 14, 18 },
		pulse = { 70, 86 },
		oxygen = { 96, 99 },
		pressure = { { 122, 138 }, { 76, 86 } },
		answers = {
			duration = {
				{ ID = "Setahun ini, pelan-pelan makin berat.", EN = "A year, slowly getting worse." },
			},
			pain = {
				{ ID = "Di lutut kanan, hilang kalau istirahat.", EN = "In my right knee. Rest helps." },
			},
			walk = {
				{
					ID = "Bisa, tapi sakit di tangga dan jongkok.",
					EN = "Yes, but stairs and squatting hurt.",
				},
			},
			stiff = { { ID = "Sebentar, sepuluh menit saja.", EN = "Only for about ten minutes." } },
		},
		key = { "duration", "walk", "stiff" },
		needs = { "Exam" },
		useful = { "Vitals", "Xray" },
		film = "knee",
		filmText = {
			ID = "Celah sendi medial menyempit, ada osteofit.",
			EN = "Narrow inner joint space, with osteophytes.",
		},
		exam = {
			ID = "Krepitus, tepi tulang membesar. Tidak merah atau panas.",
			EN = "Crepitus and bony edges. Not red or warm.",
		},
		diagnosis = "Osteoarthritis",
		therapy = "KneeCare",
		lesson = {
			ID = "Usia di atas 45, nyeri saat dipakai dan kaku pagi di bawah 30 menit cukup untuk diagnosis; foto tidak wajib. Terapi utama latihan, menjaga berat badan dan NSAID oles.",
			EN = "Age over 45, pain with use and morning stiffness under 30 minutes are enough for the diagnosis; an X-ray is optional. Exercise, weight care and a topical NSAID come first.",
		},
	},
	{
		id = "ankle_fracture",
		department = "OrthoChild",
		urgent = false,
		share = 0.5,
		name = { ID = "Fraktur pergelangan kaki", EN = "Ankle fracture" },
		complaints = { ANKLE },
		ages = { 18, 54 },
		weights = { 48, 88 },
		temperature = { 36.4, 37 },
		breaths = { 16, 20 },
		pulse = { 88, 102 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Dua jam yang lalu.", EN = "Two hours ago." } },
			pain = {
				{
					ID = "Di tulang mata kaki luar, sakit sekali.",
					EN = "On the outer ankle bone. It is bad.",
				},
			},
			injury = {
				{
					ID = "Terpeleset di tangga, terdengar bunyi krek.",
					EN = "I slipped on stairs and heard a crack.",
				},
			},
			walk = {
				{ ID = "Tidak bisa, satu langkah pun tidak.", EN = "No, not a single step." },
			},
		},
		key = { "pain", "injury", "walk" },
		needs = { "Exam", "Xray" },
		useful = { "Vitals" },
		film = "ankle_broken",
		filmText = {
			ID = "Garis fraktur di maleolus lateral.",
			EN = "A fracture line through the outer malleolus.",
		},
		exam = {
			ID = "Nyeri tekan TULANG di maleolus lateral. Nadi dan rasa di kaki baik.",
			EN = "BONE tenderness on the outer malleolus. Good pulse and feeling in the foot.",
		},
		diagnosis = "Fracture",
		therapy = "Splint",
		lesson = {
			ID = "Aturan Ottawa: nyeri tekan tulang maleolus, atau tidak sanggup empat langkah, perlu foto. Fraktur dibidai, nadi dan rasa diperiksa, lalu dirujuk.",
			EN = "Ottawa rule: bone tenderness at a malleolus, or not managing four steps, needs an X-ray. Splint a fracture, check pulse and feeling, then refer.",
		},
	},
	{
		id = "ankle_sprain",
		department = "OrthoChild",
		urgent = false,
		share = 0.5,
		name = { ID = "Sprain pergelangan kaki", EN = "Ankle sprain" },
		complaints = { ANKLE },
		ages = { 18, 54 },
		weights = { 48, 88 },
		temperature = { 36.4, 37 },
		breaths = { 14, 18 },
		pulse = { 74, 90 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Tadi pagi.", EN = "This morning." } },
			pain = {
				{
					ID = "Di depan mata kaki, bukan di tulangnya.",
					EN = "In front of the ankle bone, not on it.",
				},
			},
			injury = {
				{ ID = "Terkilir ke dalam waktu main futsal.", EN = "It rolled inwards playing futsal." },
			},
			walk = {
				{ ID = "Bisa, pincang. Tadi jalan ke sini.", EN = "Yes, with a limp. I walked here." },
			},
		},
		key = { "pain", "injury", "walk" },
		needs = { "Exam" },
		useful = { "Vitals" },
		film = "ankle",
		filmText = { ID = "Tidak ada garis fraktur.", EN = "No fracture line." },
		exam = {
			ID = "Nyeri tekan ligamen depan. Tulang maleolus tidak nyeri, bisa empat langkah.",
			EN = "Tender front ligament. The malleoli are not tender, and four steps are possible.",
		},
		diagnosis = "Sprain",
		therapy = "RestIce",
		lesson = {
			ID = "Aturan Ottawa negatif: tidak ada nyeri tulang dan bisa empat langkah, jadi foto tidak perlu. Istirahat, es, balut, tinggikan, lalu gerak bertahap.",
			EN = "The Ottawa rule is negative: no bone tenderness and four steps are possible, so skip the X-ray. Rest, ice, compress, elevate, then move step by step.",
		},
	},
	{
		id = "stunting",
		department = "OrthoChild",
		urgent = false,
		name = { ID = "Stunting / gizi anak", EN = "Stunting" },
		child = true,
		complaints = { { ID = "Anak tampak pendek untuk umurnya", EN = "A child short for their age" } },
		ages = { 2, 3 },
		weights = { 8, 10 },
		temperature = { 36.4, 37 },
		breaths = { 22, 28 },
		pulse = { 96, 112 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Sejak lahir sampai sekarang kecil.", EN = "Small ever since birth." } },
			growth = {
				{
					ID = "Di posyandu garisnya datar enam bulan ini.",
					EN = "The clinic's growth line has been flat for six months.",
				},
			},
			food = {
				{
					ID = "Bubur dan kuah saja, jarang telur atau ikan.",
					EN = "Mostly porridge. Rarely egg or fish.",
				},
				{
					ID = "Nasi dan kecap. Susah makan lauk.",
					EN = "Rice and soy sauce. Refuses anything else.",
				},
			},
			contact = { { ID = "Tidak ada yang batuk lama.", EN = "No one has a long cough." } },
		},
		key = { "growth", "food", "contact" },
		needs = { "Vitals", "Exam" },
		useful = { "Blood" },
		blood = { ID = "Hb 10,1 (anemia ringan).", EN = "Hb 10.1 (mild anaemia)." },
		exam = {
			ID = "Tinggi menurut umur -2,6 SD, kurang dari -2 SD. Tidak ada bengkak.",
			EN = "Height for age -2.6 SD, which is below -2 SD. No swelling.",
		},
		diagnosis = "Stunting",
		therapy = "Nutrition",
		lesson = {
			ID = "Tinggi menurut umur di bawah -2 SD adalah stunting. Perbaiki makan dengan protein hewani seperti telur, skrining TB, lengkapi imunisasi, dan rujuk ke dokter anak.",
			EN = "Height for age below -2 SD is stunting. Improve meals with animal protein such as eggs, screen for TB, complete vaccines, and refer to a paediatrician.",
		},
	},
	{
		id = "febrile_seizure",
		department = "OrthoChild",
		urgent = false,
		name = { ID = "Kejang demam sederhana", EN = "Simple febrile seizure" },
		child = true,
		complaints = { { ID = "Anak demam, tadi kejang", EN = "A feverish child who had a fit" } },
		ages = { 1, 4 },
		temperature = { 38.7, 39.6 },
		breaths = { 24, 32 },
		pulse = { 118, 138 },
		oxygen = { 96, 99 },
		answers = {
			duration = { { ID = "Demam sejak tadi malam.", EN = "The fever began last night." } },
			fever = { { ID = "Tinggi, 39 lebih di rumah.", EN = "High, over 39 at home." } },
			seizure = {
				{
					ID = "Seluruh badan, dua menit, cuma sekali. Lalu menangis.",
					EN = "The whole body, two minutes, only once. Then crying.",
				},
			},
			growth = { { ID = "Normal, sudah sesuai umurnya.", EN = "Normal for the age." } },
			contact = { { ID = "Kakaknya batuk pilek.", EN = "The older sibling has a cold." } },
		},
		key = { "fever", "seizure", "growth" },
		needs = { "Vitals", "Exam" },
		useful = { "Glucose", "Blood" },
		exam = {
			ID = "Sadar penuh, tidak ada kaku kuduk, tenggorok merah.",
			EN = "Fully awake, no neck stiffness, red throat.",
		},
		diagnosis = "FebrileSeizure",
		therapy = "Antipyretic",
		lesson = {
			ID = "Kejang umum di bawah 15 menit, sekali dalam 24 jam, dan anak sadar kembali: kejang demam sederhana. Parasetamol 10-15 mg/kg per dosis untuk kenyamanan; tidak mencegah kejang ulang. Ajari orang tua pertolongan pertama.",
			EN = "A whole-body fit under 15 minutes, once in 24 hours, with full recovery is a simple febrile seizure. Paracetamol 10-15 mg/kg per dose is for comfort; it does not prevent another. Teach the parents first aid.",
		},
	},
}

return conditions
