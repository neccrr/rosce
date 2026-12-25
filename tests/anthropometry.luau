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
				[23] = "overweight",
				[24.9] = "overweight",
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
		equal(Maths.whrRisk(0.89, "M"), "normal")
		equal(Maths.whrRisk(0.90, "M"), "raised")
		equal(Maths.whrRisk(0.84, "F"), "normal")
		equal(Maths.whrRisk(0.85, "F"), "raised")
	end)

	local averages = { weight = 70, height = 175, waist = 80, hip = 95 }

	test("answers are accepted within tolerance only", function()
		equal(Maths.judge("avgWeight", 70.1, averages, "M", {}).correct, true)
		equal(Maths.judge("avgWeight", 70.3, averages, "M", {}).correct, false)
		equal(Maths.judge("bmi", 22.9, averages, "M", {}).correct, true)
		equal(Maths.judge("bmi", 0.0022, averages, "M", {}).correct, false)
		equal(Maths.judge("bmi", "22.9", averages, "M", {}).correct, false)
		equal(Maths.judge("whr", 0.84, averages, "M", {}).correct, true)
	end)

	test("no answer is right before anything was measured", function()
		for field in Maths.fields do
			equal(Maths.judge(field, "normal", {}, "M", {}).correct, false, field)
		end
	end)

	test("a class that fits the player's own rounded BMI is accepted", function()
		local edge = { weight = 70.35, height = 175 } -- 22.97, which rounds to 23.0
		equal(Maths.judge("bmiClass", "overweight", edge, "M", {}).correct, true)
		equal(Maths.judge("bmiClass", "normal", edge, "M", {}).correct, false)
		equal(Maths.judge("bmiClass", "normal", edge, "M", { bmi = 22.9 }).correct, true)
		equal(Maths.judge("bmiClass", "underweight", edge, "M", { bmi = 18 }).correct, false)
	end)
end
