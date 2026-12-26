--!strict
-- Internal medicine and the heart: five cases.

local CaseTypes = require(script.Parent.Parent.CaseTypes)

local conditions: { CaseTypes.Condition } = {
	{
		id = "stemi",
		department = "Internal",
		urgent = true,
		name = { ID = "Infark miokard akut (STEMI)", EN = "Heart attack (STEMI)" },
		complaints = {
			{ ID = "Dada seperti ditindih, keringat dingin", EN = "Crushing chest pain, cold sweat" },
		},
		ages = { 45, 72 },
		weights = { 58, 90 },
		temperature = { 36.3, 36.9 },
		breaths = { 20, 24 },
		pulse = { 92, 108 },
		oxygen = { 95, 98 },
		pressure = { { 118, 142 }, { 74, 88 } },
		answers = {
			duration = { { ID = "Kira-kira empat puluh menit.", EN = "About forty minutes." } },
			pain = {
				{ ID = "Di tengah dada, seperti ditindih batu.", EN = "Mid-chest, like a heavy stone." },
			},
			spread = {
				{ ID = "Ke lengan kiri dan rahang.", EN = "To my left arm and jaw." },
				{ ID = "Tembus ke leher dan bahu kiri.", EN = "Up to my neck and left shoulder." },
			},
			trigger = {
				{
					ID = "Sedang duduk. Istirahat pun tidak hilang.",
					EN = "I was sitting. Rest does not help.",
				},
			},
			breath = { { ID = "Agak sesak.", EN = "A little." } },
			illness = { { ID = "Darah tinggi, dan saya merokok.", EN = "High blood pressure, and I smoke." } },
		},
		key = { "duration", "pain", "spread" },
		needs = { "Vitals", "Ecg" },
		useful = { "Blood", "Glucose" },
		blood = { ID = "Troponin meningkat.", EN = "Raised troponin." },
		rhythm = "stemi",
		ecgText = {
			ID = "Elevasi segmen ST di V1-V4.",
			EN = "ST-segment elevation in V1-V4.",
		},
		diagnosis = "STEMI",
		therapy = "Stabilise",
		steps = { "Monitor", "Aspirin", "Reperfusion" },
		lesson = {
			ID = "Nyeri dada khas: EKG secepatnya. Elevasi ST berarti pembuluh harus segera dibuka, jadi jangan menunggu troponin. Oksigen hanya bila SpO2 di bawah 90%.",
			EN = "Typical chest pain: do an ECG at once. ST elevation means the artery must be opened quickly, so do not wait for troponin. Oxygen only if the SpO2 is below 90%.",
		},
	},
	{
		id = "hypertensive_crisis",
		department = "Internal",
		urgent = true,
		name = { ID = "Krisis hipertensi (emergensi)", EN = "Hypertensive emergency" },
		complaints = {
			{ ID = "Sakit kepala hebat dan pandangan kabur", EN = "Severe headache and blurred vision" },
		},
		ages = { 42, 68 },
		weights = { 58, 92 },
		temperature = { 36.4, 37 },
		breaths = { 18, 22 },
		pulse = { 88, 104 },
		oxygen = { 95, 98 },
		pressure = { { 202, 226 }, { 122, 136 } },
		answers = {
			duration = { { ID = "Sejak tadi pagi, makin berat.", EN = "Since this morning, getting worse." } },
			pain = { { ID = "Seluruh kepala, berat sekali.", EN = "My whole head. It is very bad." } },
			vomit = { { ID = "Mual, sekali muntah.", EN = "Nausea. I threw up once." } },
			vision = { { ID = "Kabur di kedua mata.", EN = "Blurred in both eyes." } },
			medicine = {
				{
					ID = "Obat tensi, tapi habis sejak bulan lalu.",
					EN = "Blood pressure pills, but I ran out last month.",
				},
			},
			illness = { { ID = "Darah tinggi sepuluh tahun.", EN = "High blood pressure for ten years." } },
		},
		key = { "vision", "medicine", "illness" },
		needs = { "Vitals", "Blood", "Ecg" },
		useful = { "Exam", "Glucose" },
		blood = {
			ID = "Kreatinin 2,1 (naik). Elektrolit normal.",
			EN = "Creatinine 2.1 (raised). Normal electrolytes.",
		},
		rhythm = "lvh",
		ecgText = {
			ID = "Voltase tinggi, hipertrofi ventrikel kiri. Tanpa elevasi ST.",
			EN = "High voltage, left ventricular hypertrophy. No ST elevation.",
		},
		exam = {
			ID = "Papil mata bengkak. Tidak ada kelemahan anggota gerak.",
			EN = "Swollen optic discs. No weakness in the limbs.",
		},
		diagnosis = "HypertensiveCrisis",
		therapy = "Stabilise",
		steps = { "Monitor", "IVLine", "LowerBP" },
		lesson = {
			ID = "Tensi sangat tinggi dengan kerusakan organ (mata, ginjal) adalah emergensi. Turunkan dengan obat IV sekitar 20-25% dalam 1-2 jam pertama, tidak langsung ke normal.",
			EN = "Very high pressure with organ damage (eyes, kidneys) is an emergency. Lower it with IV drugs by about 20-25% over the first 1-2 hours, not straight to normal.",
		},
	},
	{
		id = "dka",
		department = "Internal",
		urgent = true,
		name = { ID = "Ketoasidosis diabetik (KAD)", EN = "Diabetic ketoacidosis" },
		complaints = {
			{ ID = "Lemas, muntah dan napas cepat", EN = "Weak, vomiting and breathing fast" },
		},
		ages = { 18, 46 },
		weights = { 46, 72 },
		temperature = { 36.6, 37.4 },
		breaths = { 28, 34 },
		pulse = { 112, 126 },
		oxygen = { 96, 99 },
		pressure = { { 96, 108 }, { 58, 68 } },
		answers = {
			duration = { { ID = "Dua hari, makin lemas.", EN = "Two days, weaker each day." } },
			pain = { { ID = "Perut sakit semua.", EN = "My whole belly hurts." } },
			vomit = { { ID = "Muntah terus sejak semalam.", EN = "Since last night, again and again." } },
			breath = { { ID = "Napas saya cepat dan dalam.", EN = "My breathing is fast and deep." } },
			thirst = {
				{ ID = "Haus sekali, kencing terus.", EN = "So thirsty, and always passing urine." },
			},
			medicine = {
				{ ID = "Insulin, tapi berhenti tiga hari.", EN = "Insulin, but I stopped three days ago." },
			},
			illness = { { ID = "Kencing manis.", EN = "Diabetes." } },
		},
		key = { "vomit", "thirst", "medicine" },
		needs = { "Vitals", "Glucose", "Blood" },
		useful = { "Ecg", "Exam" },
		blood = {
			ID = "Keton 3+, pH 7,16, HCO3 10, kalium 4,4.",
			EN = "Ketones 3+, pH 7.16, HCO3 10, potassium 4.4.",
		},
		glucose = { 390, 540 },
		exam = {
			ID = "Mulut kering, napas dalam berbau buah.",
			EN = "Dry mouth, deep breaths with a fruity smell.",
		},
		diagnosis = "DKA",
		therapy = "Stabilise",
		steps = { "IVLine", "Fluid", "Insulin" },
		lesson = {
			ID = "Gula tinggi, keton dan asidosis adalah KAD. Cairan NaCl 0,9% dulu, cek kalium, baru insulin drip. Tunda insulin bila kalium di bawah 3,5.",
			EN = "High glucose, ketones and acidosis make DKA. Start with 0.9% saline, check potassium, then the insulin drip. Hold insulin if potassium is below 3.5.",
		},
	},
	{
		id = "reflux",
		department = "Internal",
		urgent = false,
		name = { ID = "Gastritis / GERD", EN = "Gastritis / GERD" },
		complaints = {
			{ ID = "Ulu hati perih setelah makan", EN = "Burning upper belly after meals" },
			{ ID = "Dada panas dan mulut asam", EN = "Heartburn and a sour taste" },
		},
		ages = { 20, 44 },
		weights = { 48, 86 },
		temperature = { 36.3, 37 },
		breaths = { 14, 18 },
		pulse = { 70, 86 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Dua bulan, hilang timbul.", EN = "Two months, on and off." } },
			pain = {
				{ ID = "Perih di ulu hati, naik ke dada.", EN = "A burn here, rising up my chest." },
			},
			spread = { { ID = "Tidak, cuma asam di mulut.", EN = "No, just a sour taste." } },
			trigger = {
				{
					ID = "Setelah makan pedas, atau langsung rebahan.",
					EN = "After spicy food, or lying down too soon.",
				},
			},
			vomit = { { ID = "Kadang mual.", EN = "Nausea sometimes." } },
		},
		key = { "duration", "pain", "trigger" },
		needs = { "Vitals" },
		useful = { "Ecg", "Exam" },
		exam = {
			ID = "Nyeri tekan ringan di ulu hati, perut lemas.",
			EN = "Mild tenderness in the upper belly, which is soft.",
		},
		diagnosis = "Reflux",
		therapy = "AcidReducer",
		lesson = {
			ID = "Rasa terbakar setelah makan dan saat berbaring tanpa tanda bahaya cukup diobati dengan PPI dan pola makan. Berat turun, muntah darah atau sulit menelan harus dirujuk.",
			EN = "Burning after meals and when lying down, without alarm signs, needs a PPI and meal advice. Weight loss, vomiting blood or trouble swallowing need referral.",
		},
	},
	{
		id = "appendicitis",
		department = "Internal",
		urgent = false,
		name = { ID = "Apendisitis akut", EN = "Acute appendicitis" },
		complaints = { { ID = "Sakit perut kanan bawah", EN = "Pain in the right lower belly" } },
		ages = { 16, 38 },
		weights = { 46, 78 },
		temperature = { 37.6, 38.4 },
		breaths = { 18, 22 },
		pulse = { 92, 108 },
		oxygen = { 97, 99 },
		answers = {
			duration = { { ID = "Sejak kemarin sore.", EN = "Since yesterday afternoon." } },
			pain = {
				{
					ID = "Awalnya di sekitar pusar, sekarang di kanan bawah.",
					EN = "Around the navel first, now the lower right.",
				},
			},
			spread = { { ID = "Pindah ke kanan bawah.", EN = "It moved to the lower right." } },
			trigger = {
				{ ID = "Kalau batuk atau jalan makin sakit.", EN = "Coughing or walking makes it worse." },
			},
			vomit = {
				{ ID = "Mual, muntah sekali, tidak nafsu makan.", EN = "Sick once, and no appetite." },
			},
		},
		key = { "duration", "pain", "vomit" },
		needs = { "Vitals", "Exam", "Blood" },
		useful = {},
		blood = {
			ID = "Leukosit 15.600, dominan neutrofil.",
			EN = "White cells 15,600, mostly neutrophils.",
		},
		exam = {
			ID = "Nyeri tekan dan nyeri lepas di titik McBurney.",
			EN = "Tenderness and rebound pain at McBurney's point.",
		},
		diagnosis = "Appendicitis",
		therapy = "Surgery",
		lesson = {
			ID = "Nyeri yang pindah dari pusar ke kanan bawah dengan nyeri lepas adalah apendisitis sampai terbukti bukan. Puasakan, beri analgesik, dan rujuk ke bedah.",
			EN = "Pain that moves from the navel to the lower right with rebound is appendicitis until proven otherwise. Keep the patient fasting, treat the pain, and refer to surgery.",
		},
	},
}

return conditions
