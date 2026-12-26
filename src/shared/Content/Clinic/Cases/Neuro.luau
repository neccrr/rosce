--!strict
-- Neurology: four cases.

local CaseTypes = require(script.Parent.Parent.CaseTypes)

local conditions: { CaseTypes.Condition } = {
	{
		id = "stroke",
		department = "Neuro",
		urgent = true,
		name = { ID = "Stroke iskemik akut", EN = "Acute ischaemic stroke" },
		complaints = {
			{ ID = "Mendadak wajah mencong, bicara pelo", EN = "Sudden droopy face, slurred speech" },
		},
		ages = { 54, 78 },
		weights = { 50, 84 },
		temperature = { 36.4, 37.1 },
		breaths = { 16, 20 },
		pulse = { 78, 96 },
		oxygen = { 95, 98 },
		pressure = { { 160, 180 }, { 90, 104 } },
		answers = {
			onset = {
				{ ID = "Satu jam lalu, mendadak saat sarapan.", EN = "An hour ago, suddenly at breakfast." },
				{ ID = "Baru satu setengah jam, tiba-tiba.", EN = "An hour and a half ago, all at once." },
			},
			pain = { { ID = "Tidak sakit.", EN = "It does not hurt." } },
			weakness = {
				{
					ID = "Tangan... kanan... tidak bisa... angkat.",
					EN = "My right... arm... will not... lift.",
				},
			},
			medicine = {
				{ ID = "Obat tensi. Bukan pengencer darah.", EN = "For blood pressure. No blood thinners." },
			},
			illness = { { ID = "Darah tinggi.", EN = "High blood pressure." } },
		},
		key = { "onset", "weakness", "medicine" },
		needs = { "Vitals", "Glucose", "Exam" },
		useful = { "Blood", "Ecg" },
		scan = "head",
		exam = {
			ID = "FAST positif: wajah dan lengan kanan lemah, bicara pelo. CT: tidak ada perdarahan.",
			EN = "FAST positive: weak right face and arm, slurred speech. CT: no bleeding.",
		},
		diagnosis = "Stroke",
		therapy = "Stabilise",
		steps = { "Monitor", "CodeStroke", "Fasting" },
		lesson = {
			ID = "Catat jam mulai: trombolisis hanya sampai 4,5 jam. Cukup GDS dan CT tanpa kontras sebelum memutuskan. Jangan beri aspirin dulu, dan jangan menurunkan tensi bila masih di bawah 185/110.",
			EN = "Note the start time: thrombolysis is possible only up to 4.5 hours. Glucose and a plain CT are enough to decide. No aspirin yet, and do not lower a pressure below 185/110.",
		},
	},
	{
		id = "bppv",
		department = "Neuro",
		urgent = false,
		name = { ID = "Vertigo posisional (BPPV)", EN = "Positional vertigo (BPPV)" },
		complaints = {
			{ ID = "Pusing berputar saat bangun tidur", EN = "Spinning when getting out of bed" },
		},
		ages = { 40, 70 },
		weights = { 46, 80 },
		temperature = { 36.3, 36.9 },
		breaths = { 14, 18 },
		pulse = { 72, 88 },
		oxygen = { 97, 99 },
		answers = {
			onset = {
				{ ID = "Empat hari, tiap kali cuma sebentar.", EN = "Four days, but each spell is short." },
			},
			spin = {
				{ ID = "Iya, ruangan berputar, kurang dari semenit.", EN = "Yes, for less than a minute." },
			},
			trigger = {
				{
					ID = "Saat berbalik di kasur atau menengadah.",
					EN = "Turning over in bed, or looking up.",
				},
			},
			vomit = { { ID = "Mual waktu berputar.", EN = "I feel sick while it spins." } },
		},
		key = { "spin", "trigger", "weakness" },
		needs = { "Vitals", "Exam" },
		useful = { "Glucose" },
		exam = {
			ID = "Dix-Hallpike kanan positif: nistagmus ke atas dan berputar. Saraf lain normal.",
			EN = "Dix-Hallpike positive on the right: up-beating, twisting nystagmus. Other nerves normal.",
		},
		diagnosis = "BPPV",
		therapy = "Repositioning",
		lesson = {
			ID = "Berputar singkat karena posisi kepala dan Dix-Hallpike positif berarti BPPV. Terapinya manuver reposisi seperti Epley. Obat vertigo rutin dan pencitraan tidak diperlukan.",
			EN = "Short spells set off by head position and a positive Dix-Hallpike mean BPPV. Treat with a repositioning manoeuvre such as Epley. Regular vertigo tablets and scans are not needed.",
		},
	},
	{
		id = "migraine_aura",
		department = "Neuro",
		urgent = false,
		name = { ID = "Migrain dengan aura", EN = "Migraine with aura" },
		complaints = {
			{ ID = "Kepala berdenyut sebelah dan silau", EN = "One-sided throbbing headache" },
		},
		ages = { 18, 42 },
		weights = { 45, 76 },
		temperature = { 36.3, 36.9 },
		breaths = { 14, 18 },
		pulse = { 72, 90 },
		oxygen = { 97, 99 },
		answers = {
			onset = {
				{ ID = "Tiga jam. Sering kambuh sejak SMA.", EN = "Three hours. I get these since school." },
			},
			pain = { { ID = "Sebelah kiri, berdenyut.", EN = "On the left side, throbbing." } },
			vision = {
				{
					ID = "Garis zig-zag berkilau dua puluh menit, lalu sakit.",
					EN = "Shiny zigzag lines for twenty minutes, then the pain.",
				},
			},
			trigger = {
				{ ID = "Kurang tidur. Cahaya bikin parah.", EN = "Poor sleep. Light makes it worse." },
			},
			vomit = { { ID = "Mual, muntah sekali.", EN = "Nausea, and I threw up once." } },
		},
		key = { "pain", "vision", "vomit" },
		needs = { "Vitals", "Exam" },
		useful = {},
		exam = {
			ID = "Pemeriksaan saraf normal, tidak ada kaku kuduk.",
			EN = "Normal nerve examination, no neck stiffness.",
		},
		diagnosis = "Migraine",
		therapy = "MigraineDrug",
		lesson = {
			ID = "Aura muncul bertahap, 5-60 menit, dan pulih sempurna. Dengan pemeriksaan saraf normal, CT tidak perlu. Beri NSAID atau triptan, ditambah antiemetik. Hindari opioid.",
			EN = "An aura builds up slowly, lasts 5-60 minutes and clears fully. With a normal nerve examination, no CT is needed. Give an NSAID or a triptan, plus an anti-emetic. Avoid opioids.",
		},
	},
	{
		id = "tension_headache",
		department = "Neuro",
		urgent = false,
		name = { ID = "Sakit kepala tegang (TTH)", EN = "Tension-type headache" },
		complaints = {
			{ ID = "Kepala seperti diikat", EN = "Headache like a tight band" },
		},
		ages = { 18, 50 },
		weights = { 45, 82 },
		temperature = { 36.3, 36.9 },
		breaths = { 14, 18 },
		pulse = { 70, 86 },
		oxygen = { 97, 99 },
		answers = {
			onset = { { ID = "Sejak minggu lalu, sore hari.", EN = "Since last week, in the afternoons." } },
			pain = {
				{
					ID = "Kedua sisi, seperti diikat. Tidak berdenyut.",
					EN = "Both sides, like a band. No throbbing.",
				},
			},
			trigger = {
				{ ID = "Banyak tugas dan kurang tidur.", EN = "Too many deadlines and little sleep." },
				{ ID = "Lama di depan komputer.", EN = "Long hours at the computer." },
			},
		},
		key = { "pain", "trigger", "vision" },
		needs = { "Vitals", "Exam" },
		useful = {},
		exam = {
			ID = "Otot leher tegang. Pemeriksaan saraf normal.",
			EN = "Tight neck muscles. Normal nerve examination.",
		},
		diagnosis = "TensionHeadache",
		therapy = "PainRelief",
		lesson = {
			ID = "Nyeri dua sisi seperti diikat, tanpa muntah dan aura, dengan saraf normal adalah sakit kepala tegang. Parasetamol atau NSAID seperlunya, atur stres dan tidur. CT tidak perlu.",
			EN = "Band-like pain on both sides, without vomiting or aura and with normal nerves, is a tension-type headache. Paracetamol or an NSAID when needed, plus stress and sleep care. No CT.",
		},
	},
}

return conditions
