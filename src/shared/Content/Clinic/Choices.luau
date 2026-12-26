--!strict
-- Everything the doctor can ask, order, diagnose and prescribe, by department.
-- `icon` names an entry in Shared/UI/Icons.

type Text = { ID: string, EN: string }

export type Department = {
	id: string,
	icon: string,
	name: Text,
	short: Text, -- for filter chips
	info: Text,
	questions: { string }, -- in the order they are shown
}

-- `needs` in the case files uses these ids. A test without a room is done in the
-- consulting room.
export type Order = { id: string, room: string?, icon: string, name: Text, info: Text }

export type Diagnosis = { id: string, department: string, text: Text }

-- `widget` is what the treatment plan asks for: "Tablets", "Dose" (with a plan from
-- Dosing) or "Checklist" (the emergency steps below).
export type Therapy = {
	id: string,
	departments: { string },
	icon: string,
	text: Text,
	widget: string?,
	plan: string?,
}

local departments: { Department } = {
	{
		id = "Lung",
		icon = "wind",
		name = { ID = "Paru & TB", EN = "Lungs & TB" },
		short = { ID = "Paru & TB", EN = "Lungs & TB" },
		info = { ID = "Batuk, sesak dan TB", EN = "Cough, breathlessness and TB" },
		questions = {
			"duration",
			"sputum",
			"fever",
			"sweat",
			"weight",
			"breath",
			"contact",
			"history",
			"smoking",
			"illness",
		},
	},
	{
		id = "Tropical",
		icon = "bug",
		name = { ID = "Penyakit Tropis & Infeksi", EN = "Tropical & Infectious Diseases" },
		short = { ID = "Tropis", EN = "Tropical" },
		info = { ID = "Demam, DBD, malaria dan diare", EN = "Fever, dengue, malaria and diarrhoea" },
		questions = {
			"duration",
			"fever",
			"pain",
			"bleeding",
			"vomit",
			"stool",
			"drink",
			"travel",
			"flood",
			"contact",
		},
	},
	{
		id = "Internal",
		icon = "heartPulse",
		name = { ID = "Penyakit Dalam & Jantung", EN = "Internal Medicine & Heart" },
		short = { ID = "Dalam & Jantung", EN = "Internal & Heart" },
		info = { ID = "Nyeri dada, gula darah dan perut", EN = "Chest pain, blood sugar and the belly" },
		questions = {
			"duration",
			"pain",
			"spread",
			"trigger",
			"vomit",
			"breath",
			"thirst",
			"vision",
			"medicine",
			"illness",
		},
	},
	{
		id = "OrthoChild",
		icon = "bone",
		name = { ID = "Ortopedi & Anak", EN = "Orthopaedics & Children" },
		short = { ID = "Orto/Anak", EN = "Ortho/Child" },
		info = { ID = "Cedera, sendi dan tumbuh kembang", EN = "Injuries, joints and growth" },
		questions = {
			"duration",
			"pain",
			"injury",
			"walk",
			"stiff",
			"fever",
			"seizure",
			"growth",
			"food",
			"contact",
		},
	},
	{
		id = "Neuro",
		icon = "brain",
		name = { ID = "Neurologi", EN = "Neurology" },
		short = { ID = "Neuro", EN = "Neuro" },
		info = { ID = "Stroke, pusing dan sakit kepala", EN = "Stroke, dizziness and headache" },
		questions = {
			"onset",
			"pain",
			"weakness",
			"vision",
			"spin",
			"trigger",
			"vomit",
			"fever",
			"medicine",
			"illness",
		},
	},
}

