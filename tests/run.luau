-- Runs every test: lune run tests/run
-- Or only some files: lune run tests/run scoring game

local process = require("@lune/process")

local passed, failed = 0, 0

local function test(name, callback)
	local ok, problem = xpcall(callback, function(message)
		return `{message}\n{debug.traceback()}`
	end)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAILED  {name}\n{problem}\n`)
	end
end

local function equal(actual, expected, label)
	if actual ~= expected then
		error(`{label or "value"}: expected {expected}, got {actual}`, 2)
	end
end

local files =
	{ "scoring", "anthropometry", "content", "stations", "clinic", "world", "game", "shift", "saving" }
for _, file in if #process.args > 0 then process.args else files do
	test(`{file} tests can start`, function()
		require(`./{file}`)(test, equal)
	end)
end

print(`{passed} passed, {failed} failed`)
process.exit(if failed > 0 then 1 else 0)
