-- Does every case of every station perfectly, step by step, on the server's own logic.

local harness = require("./harness")
local play = require("./play")

return function(test, equal)
	local context = harness.context()
	local Config = context.require(harness.Shared.Config)
	local ContentIndex = context.require(harness.Shared.Logic.ContentIndex)
	local Maths = context.require(harness.Shared.Logic.Anthropometry)
	local Reference = context.require(harness.Shared.Content.Reference.Anthropometry)
	local Skeleton = context.require(harness.Shared.Body.Skeleton)
	local StationRun = context.require(harness.Server.StationRun)

	local function random(min, max)
		return min + math.random() * (max - min)
	end

	for _, station in Config.stationOrder do
		for _, case in ContentIndex.cases(station) do
			test(`{case.id} can be done perfectly`, function()
				local run = StationRun.new(station, case, "Practice", random, 0)
				local readings = {}
				for _, step in run.checklist.steps do
					for _, action in play.actions(step) do
						if action.type == "Answer" then
							action.value = play.solve(
								action.field,
								run.checklist,
								case,
								run.state.readings,
								Maths,
								Reference
							)
						end
						local result = run:perform(action)
						local detail = if result.message then result.message.EN else ""
						equal(
							result.status,
							"correct",
							`{step.id} ({action.target or action.choice or ""}) {detail}`
						)
						if result.reading then
							table.insert(readings, result.reading.value)
						end
					end
				end
				local card = run:finish(60, false)
				equal(card.percent, 100)
				equal(card.flagged, 0)
			end)
		end
	end

	test("every movement has an animation", function()
		for _, station in Config.stationOrder do
			for joint, movements in ContentIndex.checklist(station).rom or {} do
				for _, movement in movements do
					assert(Skeleton.swings[`{joint}:{movement.id}`], `{joint}:{movement.id}`)
				end
			end
		end
	end)

	test("a limited joint and a skipped order are noticed", function()
		local case = ContentIndex.cases("UpperLimb")[2]
		local run = StationRun.new("UpperLimb", case, "Practice", random, 0)
		local result =
			run:perform({ type = "MoveJoint", joint = "Shoulder", movement = "FlexExt", style = "Passive" })
		equal(result.limited, true)
		equal(result.status, "outOfOrder")
	end)

	test("equipment refuses to work without the patient on it", function()
		local case = ContentIndex.cases("Anthropometry")[1]
		local run = StationRun.new("Anthropometry", case, "Exam", random, 0)
		local result = run:perform({ type = "UseTool", tool = "Hand", target = "ScaleDisplay" })
		equal(result.status, "blocked")
		equal(#run.checklist.steps > 10, true)
	end)

	test("sterile gloves stay in the pack until it is opened, and nothing unworn comes off", function()
		local run = StationRun.new("PPE", ContentIndex.cases("PPE")[1], "Practice", random, 0)
		equal(run:perform({ type = "Equip", item = "Gloves" }).status, "blocked")
		equal(run:perform({ type = "Remove", item = "Mask" }).status, "blocked")
	end)
end