local questions: { [string]: Text } = {
	duration = { ID = "Sejak kapan keluhannya?", EN = "How long have you had this?" },
	sputum = { ID = "Ada dahak atau darah?", EN = "Any phlegm or blood?" },
	fever = { ID = "Apakah demam?", EN = "Any fever?" },
	sweat = { ID = "Berkeringat malam?", EN = "Any night sweats?" },
	weight = { ID = "Berat badan turun?", EN = "Any weight loss?" },
	breath = { ID = "Apakah sesak?", EN = "Any breathlessness?" },
	contact = { ID = "Ada orang serumah yang sakit?", EN = "Is anyone at home ill?" },
	history = { ID = "Pernah berobat TB?", EN = "Ever treated for TB?" },
	smoking = { ID = "Merokok atau kena asap?", EN = "Do you smoke, or live with smoke?" },
	illness = { ID = "Punya penyakit lain?", EN = "Any other illness?" },
	pain = { ID = "Di mana sakitnya, seperti apa?", EN = "Where does it hurt, and how?" },
	bleeding = { ID = "Ada mimisan atau gusi berdarah?", EN = "Any nose or gum bleeding?" },
	vomit = { ID = "Mual atau muntah?", EN = "Any nausea or vomiting?" },
	stool = { ID = "Bagaimana buang air besarnya?", EN = "How are the bowel movements?" },
	drink = { ID = "Masih mau minum dan kencing?", EN = "Still drinking and passing urine?" },
	travel = { ID = "Baru bepergian ke daerah lain?", EN = "Any recent travel?" },
	flood = { ID = "Kena banjir, sawah atau tikus?", EN = "Any contact with floods or rats?" },
	spread = { ID = "Sakitnya menjalar?", EN = "Does the pain spread?" },
	trigger = { ID = "Apa pemicunya?", EN = "What brings it on?" },
	thirst = { ID = "Sering haus dan kencing?", EN = "Very thirsty, passing much urine?" },
	vision = { ID = "Ada gangguan penglihatan?", EN = "Any trouble with your sight?" },
	medicine = { ID = "Sedang minum obat apa?", EN = "What medicines do you take?" },
	onset = { ID = "Mulainya kapan dan mendadak?", EN = "When did it start? Suddenly?" },
	weakness = { ID = "Ada lemah atau bicara pelo?", EN = "Any weakness or slurred speech?" },
	spin = { ID = "Terasa berputar?", EN = "Does the room spin?" },
	injury = { ID = "Bagaimana kejadian cederanya?", EN = "How did the injury happen?" },
	walk = { ID = "Bisa berjalan?", EN = "Can you walk on it?" },
	stiff = { ID = "Kaku di pagi hari?", EN = "Stiff in the morning?" },
	seizure = { ID = "Kejangnya seperti apa?", EN = "Any fits? What were they like?" },
	growth = { ID = "Tumbuh kembangnya bagaimana?", EN = "How is the child growing?" },
	food = { ID = "Makannya sehari-hari apa?", EN = "What is eaten on a normal day?" },
}

-- Used when a patient has no answer of their own.
local defaultAnswers: { [string]: Text } = {
	duration = { ID = "Sekitar seminggu.", EN = "About a week." },
	sputum = { ID = "Tidak ada darah.", EN = "No blood." },
	fever = { ID = "Tidak demam.", EN = "No fever." },
	sweat = { ID = "Tidak.", EN = "No." },
	weight = { ID = "Tidak, masih sama.", EN = "No, it is the same." },
	breath = { ID = "Tidak sesak.", EN = "No." },
	contact = { ID = "Tidak ada.", EN = "No one." },
	history = { ID = "Belum pernah.", EN = "Never." },
	smoking = { ID = "Tidak.", EN = "No." },
	illness = { ID = "Tidak ada.", EN = "None." },
	pain = { ID = "Tidak ada yang sakit.", EN = "Nothing hurts." },
	bleeding = { ID = "Tidak ada.", EN = "None." },
	vomit = { ID = "Tidak.", EN = "No." },
	stool = { ID = "Biasa saja.", EN = "Normal." },
	drink = { ID = "Masih, seperti biasa.", EN = "Yes, as usual." },
	travel = { ID = "Tidak ke mana-mana.", EN = "I have not been anywhere." },
	flood = { ID = "Tidak.", EN = "No." },
	spread = { ID = "Tidak menjalar.", EN = "No, it stays there." },
	trigger = { ID = "Tidak tahu, Dok.", EN = "I do not know." },
	thirst = { ID = "Biasa saja.", EN = "No more than usual." },
	vision = { ID = "Tidak ada.", EN = "No." },
	medicine = { ID = "Tidak minum obat.", EN = "I take no medicines." },
	onset = { ID = "Pelan-pelan, beberapa hari ini.", EN = "Slowly, over a few days." },
	weakness = { ID = "Tidak ada.", EN = "No." },
	spin = { ID = "Tidak berputar.", EN = "No, it does not." },
	injury = { ID = "Tidak ada cedera.", EN = "There was no injury." },
	walk = { ID = "Bisa seperti biasa.", EN = "Yes, as usual." },
	stiff = { ID = "Tidak kaku.", EN = "No." },
	seizure = { ID = "Tidak pernah kejang.", EN = "Never had one." },
	growth = { ID = "Tidak ada masalah.", EN = "No problems." },
	food = { ID = "Nasi, sayur dan lauk.", EN = "Rice, vegetables and a main dish." },
}

