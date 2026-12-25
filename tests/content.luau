local harness = require("./harness")

return function(test, equal)
	local context = harness.context()
	local Config = context.require(harness.Shared.Config)
	local ContentIndex = context.require(harness.Shared.Logic.ContentIndex)
	local ContentValidator = context.require(harness.Shared.Logic.ContentValidator)
	local Localization = context.require(harness.Shared.Localization)

	local function problemsWith(change)
		local fresh = harness.context().require(harness.Shared.Content.Checklists.Anthropometry)
		change(fresh)
		return table.concat(
			ContentValidator.checklist("Anthropometry", fresh, ContentIndex.answerFields.Anthropometry),
			"\n"
		)
	end

	for _, station in Config.stationOrder do
		local content = ContentIndex.get(station)
		if not content then
			continue
		end
		test(`{station} content has no mistakes`, function()
			local fields = ContentIndex.answerFields[station] or {}
			equal(table.concat(ContentValidator.checklist(station, content.checklist, fields), "\n"), "")
			local numbers = ContentIndex.caseNumbers[station] or {}
			equal(table.concat(ContentValidator.cases(station, content.cases, numbers), "\n"), "")
			equal(#content.cases >= 3, true, "at least 3 cases")
		end)
	end

	test("content mistakes are named with their step", function()
		local cases = {
			['step "greet": text needs ID and EN text'] = function(list)
				list.steps[1].text.EN = nil
			end,
			['step "consent": after names "identiti", which is not a step'] = function(list)
				list.steps[3].after = { "identiti" }
			end,
			['step "greet": its action is impossible'] = function(list)
				list.steps[1].action.choice = "hello"
			end,
			['step "identity": this id is used twice'] = function(list)
				list.steps[1].id = "identity"
			end,
			["after goes round in a circle"] = function(list)
				list.steps[2].after = { "consent" }
			end,
			['step "greet": points must be a number above 0'] = function(list)
				list.steps[1].points = "2"
			end,
		}
		for expected, change in cases do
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
