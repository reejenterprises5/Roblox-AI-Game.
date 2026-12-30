--!strict
-- A very small test helper.
local check = {}

function check.equal(actual: any, expected: any, what: string)
	if actual ~= expected then
		error(`{what}: expected {expected}, got {actual}`, 2)
	end
end

function check.truthy(value: any, what: string)
	if not value then
		error(what, 2)
	end
end

-- Plays back fixed "luck", so results are predictable. The last value repeats.
function check.rolls(values: { number }): () -> number
	local index = 0
	return function()
		index = math.min(index + 1, #values)
		return values[index]
	end
end

-- Repeatable pretend luck for simulations.
function check.seeded(seed: number): () -> number
	local state = seed
	return function()
		state = (state * 48271) % 2147483647
		return state / 2147483647
	end
end

return check