local orders: { Order } = {
	{
		id = "Vitals",
		room = "Vitals",
		icon = "scale",
		name = { ID = "Timbang & TTV", EN = "Weight & vitals" },
		info = { ID = "Berat, tensi, nadi, napas, SpO2", EN = "Weight, BP, pulse, breathing, SpO2" },
	},
	{
		id = "Exam",
		icon = "stethoscope",
		name = { ID = "Periksa Fisik / CT", EN = "Physical exam / CT" },
		info = {
			ID = "CT kepala bila tanda stroke",
			EN = "Head CT for signs of stroke",
		},
	},
	{
		id = "Blood",
		room = "Lab",
		icon = "droplet",
		name = { ID = "Lab Darah & Rapid Tropis", EN = "Blood & tropical rapid tests" },
		info = { ID = "Darah lengkap, NS1, malaria, kimia", EN = "Blood count, NS1, malaria, chemistry" },
	},
	{
		id = "Glucose",
		room = "Vitals",
		icon = "testTube",
		name = { ID = "Cek Gula Darah (GDS)", EN = "Blood glucose" },
		info = { ID = "Tetes darah ujung jari", EN = "A drop from the fingertip" },
	},
	{
		id = "Ecg",
		room = "Vitals",
		icon = "activity",
		name = { ID = "EKG (Jantung)", EN = "ECG (heart)" },
		info = { ID = "Rekam listrik jantung", EN = "Traces the heart's rhythm" },
	},
	{
		id = "Xray",
		room = "Radiology",
		icon = "scan",
		name = { ID = "Foto Rontgen", EN = "X-ray" },
		info = { ID = "Toraks, atau tulang yang cedera", EN = "The chest, or the injured limb" },
	},
	{
		id = "Sputum",
		room = "Lab",
		icon = "flask",
		name = { ID = "Tes Dahak TCM", EN = "Sputum test (TCM)" },
		info = { ID = "Kuman TB dan resistansi rifampisin", EN = "TB bacteria and rifampicin resistance" },
	},
}

-- What a test shows when the patient has nothing special there.
local normal = {
	film = "clear",
	filmText = { ID = "Paru bersih, jantung normal.", EN = "Clear lungs, normal heart." },
	sputum = { ID = "MTB tidak terdeteksi.", EN = "MTB not detected." },
	blood = {
		ID = "Darah lengkap normal. NS1 dan malaria negatif.",
		EN = "Normal blood count. NS1 and malaria negative.",
	},
	glucose = { 88, 128 },
	rhythm = "sinus",
	ecgText = { ID = "Irama sinus, tanpa kelainan ST.", EN = "Sinus rhythm, no ST changes." },
	exam = { ID = "Tidak ada kelainan yang berarti.", EN = "Nothing abnormal found." },
	lungs = { ID = "Vesikuler, tanpa suara tambahan.", EN = "Vesicular, no added sounds." },
	pressure = { { 108, 128 }, { 68, 82 } },
	childPressure = { { 88, 102 }, { 54, 66 } },
}

