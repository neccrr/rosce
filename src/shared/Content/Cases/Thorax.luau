-- PLACEHOLDER PATIENTS: names and details are made up. Replace them as you like.
-- `findings` replace the normal findings of the checklist; `answers` replace the
-- normal answers. Leave both out for a healthy patient.
return {
	{
		id = "thorax_01",
		patient = {
			name = "Budi Santoso",
			age = 45,
			sex = "M",
			job = { ID = "Pegawai kantor", EN = "Office worker" },
			address = "Solo",
			marital = { ID = "Menikah", EN = "Married" },
		},
		intro = {
			ID = "Pemeriksaan kesehatan rutin. Lakukan pemeriksaan fisik thorax anterior.",
			EN = "Routine check. Examine the front of the chest.",
		},
		data = {
			replies = {
				ask_complaint = {
					ID = "Tidak ada keluhan, hanya periksa rutin.",
					EN = "No complaints, just a check-up.",
				},
			},
		},
	},
	{
		id = "thorax_02",
		patient = {
			name = "Rina Kusuma",
			age = 52,
			sex = "F",
			job = { ID = "Pedagang", EN = "Shopkeeper" },
			address = "Sukoharjo",
			marital = { ID = "Janda", EN = "Widowed" },
		},
		intro = {
			ID = "Pasien sesak sejak seminggu. Lakukan pemeriksaan fisik thorax anterior.",
			EN = "Breathless for a week. Examine the front of the chest.",
		},
		data = {
			replies = {
				ask_complaint = {
					ID = "Saya sesak, dada kanan terasa berat.",
					EN = "I am breathless and my right chest feels heavy.",
				},
			},
			findings = {
				["Look:Chest"] = {
					ID = "Dada kanan tertinggal saat bernapas.",
					EN = "The right chest lags when breathing.",
				},
				["Expansion:Chest"] = {
					ID = "Pengembangan dada kanan tertinggal.",
					EN = "The right side expands less.",
				},
				["Fremitus:Chest"] = {
					ID = "Getaran di basal kanan menurun.",
					EN = "Vibration is reduced at the right base.",
				},
				["Percuss:ThoraxR5"] = { ID = "Redup.", EN = "Dull." },
				["Stethoscope:ThoraxR5"] = { ID = "Suara napas menurun.", EN = "Reduced breath sounds." },
				["Percuss:ThoraxR6"] = { ID = "Redup.", EN = "Dull." },
				["Stethoscope:ThoraxR6"] = { ID = "Suara napas menurun.", EN = "Reduced breath sounds." },
			},
			answers = {
				inspection_result = "asymmetric",
				palpation_result = "right_reduced",
				percussion_result = "right_dull",
				auscultation_result = "right_reduced",
			},
		},
	},
	{
		id = "thorax_03",
		patient = {
			name = "Dewi Lestari",
			age = 22,
			sex = "F",
			job = { ID = "Mahasiswi", EN = "Student" },
			address = "Surakarta",
			marital = { ID = "Belum menikah", EN = "Single" },
		},
		intro = {
			ID = "Pasien sesak dan mengi. Lakukan pemeriksaan fisik thorax anterior.",
			EN = "Breathless and wheezing. Examine the front of the chest.",
		},
		data = {
			replies = {
				ask_complaint = {
					ID = "Saya sesak dan napas berbunyi.",
					EN = "I am short of breath and wheezy.",
				},
			},
			findings = {
				["Look:Chest"] = {
					ID = "Napas cepat, tampak retraksi interkostal.",
					EN = "Fast breathing with chest retractions.",
				},
				["Stethoscope:ThoraxR1"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxR2"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxR3"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxR4"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxR5"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxR6"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxL1"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxL2"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxL3"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxL4"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxL5"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
				["Stethoscope:ThoraxL6"] = {
					ID = "Terdengar wheezing saat ekspirasi.",
					EN = "Wheeze on breathing out.",
				},
			},
			answers = { inspection_result = "retraction", auscultation_result = "wheeze" },
		},
	},
}
