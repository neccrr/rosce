--!strict
-- Interface text. Station text (steps, dialogue, feedback) is in Content/.

local Types = require(script.Parent.Types)

local strings: { [string]: Types.Text } = {
	appTitle = { ID = "RS OSCE Sim", EN = "OSCE Sim Hospital" },
	appSubtitle = {
		ID = "Latihan ujian keterampilan klinis",
		EN = "Clinical skills exam practice",
	},
	switchLanguage = { ID = "English", EN = "Bahasa Indonesia" },

	practice = { ID = "Latihan", EN = "Practice" },
	practiceInfo = {
		ID = "Petunjuk aktif, tanpa batas waktu. Pilih stasiun, lalu jalan ke ruangnya.",
		EN = "Hints on, no timer. Pick a station and walk there.",
	},
	exam = { ID = "Ujian", EN = "Exam" },
	examInfo = {
		ID = "Dengan batas waktu, tanpa petunjuk. Semua ruang berurutan. Waktu mulai saat kamu menemui penguji.",
		EN = "Timer on, no hints. All rooms in order. The clock starts when you meet the examiner.",
	},
	startExam = { ID = "Mulai ujian", EN = "Start exam" },
	comingSoon = { ID = "Tidak tersedia", EN = "Unavailable" },
	bestScore = { ID = "Skor ujian terbaik: %d%%", EN = "Best exam score: %d%%" },
	noScore = { ID = "Belum ada skor ujian", EN = "No exam score yet" },
	savingOff = {
		ID = "Penyimpanan skor tidak tersedia. Skor hanya berlaku selama sesi ini.",
		EN = "Score saving is unavailable. Scores last for this session only.",
	},
	loading = { ID = "Memuat...", EN = "Loading..." },

	stationCount = { ID = "Stasiun %d dari %d", EN = "Station %d of %d" },
	noTimer = { ID = "Latihan", EN = "Practice" },
	ticks = { ID = "Centang: %d", EN = "Ticks: %d" },
	menu = { ID = "Menu", EN = "Menu" },
	close = { ID = "Tutup", EN = "Close" },
	finishStation = { ID = "Selesai", EN = "Finish" },
	confirmFinish = { ID = "Yakin selesai?", EN = "Finish now?" },
	leave = { ID = "Keluar", EN = "Leave" },
	confirmLeave = { ID = "Yakin keluar?", EN = "Leave now?" },

	-- Walking around
	welcome = {
		ID = "Buka Menu, atau datangi resepsionis, untuk memilih stasiun.",
		EN = "Open the Menu, or walk up to the receptionist, to pick a station.",
	},
	goToRoom = {
		ID = "Jalan ke Ruang %d: %s, lalu temui penguji.",
		EN = "Walk to Room %d: %s, then meet the examiner.",
	},
	roomLabel = { ID = "Ruang %d", EN = "Room %d" },
	promptReception = { ID = "Pilih stasiun", EN = "Pick a station" },
	receptionist = { ID = "Resepsionis", EN = "Receptionist" },
	promptBegin = { ID = "Mulai stasiun", EN = "Start the station" },
	promptPractice = { ID = "Latihan di sini", EN = "Practise here" },
	promptAnswers = { ID = "Isi lembar jawaban", EN = "Fill in answers" },
	examiner = { ID = "Penguji", EN = "Examiner" },
	promptTalk = { ID = "Bicara", EN = "Talk" },
	patient = { ID = "Pasien", EN = "Patient" },
	promptWash = { ID = "Cuci tangan", EN = "Wash hands" },
	sink = { ID = "Wastafel", EN = "Sink" },
	handRub = { ID = "Handrub", EN = "Hand rub" },

	-- Station
	checklist = { ID = "Daftar tilik", EN = "Checklist" },
	critical = { ID = "KRITIS", EN = "CRITICAL" },
	nextHint = { ID = "Petunjuk", EN = "Hint" },
	allDone = { ID = "Semua langkah selesai. Tekan Selesai.", EN = "All steps done. Press Finish." },
	talk = { ID = "Bicara", EN = "Talk" },
	notes = { ID = "Catatan", EN = "Notes" },
	answers = { ID = "Jawaban", EN = "Answers" },
	joint = { ID = "Pilih gerakan", EN = "Choose a movement" },
	toExaminer = { ID = "Ke penguji", EN = "To the examiner" },
	topic_opening = { ID = "Pembukaan", EN = "Opening" },
	topic_identity = { ID = "Identitas", EN = "Identity" },
	topic_illness = { ID = "Keluhan", EN = "Complaint" },
	topic_past = { ID = "Riwayat dahulu", EN = "Past history" },
	topic_family = { ID = "Keluarga", EN = "Family" },
	topic_social = { ID = "Sosial", EN = "Social" },
	topic_explain = { ID = "Penjelasan", EN = "Explain" },
	topic_position = { ID = "Posisi", EN = "Position" },
	topic_closing = { ID = "Penutup", EN = "Closing" },
	topic_wash = { ID = "Cuci tangan", EN = "Hand wash" },
	noReadings = {
		ID = "Belum ada catatan. Temuan dan hasil ukur muncul di sini.",
		EN = "Nothing noted yet. Findings and readings appear here.",
	},
	noAnswers = { ID = "Stasiun ini tidak memakai lembar jawaban.", EN = "This station has no answer sheet." },
	save = { ID = "Simpan", EN = "Save" },
	saved = { ID = "Tersimpan", EN = "Saved" },
	notNumber = { ID = "Isi dengan angka", EN = "Enter a number" },
	takeOff = { ID = "Lepas %s", EN = "Take off %s" },
	findTools = { ID = "Ambil alat di troli", EN = "Pick up tools from the trolley" },
	pickedUp = {
		ID = "%s diambil. Klik titik pada pasien.",
		EN = "%s picked up. Click a point on the patient.",
	},
	pickTarget = {
		ID = "%s dipilih. Klik titik pada pasien.",
		EN = "%s selected. Click a point on the patient.",
	},
	pickJoint = {
		ID = "%s dipilih. Klik sendi pada pasien.",
		EN = "%s selected. Click a joint on the patient.",
	},

	statusCorrect = { ID = "Benar.", EN = "Correct." },
	statusOutOfOrder = {
		ID = "Langkah ini dilakukan terlalu awal. Poin dikurangi.",
		EN = "That step came too early. Points are reduced.",
	},
	statusRepeat = { ID = "Sudah dilakukan.", EN = "Already done." },
	statusWrong = {
		ID = "Tidak ada di daftar tilik.",
		EN = "Not on the checklist.",
	},
	statusNoted = { ID = "Dicatat.", EN = "Noted." },

	scoreCard = { ID = "Kartu skor", EN = "Score card" },
	timeUp = { ID = "Waktu habis", EN = "Time is up" },
	timeUsed = { ID = "Waktu terpakai", EN = "Time used" },
	stepsDone = { ID = "Langkah selesai", EN = "Steps done" },
	stepsMissed = { ID = "Langkah belum tepat", EN = "Steps missed" },
	criticalFlags = { ID = "Langkah kritis bermasalah", EN = "Critical step flags" },
	newBest = { ID = "Skor terbaik baru!", EN = "New best score!" },
	needsWork = { ID = "Perlu diperbaiki", EN = "To improve" },
	doneWell = { ID = "Sudah dilakukan", EN = "Done" },
	rowOutOfOrder = { ID = "Urutan salah", EN = "Out of order" },
	rowPartial = { ID = "%d dari %d kali", EN = "%d of %d times" },
	rowIncorrect = { ID = "Jawaban salah", EN = "Wrong answer" },
	rowMissed = { ID = "Terlewat", EN = "Missed" },
	rowDone = { ID = "Selesai", EN = "Done" },
	rowLate = { ID = "Terlambat", EN = "Done late" },
	yourAnswer = { ID = "Jawabanmu: %s. Seharusnya: %s.", EN = "Your answer: %s. Expected: %s." },
	nextStation = { ID = "Stasiun berikutnya", EN = "Next station" },
	seeReport = { ID = "Lihat laporan", EN = "See full report" },
	tryAgain = { ID = "Ulangi", EN = "Try again" },
	backToLobby = { ID = "Selesai", EN = "Done" },
	examReport = { ID = "Laporan ujian", EN = "Exam report" },
	overall = { ID = "Nilai keseluruhan", EN = "Overall score" },

	-- Clinic shifts
	academicMode = { ID = "Mode Akademik / OSCE", EN = "Academic / OSCE mode" },
	chooseDepartment = { ID = "Pilih departemen", EN = "Choose a department" },
	chooseShift = { ID = "Pilih shift", EN = "Choose a shift" },
	startShift = { ID = "Mulai Shift", EN = "Start Shift" },
	openDepartments = { ID = "Pasien campuran, %d dari %d terbuka", EN = "Mixed patients, %d of %d open" },
	opensAt = { ID = "Terbuka di pangkat %s (%d XP)", EN = "Opens at %s (%d XP)" },
	clinic = { ID = "Shift Rumah Sakit", EN = "Hospital Shifts" },
	osce = { ID = "Latihan OSCE", EN = "OSCE practice" },
	shift_Morning = { ID = "Shift Pagi", EN = "Morning shift" },
	shift_Emergency = { ID = "Shift IGD", EN = "Emergency shift" },
	shift_Endless = { ID = "Tanpa Henti", EN = "Endless" },
	shiftInfo_Morning = { ID = "%d pasien, tanpa batas waktu", EN = "%d patients, no time limit" },
	shiftInfo_Emergency = {
		ID = "%d pasien, banyak yang gawat, ada batas waktu",
		EN = "%d patients, many urgent, timed",
	},
	shiftInfo_Endless = { ID = "Sampai %d pasien gagal ditangani", EN = "Until %d patients go wrong" },
	disclaimer = {
		ID = "Untuk simulasi & edukasi — bukan pengganti nasihat medis profesional.",
		EN = "For simulation and education only. Not a substitute for professional medical advice.",
	},
	rankLine = { ID = "%s · %d XP · %d koin", EN = "%s · %d XP · %d coins" },
	plusCoins = { ID = "+%d koin", EN = "+%d coins" },
	patientOf = { ID = "Pasien %d/%d", EN = "Patient %d/%d" },
	patientLives = { ID = "Pasien %d", EN = "Patient %d" },
	confirmLeaveShift = {
		ID = "Tekan sekali lagi untuk keluar dari shift.",
		EN = "Press again to leave the shift.",
	},
	resultReady = { ID = "Hasil baru di chart pasien.", EN = "New result in the patient's chart." },

	stage_Registration = { ID = "Pendaftaran", EN = "Registration" },
	stage_Protection = { ID = "APD", EN = "Protection" },
	stage_Anamnesis = { ID = "Anamnesis", EN = "History" },
	stage_Workup = { ID = "Pemeriksaan", EN = "Tests" },
	stage_Treatment = { ID = "Terapi", EN = "Treatment" },
	stage_Decontamination = { ID = "Dekontaminasi", EN = "Decontamination" },

	goalCall = { ID = "Panggil pasien di resepsionis", EN = "Call the patient at reception" },
	goalProtect = { ID = "Pakai APD di %s", EN = "Put on protection in %s" },
	goalAsk = { ID = "Tanyai pasien di %s", EN = "Talk to the patient in %s" },
	goalOrder = { ID = "Pilih pemeriksaan di %s", EN = "Choose tests in %s" },
	goalExamine = { ID = "Lakukan pemeriksaan di %s", EN = "Do the test in %s" },
	goalWait = { ID = "Menunggu hasil laboratorium", EN = "Waiting for the laboratory" },
	goalTreat = { ID = "Tentukan diagnosis dan terapi di %s", EN = "Diagnose and treat in %s" },
	goalDecon = { ID = "Lepas APD di %s", EN = "Take off protection in %s" },

	promptCall = { ID = "Panggil", EN = "Call" },
	promptChart = { ID = "Buka chart", EN = "Open chart" },
	promptGear = { ID = "Buka APD", EN = "Open equipment" },
	promptTest = { ID = "Lakukan", EN = "Do the test" },

	tab_profile = { ID = "Profil & Anamnesis", EN = "Profile & History" },
	tab_orders = { ID = "Order Pemeriksaan", EN = "Order Tests" },
	tab_treatment = { ID = "Diagnosis & Terapi", EN = "Diagnosis & Treatment" },
	ageSex = { ID = "%d tahun, %s", EN = "%d years old, %s" },
	sexM = { ID = "laki-laki", EN = "male" },
	sexF = { ID = "perempuan", EN = "female" },
	askPatient = { ID = "Tanya pasien", EN = "Ask the patient" },
	chooseTests = { ID = "Pemeriksaan", EN = "Tests" },
	chooseTestsInfo = {
		ID = "Pilih hanya yang membantu diagnosis. Yang tidak perlu mengurangi nilai.",
		EN = "Pick only what helps the diagnosis. Unneeded tests cost points.",
	},
	orderGo = { ID = "Dipesan", EN = "Ordered" },
	orderWait = { ID = "Diproses", EN = "Processing" },
	orderDone = { ID = "Selesai", EN = "Done" },
	placeOrder = { ID = "Pesan", EN = "Order" },
	cancelOrder = { ID = "Batalkan", EN = "Cancel" },
	gearNeeded = { ID = "Protokol APD wajib: risiko menular lewat udara", EN = "PPE required: airborne risk" },
	gearNotNeeded = {
		ID = "Kewaspadaan standar, tanpa APD khusus",
		EN = "Standard precautions, no special PPE",
	},
	results = { ID = "Hasil", EN = "Results" },
	noResults = { ID = "Belum ada pemeriksaan.", EN = "No tests yet." },
	goTo = { ID = "Lakukan di %s.", EN = "Do it in %s." },
	labWorking = { ID = "Sampel sedang diproses di %s.", EN = "The sample is being processed in %s." },
	openFilm = { ID = "Buka gambar", EN = "Open the picture" },
	openEcg = { ID = "Buka EKG lengkap", EN = "Open the full ECG" },
	back = { ID = "Kembali", EN = "Back" },
	vital_pressure = { ID = "TD", EN = "BP" },
	vital_pulse = { ID = "Nadi", EN = "Pulse" },
	vital_breaths = { ID = "Napas", EN = "Resp" },
	vital_temperature = { ID = "Suhu", EN = "Temp" },
	vital_oxygen = { ID = "SpO2", EN = "SpO2" },
	vital_weight = { ID = "Berat", EN = "Weight" },
	patientAnswers = { ID = "Jawaban pasien", EN = "The patient's answers" },
	noneAsked = {
		ID = "Ketuk pertanyaan di kiri. Tanyakan paling sedikit %d, pilih yang mengarah ke diagnosis.",
		EN = "Tap a question on the left. Ask at least %d, and choose those that point to a diagnosis.",
	},
	allAsked = { ID = "Semua sudah ditanyakan.", EN = "Everything has been asked." },
	plan = { ID = "Rencana & dosis", EN = "Plan & dose" },
	planEmpty = {
		ID = "Pilih terapi. Dosis atau langkah yang perlu diisi akan muncul di sini.",
		EN = "Choose a treatment. Any dose or steps to fill in will appear here.",
	},
	planSimple = { ID = "Tidak ada dosis yang perlu dihitung.", EN = "There is no dose to work out." },
	completePlan = { ID = "Lengkapi rencana di atas.", EN = "Complete the plan above." },
	checklistInfo = {
		ID = "Pilih hanya langkah yang dibutuhkan pasien ini.",
		EN = "Choose only the steps this patient needs.",
	},
	searchTreatment = { ID = "Cari diagnosis atau terapi", EN = "Search" },
	everyDepartment = { ID = "Semua", EN = "All" },
	diagnosis = { ID = "Diagnosis", EN = "Diagnosis" },
	therapy = { ID = "Terapi", EN = "Treatment" },
	weightIs = { ID = "Berat badan: %s kg", EN = "Body weight: %s kg" },
	weightUnknown = {
		ID = "Berat badan belum diukur. Pesan Timbang & TTV dulu.",
		EN = "Body weight not measured. Order Weight & vitals first.",
	},
	tabletsADay = { ID = "Fase intensif: %d tablet per hari", EN = "Intensive phase: %d tablets a day" },
	openTests = { ID = "Masih ada pemeriksaan yang terbuka.", EN = "A test is still open." },
	pickBoth = { ID = "Lengkapi diagnosis dan terapi.", EN = "Choose a diagnosis and a treatment." },
	readyToTreat = { ID = "Keputusan ini tidak bisa diubah.", EN = "This decision is final." },
	confirmTreat = { ID = "Konfirmasi & Tangani", EN = "Confirm & Treat" },

	washHands = { ID = "Cuci Tangan", EN = "Wash hands" },
	gearOn = { ID = "Pakai APD", EN = "Put on protection" },
	gearOnInfo = { ID = "Ketuk sesuai urutan yang benar.", EN = "Tap in the right order." },
	gearOff = { ID = "Lepas APD", EN = "Take off protection" },
	gearOffInfo = {
		ID = "Ketuk sesuai urutan melepas yang benar.",
		EN = "Tap in the right order for taking it off.",
	},

	row_protection = { ID = "APD", EN = "Protection" },
	row_history = { ID = "Anamnesis", EN = "History" },
	row_orders = { ID = "Pilihan pemeriksaan", EN = "Choice of tests" },
	row_diagnosis = { ID = "Diagnosis", EN = "Diagnosis" },
	row_therapy = { ID = "Terapi", EN = "Treatment" },
	row_dose = { ID = "Dosis & langkah", EN = "Dose & steps" },
	patientWell = { ID = "Ditangani dengan tepat", EN = "Treated correctly" },
	patientNot = { ID = "Belum ditangani dengan tepat", EN = "Not treated correctly" },
	patientLost = { ID = "Ditangani dokter lain", EN = "Taken over by another doctor" },
	toImprove = { ID = "Perlu diperbaiki", EN = "To improve" },
	takeaway = { ID = "Pelajaran", EN = "Takeaway" },
	continue = { ID = "Lanjut", EN = "Continue" },
	shiftReport = { ID = "Rapor shift", EN = "Shift report" },
	reportFacts = {
		ID = "%d dari %d pasien tepat · beruntun terbaik %d",
		EN = "%d of %d patients right · best streak %d",
	},
	stage_Team = { ID = "Tim", EN = "Team" },
	goalTeam = { ID = "Bagianmu selesai. Tim masih melepas APD", EN = "You are done. Your team is finishing" },
	promptClaim = { ID = "Pakai ruang ini", EN = "Claim this room" },
	promptDecorate = { ID = "Hias ruangku", EN = "Decorate my room" },
	role_Doctor = { ID = "Dokter", EN = "Doctor" },
	role_Nurse = { ID = "Perawat", EN = "Nurse" },
	doctorDecides = { ID = "Dokter tim yang memutuskan.", EN = "The team's doctor decides." },
	waitingTeam = { ID = "Menunggu tim", EN = "Waiting for the team" },
	teamBonus = { ID = "Bonus tim +%d%%", EN = "Team bonus +%d%%" },

	caseBook = { ID = "Buku Kasus", EN = "Case Book" },
	codexInfo = {
		ID = "Tangani pasien dengan tepat untuk membuka halamannya. Pilih halaman yang terbuka untuk mengulang materinya.",
		EN = "Treat a patient correctly to open their page. Choose an open page to review it.",
	},
	pageClosed = { ID = "Belum terbuka", EN = "Not open yet" },
	pageHalf = {
		ID = "Belum pernah kamu tangani dengan tepat.",
		EN = "You have not treated this one correctly yet.",
	},
	bestResult = { ID = "Terbaik %d%%", EN = "Best %d%%" },
	keyQuestions = { ID = "Pertanyaan kunci", EN = "Key questions" },
	neededTests = { ID = "Pemeriksaan yang perlu", EN = "Tests needed" },

	joinTeam = { ID = "Gabung Tim", EN = "Join a Team" },
	teamInfo = {
		ID = "Bantu shift dokter lain sebagai perawat. Kalau pasien ditangani bersama, XP dan koin naik %d%%.",
		EN = "Help another doctor's shift as a nurse. XP and coins go up by %d%% when you treat a patient together.",
	},
	noTeams = {
		ID = "Belum ada shift yang bisa diikuti. Mulai shift sendiri, lalu teman bisa bergabung.",
		EN = "There is no shift to join yet. Start your own, and friends can join you.",
	},
	askToJoin = { ID = "Minta gabung", EN = "Ask to join" },
	asked = { ID = "Menunggu", EN = "Waiting" },
	wantsToJoin = { ID = "%s ingin membantu shift ini", EN = "%s wants to help with this shift" },
	accept = { ID = "Terima", EN = "Accept" },
	decline = { ID = "Nanti dulu", EN = "Not now" },

	myRoom = { ID = "Ruangku", EN = "My Room" },
	roomInfo = {
		ID = "Pilih ruang periksa untuk dihias. Gratis, dan jadi milikmu selama kamu bermain.",
		EN = "Claim an exam room to decorate. It is free, and yours for as long as you play.",
	},
	claimRoom = { ID = "Pakai ruang kosong", EN = "Claim a free room" },
	roomsFull = { ID = "Semua ruang sedang dipakai.", EN = "Every room is taken." },
	putThere = { ID = "Pasang", EN = "Use" },
	takeAway = { ID = "Lepas", EN = "Remove" },

	settings = { ID = "Pengaturan", EN = "Settings" },
	volume_master = { ID = "Utama", EN = "Master" },
	volume_effects = { ID = "Efek", EN = "Effects" },
	volume_ambience = { ID = "Suasana dan musik", EN = "Ambience and music" },
	off = { ID = "Mati", EN = "Off" },
	endShift = { ID = "Selesai", EN = "Finish" },
}

local Localization = {}

Localization.languages = { "ID", "EN" }
Localization.strings = strings

function Localization.pick(text: Types.Text, language: string): string
	return if language == "EN" then text.EN else text.ID
end

function Localization.get(key: string, language: string, ...: any): string
	local text = strings[key]
	assert(text, `Missing interface text "{key}"`)
	local picked = Localization.pick(text, language)
	return if select("#", ...) > 0 then string.format(picked, ...) else picked
end

return Localization