local diagnoses: { Diagnosis } = {
	{
		id = "TBSO",
		department = "Lung",
		text = { ID = "TB paru sensitif obat", EN = "Drug-susceptible lung TB" },
	},
	{
		id = "TBRO",
		department = "Lung",
		text = { ID = "TB resistan obat (MDR/RR)", EN = "Drug-resistant TB (MDR/RR)" },
	},
	{
		id = "TBBlood",
		department = "Lung",
		text = { ID = "TB dengan hemoptisis masif", EN = "TB with massive haemoptysis" },
	},
	{ id = "Pneumonia", department = "Lung", text = { ID = "Pneumonia ringan", EN = "Mild pneumonia" } },
	{
		id = "SeverePneumonia",
		department = "Lung",
		text = { ID = "Pneumonia berat", EN = "Severe pneumonia" },
	},
	{ id = "Flu", department = "Lung", text = { ID = "Influenza", EN = "Influenza" } },
	{ id = "Bronchitis", department = "Lung", text = { ID = "Bronkitis akut", EN = "Acute bronchitis" } },
	{ id = "Asthma", department = "Lung", text = { ID = "Asma eksaserbasi", EN = "Asthma attack" } },
	{ id = "Tumour", department = "Lung", text = { ID = "Curiga tumor paru", EN = "Suspected lung tumour" } },

	{
		id = "Dengue",
		department = "Tropical",
		text = { ID = "Demam berdarah dengue", EN = "Dengue with warning signs" },
	},
	{ id = "Malaria", department = "Tropical", text = { ID = "Malaria", EN = "Malaria" } },
	{ id = "Typhoid", department = "Tropical", text = { ID = "Demam tifoid", EN = "Typhoid fever" } },
	{ id = "Leptospirosis", department = "Tropical", text = { ID = "Leptospirosis", EN = "Leptospirosis" } },
	{
		id = "Gastroenteritis",
		department = "Tropical",
		text = { ID = "Gastroenteritis akut, dehidrasi", EN = "Gastroenteritis with dehydration" },
	},

	{
		id = "STEMI",
		department = "Internal",
		text = { ID = "Infark miokard (STEMI)", EN = "Heart attack (STEMI)" },
	},
	{
		id = "HypertensiveCrisis",
		department = "Internal",
		text = { ID = "Krisis hipertensi", EN = "Hypertensive crisis" },
	},
	{
		id = "DKA",
		department = "Internal",
		text = { ID = "Ketoasidosis diabetik (KAD)", EN = "Diabetic ketoacidosis" },
	},
	{ id = "Reflux", department = "Internal", text = { ID = "Gastritis / GERD", EN = "Gastritis / GERD" } },
	{
		id = "Appendicitis",
		department = "Internal",
		text = { ID = "Apendisitis akut", EN = "Acute appendicitis" },
	},

	{
		id = "Osteoarthritis",
		department = "OrthoChild",
		text = { ID = "Osteoartritis lutut", EN = "Knee osteoarthritis" },
	},
	{
		id = "Fracture",
		department = "OrthoChild",
		text = { ID = "Fraktur pergelangan kaki", EN = "Ankle fracture" },
	},
	{
		id = "Sprain",
		department = "OrthoChild",
		text = { ID = "Sprain pergelangan kaki", EN = "Ankle sprain" },
	},
	{ id = "Stunting", department = "OrthoChild", text = { ID = "Stunting / gizi kurang", EN = "Stunting" } },
	{
		id = "FebrileSeizure",
		department = "OrthoChild",
		text = { ID = "Kejang demam sederhana", EN = "Simple febrile seizure" },
	},

	{
		id = "Stroke",
		department = "Neuro",
		text = { ID = "Stroke iskemik akut", EN = "Acute ischaemic stroke" },
	},
	{
		id = "BPPV",
		department = "Neuro",
		text = { ID = "Vertigo posisional (BPPV)", EN = "Positional vertigo (BPPV)" },
	},
	{
		id = "Migraine",
		department = "Neuro",
		text = { ID = "Migrain dengan aura", EN = "Migraine with aura" },
	},
	{
		id = "TensionHeadache",
		department = "Neuro",
		text = { ID = "Sakit kepala tegang (TTH)", EN = "Tension-type headache" },
	},
}

local EVERYWHERE = { "Lung", "Tropical", "Internal", "OrthoChild", "Neuro" }

