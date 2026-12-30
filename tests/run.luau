--!strict
-- Runs the tests. From the repository root:
--   lune run tests/run            all of them
--   lune run tests/run haggle     only one file
local process = require("@lune/process")

local SPECS = { "haggle", "shift", "balance", "game" }

local wanted = process.args[1]
local passed, failed = 0, 0
for _, name in SPECS do
	if wanted and wanted ~= name then
		continue
	end
	print(name)
	local names = {}
	local tests = (require)(`./{name}.spec`) :: any
	for test in tests do
		table.insert(names, test)
	end
	table.sort(names)
	for _, test in names do
		local ok, problem = pcall(tests[test])
		if ok then
			passed += 1
			print(`  ok    {test}`)
		else
			failed += 1
			print(`  FAIL  {test}\n        {problem}`)
		end
	end
end
print(`\n{passed} passed, {failed} failed`)
process.exit(if failed == 0 and passed > 0 then 0 else 1)
