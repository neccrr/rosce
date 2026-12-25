--!strict
-- Interface text. Station text (steps, dialogue, feedback) is in Content/.

local Types = require(script.Parent.Types)

local strings: { [string]: Types.Text } = {
	appTitle = { ID = "OSCE Sim", EN = "OSCE Sim" },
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