local therapies: { Therapy } = {
	{
		id = "Stabilise",
		departments = EVERYWHERE,
		icon = "siren",
		text = { ID = "Stabilkan di IGD, lalu rujuk", EN = "Stabilise in the ER, then refer" },
		widget = "Checklist",
	},
	{
		id = "OAT",
		departments = { "Lung" },
		icon = "pill",
		text = { ID = "Mulai OAT KDT", EN = "Start fixed-dose TB drugs" },
		widget = "Tablets",
	},
	{
		id = "ReferTBRO",
		departments = { "Lung" },
		icon = "refer",
		text = { ID = "Rujuk layanan TB RO", EN = "Refer to the resistant-TB service" },
	},
	{
		id = "Antibiotic",
		departments = { "Lung" },
		icon = "pill",
		text = { ID = "Antibiotik rawat jalan", EN = "Outpatient antibiotics" },
	},
	{
		id = "Symptomatic",
		departments = { "Lung", "Tropical" },
		icon = "leaf",
		text = { ID = "Obat gejala dan istirahat", EN = "Symptom relief and rest" },
	},
	{
		id = "Inhaler",
		departments = { "Lung" },
		icon = "wind",
		text = { ID = "Bronkodilator inhalasi", EN = "Inhaled bronchodilator" },
	},
	{
		id = "ReferLung",
		departments = { "Lung" },
		icon = "refer",
		text = { ID = "Rujuk spesialis paru", EN = "Refer to a lung specialist" },
	},

	{
		id = "FluidIV",
		departments = { "Tropical", "Internal" },
		icon = "droplets",
		text = { ID = "Rawat inap, infus kristaloid", EN = "Admit, IV crystalloid" },
		widget = "Dose",
		plan = "Crystalloid",
	},
	{
		id = "Antimalarial",
		departments = { "Tropical" },
		icon = "pill",
		text = { ID = "DHP 3 hari dan primakuin", EN = "DHP for 3 days, plus primaquine" },
	},
	{
		id = "TyphoidDrug",
		departments = { "Tropical" },
		icon = "pill",
		text = { ID = "Azitromisin atau sefiksim", EN = "Azithromycin or cefixime" },
	},
	{
		id = "Doxycycline",
		departments = { "Tropical" },
		icon = "pill",
		text = { ID = "Doksisiklin 7 hari", EN = "Doxycycline for 7 days" },
	},
	{
		id = "Rehydration",
		departments = { "Tropical", "OrthoChild" },
		icon = "droplets",
		text = { ID = "Oralit dan zink", EN = "Oral rehydration and zinc" },
		widget = "Dose",
		plan = "Oralit",
	},

	{
		id = "AcidReducer",
		departments = { "Internal" },
		icon = "pill",
		text = { ID = "PPI dan atur pola makan", EN = "PPI and meal advice" },
	},
	{
		id = "Surgery",
		departments = { "Internal" },
		icon = "refer",
		text = { ID = "Puasa, analgesik, rujuk bedah", EN = "Fasting, pain relief, refer to surgery" },
	},
	{
		id = "PressurePills",
		departments = { "Internal", "Neuro" },
		icon = "pill",
		text = { ID = "Obat tensi minum, kontrol", EN = "Blood pressure tablets, follow up" },
	},

	{
		id = "KneeCare",
		departments = { "OrthoChild" },
		icon = "walk",
		text = { ID = "Latihan, jaga berat, NSAID oles", EN = "Exercise, weight care, topical NSAID" },
	},
	{
		id = "Splint",
		departments = { "OrthoChild" },
		icon = "bone",
		text = { ID = "Bidai dan rujuk ortopedi", EN = "Splint and refer to orthopaedics" },
	},
	{
		id = "RestIce",
		departments = { "OrthoChild" },
		icon = "leaf",
		text = { ID = "RICE dan gerak bertahap", EN = "RICE, then move step by step" },
	},
	{
		id = "Nutrition",
		departments = { "OrthoChild" },
		icon = "leaf",
		text = { ID = "Protein hewani, rujuk dokter anak", EN = "Animal protein, refer to paediatrics" },
	},
	{
		id = "Antipyretic",
		departments = { "OrthoChild", "Tropical" },
		icon = "thermometer",
		text = { ID = "Parasetamol dan edukasi", EN = "Paracetamol and advice" },
		widget = "Dose",
		plan = "Paracetamol",
	},

	{
		id = "Repositioning",
		departments = { "Neuro" },
		icon = "refresh",
		text = { ID = "Manuver Epley", EN = "Epley manoeuvre" },
	},
	{
		id = "MigraineDrug",
		departments = { "Neuro" },
		icon = "pill",
		text = { ID = "NSAID/triptan dan antiemetik", EN = "NSAID/triptan and an anti-emetic" },
	},
	{
		id = "PainRelief",
		departments = { "Neuro" },
		icon = "pill",
		text = { ID = "Parasetamol, atur stres dan tidur", EN = "Paracetamol, stress and sleep care" },
	},
	{
		id = "VertigoDrug",
		departments = { "Neuro" },
		icon = "pill",
		text = { ID = "Obat vertigo rutin", EN = "Regular vertigo tablets" },
	},
}

