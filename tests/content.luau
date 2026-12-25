local harness = require("./harness")

return function(test, equal)
	local context = harness.context()
	local Config = context.require(harness.Shared.Config)
	local ContentIndex = context.require(harness.Shared.Logic.ContentIndex)
	local ContentValidator = context.require(harness.Shared.Logic.ContentValidator)
	local Localization = context.require(harness.Shared.Localization)

	for _, station in Config.stationOrder do
		test(`{station} content has no mistakes`, function()
			equal(table.concat(ContentValidator.station(station), "\n"), "")
			equal(#ContentIndex.cases(station) >= 3, true, "at least 3 cases")
		end)
	end

	-- Edits a fresh copy of the content and returns what the validator says.
	local function problemsWith(change)
		local fresh = harness.context()
		change(
			fresh.require(harness.Shared.Content.Checklists.Thorax),
			fresh.require(harness.Shared.Content.Cases.Thorax)
		)
		return table.concat(fresh.require(harness.Shared.Logic.ContentValidator).station("Thorax"), "\n")
	end

	test("content mistakes are named with their step or case", function()
		local function add(list, step)
			step.text = step.text or { ID = "x", EN = "x" }
			table.insert(list.sections[1].steps, step)
		end
		local say = { type = "Say", choice = "greet" }
		local mistakes = {
			['step "extra": text needs ID and EN text'] = function(list)
				add(list, { id = "extra", text = { ID = "x" }, action = say })
			end,
			['step "extra": after names "identiti", which is not a step'] = function(list)
				add(list, { id = "extra", action = say, after = { "identiti" } })
			end,
			['step "extra": its action is impossible'] = function(list)
				add(list, { id = "extra", action = { type = "Say", choice = "hello" } })
			end,
			['step "extra": this id is used twice'] = function(list)
				add(list, { id = "extra", action = say })
				add(list, { id = "extra", action = say })
			end,
			['step "extra": points must be a number above 0'] = function(list)
				add(list, { id = "extra", action = say, points = "2" })
			end,
			["after goes round in a circle"] = function(list)
				add(list, { id = "one", action = say, after = { "two" } })
				add(list, { id = "two", action = say, after = { "one" } })
			end,
			['"gret" is not a step in Common.luau'] = function(list)
				table.insert(list.sections[1].steps, "gret")
			end,
			['answer "percussion_result" is not one of the options'] = function(_, cases)
				cases[1].data.answers = { percussion_result = "loud" }
			end,
			['reply "ask_name" does not match a line'] = function(_, cases)
				cases[1].data.replies.ask_name = { ID = "x" }
			end,
			['finding "Look:Chst" needs a known place'] = function(_, cases)
				cases[1].data.findings = { ["Look:Chst"] = { ID = "x", EN = "x" } }
			end,
		}
		for expected, change in mistakes do
			local problems = problemsWith(change)
			assert(string.find(problems, expected, 1, true), `wanted "{expected}", got "{problems}"`)
		end
	end)

	test("interface text exists in both languages with the same placeholders", function()
		for key, text in Localization.strings do
			for _, language in Localization.languages do
				assert(text[language] and text[language] ~= "", `{key} has no {language} text`)
			end
			local function placeholders(value)
				local found = {}
				for item in string.gmatch(value, "%%[%%sd]") do
					table.insert(found, item)
				end
				return table.concat(found)
			end
			equal(placeholders(text.ID), placeholders(text.EN), key)
		end
	end)
end
