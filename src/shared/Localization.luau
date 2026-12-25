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
		ID = "Petunjuk aktif, tanpa batas waktu. Pilih satu stasiun.",
		EN = "Hints on, no timer. Pick one station.",
	},
	exam = { ID = "Ujian", EN = "Exam" },
	examInfo = {
		ID = "Dengan batas waktu, tanpa petunjuk. Semua stasiun berurutan.",
		EN = "Timer on, no hints. All stations in order.",
	},
	startExam = { ID = "Mulai ujian", EN = "Start exam" },
	comingSoon = { ID = "Segera hadir", EN = "Coming soon" },
	bestScore = { ID = "Skor ujian terbaik: %d%%", EN = "Best exam score: %d%%" },
	noScore = { ID = "Belum ada skor ujian", EN = "No exam score yet" },
	savingOff = {
		ID = "Penyimpanan skor tidak tersedia. Skor hanya berlaku selama sesi ini.",
		EN = "Score saving is unavailable. Scores last for this session only.",
	},
	loading = { ID = "Memuat...", EN = "Loading..." },

	stationCount = { ID = "Stasiun %d dari %d", EN = "Station %d of %d" },
	patientLine = { ID = "%s, %d tahun, %s", EN = "%s, %d years old, %s" },
	sexM = { ID = "laki-laki", EN = "male" },
	sexF = { ID = "perempuan", EN = "female" },
	noTimer = { ID = "Tanpa batas waktu", EN = "No timer" },
	ticks = { ID = "Centang penguji: %d", EN = "Examiner ticks: %d" },
	finishStation = { ID = "Selesai", EN = "Finish" },
	confirmFinish = { ID = "Yakin selesai?", EN = "Finish now?" },
	leave = { ID = "Keluar", EN = "Leave" },
	confirmLeave = { ID = "Yakin keluar?", EN = "Leave now?" },

	checklist = { ID = "Daftar tilik", EN = "Checklist" },
	critical = { ID = "KRITIS", EN = "CRITICAL" },
	nextHint = { ID = "Petunjuk", EN = "Hint" },
	tools = { ID = "Alat", EN = "Tools" },
	viewWhole = { ID = "Seluruh tubuh", EN = "Whole body" },
	viewTorso = { ID = "Dekat", EN = "Close-up" },
	talk = { ID = "Bicara", EN = "Talk" },
	readings = { ID = "Hasil ukur", EN = "Readings" },
	worksheet = { ID = "Lembar kerja", EN = "Worksheet" },
	noReadings = {
		ID = "Belum ada hasil. Pilih alat, lalu klik pasien atau alat ukur.",
		EN = "No readings yet. Pick a tool, then click the patient or the equipment.",
	},
	save = { ID = "Simpan", EN = "Save" },
	saved = { ID = "Tersimpan", EN = "Saved" },
	notNumber = { ID = "Isi dengan angka", EN = "Enter a number" },

	statusCorrect = { ID = "Benar.", EN = "Correct." },
	statusOutOfOrder = {
		ID = "Langkah ini dilakukan terlalu awal. Poin dikurangi.",
		EN = "That step came too early. Points are reduced.",
	},
	statusRepeat = { ID = "Langkah ini sudah dilakukan.", EN = "You have already done that step." },
	statusWrong = {
		ID = "Tidak sesuai langkah mana pun. Coba lagi.",
		EN = "That does not match a step. Try again.",
	},
	statusNoted = { ID = "Dicatat.", EN = "Noted." },
	pickTarget = {
		ID = "%s dipilih. Klik titik pada pasien atau alat.",
		EN = "%s selected. Click a point on the patient or the equipment.",
	},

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
	backToLobby = { ID = "Kembali ke lobi", EN = "Back to lobby" },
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
