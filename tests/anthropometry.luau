local harness = require("./harness")

return function(test, equal)
	local context = harness.context()
	local Maths = context.require(harness.Shared.Logic.Anthropometry)

	test("BMI classes change at the Asia-Pacific boundaries", function()
		for bmi, class in
			{
				[18.4] = "underweight",
				[18.5] = "normal",
				[22.9] = "normal",
				[23] = "at_risk",
				[24.9] = "at_risk",
				[25] = "obese1",
				[29.9] = "obese1",
				[30] = "obese2",
				[41] = "obese2",
			}
		do
			equal(Maths.bmiClass(bmi), class, `BMI {bmi}`)
		end
	end)

	test("BMI is weight over height squared", function()
		equal(Maths.round(Maths.bmi(70, 175), 2), 22.86)
	end)

	test("waist-to-hip risk uses a cut-off for each sex", function()
		equal(Maths.whrRisk(0.94, "M"), "normal")
		equal(Maths.whrRisk(0.95, "M"), "raised")
		equal(Maths.whrRisk(0.79, "F"), "normal")
		equal(Maths.whrRisk(0.80, "F"), "raised")
	end)

	local boy = {
		height = { l = 1, m = 96.0889, s = 0.03858 },
		bmi = { l = -0.31, m = 15.5986, s = 0.07931 },
	}
	local MAN = { sex = "M", ageMonths = 36, growth = boy }

	test("z-scores reproduce the WHO table for boys of 36 months", function()
		for score, height in { [-3] = 85, [-2] = 88.7, [0] = 96.1, [2] = 103.5, [3] = 107.2 } do
			equal(Maths.round(Maths.zScore(height, boy.height), 1), score, `height {height}`)
		end
		for score, bmi in { [-2] = 13.4, [0] = 15.6, [1] = 16.9, [2] = 18.4, [3] = 20 } do
			equal(Maths.round(Maths.zScore(bmi, boy.bmi), 0), score, `BMI {bmi}`)
		end
	end)

	test("growth classes include or exclude their boundary as WHO defines them", function()
		local Reference = context.require(harness.Shared.Content.Reference.Anthropometry)
		equal(Maths.zClass(-3.01, Reference.heightForAge), "severe")
		equal(Maths.zClass(-3, Reference.heightForAge), "stunted")
		equal(Maths.zClass(-2, Reference.heightForAge), "normal")
		equal(Maths.zClass(3.01, Reference.heightForAge), "tall")
		equal(Maths.zClass(1, Reference.bmiForAge), "normal")
		equal(Maths.zClass(1.01, Reference.bmiForAge), "risk")
		equal(Maths.zClass(3.5, Reference.bmiForAge), "obese")
	end)

	local averages = { weight = 70, height = 175, waist = 80, hip = 95 }

	test("answers are accepted within tolerance only", function()
		equal(Maths.judge("avgWeight", 70.1, averages, MAN, {}).correct, true)
		equal(Maths.judge("avgWeight", 70.3, averages, MAN, {}).correct, false)
		equal(Maths.judge("bmi", 22.9, averages, MAN, {}).correct, true)
		equal(Maths.judge("bmi", 0.0022, averages, MAN, {}).correct, false)
		equal(Maths.judge("bmi", "22.9", averages, MAN, {}).correct, false)
		equal(Maths.judge("whr", 0.84, averages, MAN, {}).correct, true)
	end)

	test("no answer is right before anything was measured", function()
		for field in Maths.fields do
			if field == "ageMonths" then
				continue -- comes from the birth date, not from a measurement
			end
			equal(Maths.judge(field, "normal", {}, MAN, {}).correct, false, field)
		end
	end)

	test("a class that fits the player's own rounded BMI is accepted", function()
		local edge = { weight = 70.35, height = 175 } -- 22.97, which rounds to 23.0
		equal(Maths.judge("bmiClass", "at_risk", edge, MAN, {}).correct, true)
		equal(Maths.judge("bmiClass", "normal", edge, MAN, {}).correct, false)
		equal(Maths.judge("bmiClass", "normal", edge, MAN, { bmi = 22.9 }).correct, true)
		equal(Maths.judge("bmiClass", "underweight", edge, MAN, { bmi = 18 }).correct, false)
	end)
end
