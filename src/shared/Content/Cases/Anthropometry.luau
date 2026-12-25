-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `include` picks the parts of the checklist this case asks for. The numbers are the
-- patient's true values. `cards` are shown on the answer sheet.
return {
	{
		id = "anthro_01",
		patient = {
			name = "Budi Santoso",
			age = 45,
			sex = "M",
			job = { ID = "Pegawai kantor", EN = "Office worker" },
			address = "Solo",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Ukur berat dan tinggi badan, hitung IMT, lalu ukur rasio pinggang-panggul.",
			EN = "Measure weight and height, calculate the BMI, then the waist-to-hip ratio.",
		},
		data = {
			include = { "weight", "height", "bmi", "waist" },
			weightKg = 74.6,
			heightCm = 168.2,
			waistCm = 97.0,
			hipCm = 98.0,
		},
	},
	{
		id = "anthro_02",
		patient = {
			name = "Siti Rahmawati",
			age = 34,
			sex = "F",
			job = { ID = "Guru", EN = "Teacher" },
			address = "Klaten",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Wanita usia subur berencana hamil. Hitung IMT dan ukur LILA.",
			EN = "A woman planning a pregnancy. Calculate the BMI and measure the upper arm.",
		},
		data = {
			include = { "weight", "height", "bmi", "arm" },
			weightKg = 43.8,
			heightCm = 156.4,
			armCm = 22.4,
		},
	},
	{
		id = "anthro_03",
		patient = {
			name = "Alya (bayi)",
			age = 0,
			sex = "F",
			job = { ID = "Belum bekerja", EN = "None" },
			address = "Solo",
			marital = { ID = "Belum menikah", EN = "Single" },
			kind = "baby",
		},
		intro = {
			ID = "Bayi 5 bulan datang bersama ibunya. Ukur berat dan panjang badan.",
			EN = "A 5-month-old baby with her mother. Measure weight and length.",
		},
		data = {
			include = { "baby" },
			weightKg = 6.8,
			heightCm = 64.2,
			replies = {
				ask_name = { ID = "(Ibu) Namanya Alya, Dok.", EN = "(Mother) Her name is Alya." },
				ask_age = { ID = "(Ibu) Lima bulan.", EN = "(Mother) Five months." },
				ask_job = { ID = "(Ibu) Saya ibu rumah tangga.", EN = "(Mother) I am a housewife." },
				ask_marital = { ID = "(Ibu) Saya menikah.", EN = "(Mother) I am married." },
			},
		},
	},
	{
		id = "anthro_04",
		patient = {
			name = "Raka (anak)",
			age = 3,
			sex = "M",
			job = { ID = "Belum sekolah", EN = "Not at school yet" },
			address = "Karanganyar",
			marital = { ID = "Belum menikah", EN = "Single" },
			kind = "child",
		},
		intro = {
			ID = "Anak laki-laki, lahir 10-12-2023, diperiksa 22-12-2026. Nilai TB/U dan IMT/U.",
			EN = "A boy born 10-12-2023, seen on 22-12-2026. Assess height and BMI for age.",
		},
		data = {
			include = { "weight", "height", "child" },
			weightKg = 11.9,
			heightCm = 86.6,
			ageMonths = 36,
			replies = {
				ask_name = { ID = "(Ibu) Namanya Raka, Dok.", EN = "(Mother) His name is Raka." },
				ask_age = {
					ID = "(Ibu) Tiga tahun, lahir 10 Desember 2023.",
					EN = "(Mother) Three, born on 10 December 2023.",
				},
				ask_job = { ID = "(Ibu) Saya pedagang.", EN = "(Mother) I am a shopkeeper." },
				ask_marital = { ID = "(Ibu) Saya menikah.", EN = "(Mother) I am married." },
			},
			-- WHO L, M and S values for this sex and age.
			growth = {
				height = { l = 1, m = 96.0889, s = 0.03858 },
				bmi = { l = -0.31, m = 15.5986, s = 0.07931 },
			},
			cards = {
				{
					ID = "TB/U laki-laki 36 bulan (cm): −3 SD 85,0 | −2 SD 88,7 | −1 SD 92,4 | median 96,1 | +1 SD 99,8 | +2 SD 103,5 | +3 SD 107,2",
					EN = "Height for age, boys 36 months (cm): −3 SD 85.0 | −2 SD 88.7 | −1 SD 92.4 | median 96.1 | +1 SD 99.8 | +2 SD 103.5 | +3 SD 107.2",
				},
				{
					ID = "IMT/U laki-laki 36 bulan: −3 SD 12,4 | −2 SD 13,4 | −1 SD 14,4 | median 15,6 | +1 SD 16,9 | +2 SD 18,4 | +3 SD 20,0",
					EN = "BMI for age, boys 36 months: −3 SD 12.4 | −2 SD 13.4 | −1 SD 14.4 | median 15.6 | +1 SD 16.9 | +2 SD 18.4 | +3 SD 20.0",
				},
			},
		},
	},
}