-- The emergency checklist. Each patient needs only some of these; `safe` ones never hurt.
local steps: { { id: string, safe: boolean?, text: Text } } = {
	{ id = "Monitor", safe = true, text = { ID = "Pasang monitor", EN = "Attach a monitor" } },
	{ id = "IVLine", safe = true, text = { ID = "Pasang akses IV", EN = "Place an IV line" } },
	{ id = "Oxygen", text = { ID = "Beri oksigen", EN = "Give oxygen" } },
	{ id = "Side", text = { ID = "Miringkan ke sisi paru yang sakit", EN = "Lie on the bleeding side" } },
	{ id = "AntibioticIV", text = { ID = "Antibiotik IV", EN = "IV antibiotics" } },
	{ id = "Aspirin", text = { ID = "Aspirin kunyah", EN = "Chewed aspirin" } },
	{ id = "Reperfusion", text = { ID = "Aktifkan tim PCI/reperfusi", EN = "Call the PCI team" } },
	{ id = "LowerBP", text = { ID = "Turunkan tensi bertahap (IV)", EN = "Lower BP stepwise (IV)" } },
	{ id = "Fluid", text = { ID = "Guyur NaCl 0,9%", EN = "Fast 0.9% saline" } },
	{
		id = "Insulin",
		text = { ID = "Cek kalium, lalu insulin drip", EN = "Check potassium, then insulin drip" },
	},
	{ id = "CodeStroke", text = { ID = "Aktifkan Code Stroke", EN = "Call Code Stroke" } },
	{
		id = "Fasting",
		text = { ID = "Puasa sampai uji menelan", EN = "Nothing by mouth until swallow test" },
	},
}

return {
	departments = departments,
	questions = questions,
	defaultAnswers = defaultAnswers,
	orders = orders,
	normal = normal,
	diagnoses = diagnoses,
	therapies = therapies,
	steps = steps,

	formulas = {
		{ id = "Adult", text = { ID = "Dewasa 4KDT", EN = "Adult 4FDC" } },
		{ id = "Child", text = { ID = "Anak 3KDT", EN = "Child 3FDC" } },
	},

	gear = {
		N95 = { ID = "Masker N95", EN = "N95 respirator" },
		FaceShield = { ID = "Pelindung Wajah", EN = "Face shield" },
		Gloves = { ID = "Sarung Tangan", EN = "Gloves" },
	},

	-- Hospital rooms used in shifts, in the order they are built.
	rooms = {
		{ id = "Consult1", name = { ID = "Ruang Periksa 1", EN = "Exam Room 1" } },
		{ id = "Decon", name = { ID = "Ruang APD & Dekontaminasi", EN = "PPE & Decontamination" } },
		{ id = "Consult2", name = { ID = "Ruang Periksa 2", EN = "Exam Room 2" } },
		{ id = "Vitals", name = { ID = "Tanda Vital, EKG & GDS", EN = "Vitals, ECG & Glucose" } },
		{ id = "Radiology", name = { ID = "Radiologi", EN = "Radiology" } },
		{ id = "Lab", name = { ID = "Laboratorium", EN = "Laboratory" } },
		{ id = "Consult3", name = { ID = "Ruang Periksa 3", EN = "Exam Room 3" } },
		{ id = "Consult4", name = { ID = "Ruang Periksa 4", EN = "Exam Room 4" } },
		{ id = "Consult5", name = { ID = "Ruang Periksa 5", EN = "Exam Room 5" } },
		{ id = "Consult6", name = { ID = "Ruang Periksa 6", EN = "Exam Room 6" } },
		{ id = "Consult7", name = { ID = "Ruang Periksa 7", EN = "Exam Room 7" } },
		{ id = "Consult8", name = { ID = "Ruang Periksa 8", EN = "Exam Room 8" } },
	},
}
