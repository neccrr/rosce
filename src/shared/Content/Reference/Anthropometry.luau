-- PLACEHOLDER CONTENT: check these against your faculty's tables.
return {
	-- Asia-Pacific BMI classes (kg/m2), lowest first. `below` is the first value
	-- that no longer belongs to the class; the last class has none.
	bmiClasses = {
		{ id = "underweight", below = 18.5, text = { ID = "Berat badan kurang", EN = "Underweight" } },
		{ id = "normal", below = 23, text = { ID = "Normal", EN = "Normal" } },
		{ id = "overweight", below = 25, text = { ID = "Berat badan lebih", EN = "Overweight" } },
		{ id = "obese1", below = 30, text = { ID = "Obesitas I", EN = "Obese I" } },
		{ id = "obese2", text = { ID = "Obesitas II", EN = "Obese II" } },
	},

	-- Waist-to-hip ratio at or above which the risk is raised.
	whrCutoff = { M = 0.90, F = 0.85 },
	whrRisks = {
		{ id = "normal", text = { ID = "Tidak meningkat", EN = "Not raised" } },
		{ id = "raised", text = { ID = "Meningkat", EN = "Raised" } },
	},

	-- What the player feels when palpating each point.
	palpation = {
		LowestRib = {
			ID = "Teraba tepi tulang yang keras: batas bawah iga terakhir.",
			EN = "You feel a firm bony edge: the lower border of the last rib.",
		},
		IliacCrest = {
			ID = "Teraba puncak tulang panggul: krista iliaka.",
			EN = "You feel the top of the hip bone: the iliac crest.",
		},
		Navel = { ID = "Teraba dinding perut yang lunak.", EN = "You feel the soft abdominal wall." },
	},

	-- What each reading is called in the player's notes.
	readingLabels = {
		ScalePlatform = { ID = "Berat", EN = "Weight" },
		HeadBar = { ID = "Tinggi", EN = "Height" },
		LowestRib = { ID = "Perut, setinggi iga terakhir", EN = "Abdomen, at the last rib" },
		WaistMidpoint = {
			ID = "Perut, antara iga dan tulang panggul",
			EN = "Abdomen, between rib and hip bone",
		},
		Navel = { ID = "Perut, setinggi pusar", EN = "Abdomen, at the navel" },
		IliacCrest = { ID = "Perut, setinggi krista iliaka", EN = "Abdomen, at the iliac crest" },
		HipWidest = { ID = "Panggul, bagian terlebar", EN = "Hips, widest part" },
		UpperThigh = { ID = "Paha atas", EN = "Upper thigh" },
		ArmNearShoulder = { ID = "Lengan atas, dekat bahu", EN = "Upper arm, near the shoulder" },
		ArmMidpoint = { ID = "Lengan atas, titik tengah", EN = "Upper arm, midpoint" },
		ArmNearElbow = { ID = "Lengan atas, dekat siku", EN = "Upper arm, near the elbow" },
	},
}
