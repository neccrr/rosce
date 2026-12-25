-- Works out how to do a checklist perfectly, for the tests that play a station.

local play = {}

local function each(value)
	return if type(value) == "table" then value else { value }
end

-- Every single action for one step, in the order the checklist wants.
function play.actions(step)
	local list
	for key, value in step.action do
		if type(value) == "table" then
			list = {}
			for _, entry in value do
				local copy = table.clone(step.action)
				copy[key] = entry
				table.insert(list, copy)
			end
		end
	end
	if list then
		return list
	end
	list = {}
	for _ = 1, step.times or 1 do
		local copy = table.clone(step.action)
		if copy.target == "OwnHands" then
			copy.tool = copy.tool or "HandRub"
		end
		table.insert(list, copy)
	end
	return list
end

-- The right answer to a field, from the case, the default, or the readings so far.
function play.solve(field, checklist, case, readings, Maths, Reference)
	local fixed = (case.data.answers or {})[field] or checklist.fields[field].default
	if fixed ~= nil then
		return fixed
	end
	local average = {}
	for key, list in readings do
		average[key] = Maths.average(list)
	end
	local averages =
		{ avgWeight = "weight", avgHeight = "height", avgWaist = "waist", avgHip = "hip", avgArm = "arm" }
	if averages[field] then
		return Maths.round(average[averages[field]], 1)
	end
	local growth = case.data.growth
	local bmi = average.weight and average.height and Maths.bmi(average.weight, average.height)
	local solvers = {
		bmi = function()
			return Maths.round(bmi, 1)
		end,
		bmiClass = function()
			return Maths.bmiClass(bmi)
		end,
		whr = function()
			return Maths.round(average.waist / average.hip, 2)
		end,
		whrRisk = function()
			return Maths.whrRisk(average.waist / average.hip, case.patient.sex)
		end,
		armRisk = function()
			return if Maths.round(average.arm, 1) < Reference.armCutoff then "raised" else "normal"
		end,
		ageMonths = function()
			return case.data.ageMonths
		end,
		heightForAge = function()
			return Maths.zClass(Maths.zScore(average.height, growth.height), Reference.heightForAge)
		end,
		bmiForAge = function()
			return Maths.zClass(Maths.zScore(bmi, growth.bmi), Reference.bmiForAge)
		end,
	}
	return solvers[field]()
end

play.each = each

return play
