--!strict
-- Pretend players with different habits play thousands of customers. This shows
-- whether thinking pays off. It cannot show whether the game is fun.
local Haggle = require("../src/shared/Modules/Haggle")
local Shift = require("../src/shared/Modules/Shift")
local check = require("./check")

type Bot = (haggle: any, roll: () -> number) -> string

local SHIFTS = 3000

local function untilCross(move: string): Bot
	return function(haggle)
		return if haggle.patience / haggle.maxPatience < 0.4 then "sell" else move
	end
end

local bots: { [string]: Bot } = {
	sellNow = function()
		return "sell"
	end,
	random = function(_, roll)
		local actions = { "charm", "joke", "firm", "walk", "sell" }
		return actions[math.floor(roll() * #actions) + 1]
	end,
	onlyCharm = untilCross("charm"),
	onlyJoke = untilCross("joke"),
	onlyFirm = untilCross("firm"),
	walkThenSell = function(haggle)
		return if haggle.walkUsed then "sell" else "walk"
	end,
	greedy = function()
		return "firm"
	end,
	-- Alternates moves, avoids what this customer hates, sells before they snap.
	reader = function(haggle)
		local left = haggle.patience / haggle.maxPatience
		if haggle.lastOutcome == "atLimit" or left < 0.36 then
			return "sell"
		end
		local best, bestScore = "sell", 0
		local value = { loves = 3, neutral = 2, hates = 0 }
		for _, move in { "charm", "firm", "joke" } do
			local score = value[Haggle.tasteFor(haggle, move :: any)] * (if haggle.lastMove == move then 0.5 else 1)
			if score > bestScore then
				best, bestScore = move, score
			end
		end
		return best
	end,
}

-- Returns coins and sales per shift, and the share of the possible coins earned.
local function play(bot: Bot): (number, number, number)
	local roll = check.seeded(12345)
	local coins, sales, possible = 0, 0, 0
	for _ = 1, SHIFTS do
		local state = Shift.new(roll)
		while state.phase ~= "shiftOver" do
			if state.phase == "result" then
				possible += state.haggle.limit
			end
			local action = if state.phase == "result" then "next" else bot(state.haggle, roll)
			state = Shift.act(state, action, roll)
		end
		coins += state.coins
		sales += state.sales
	end
	return coins / SHIFTS, sales / SHIFTS, coins / possible
end

local results: { [string]: number } = {}

return {
	["reading the customer beats every lazy habit"] = function()
		local share = 0
		for name, bot in bots do
			local coins, sales, earned = play(bot)
			results[name] = coins
			if name == "reader" then
				share = earned
			end
			print(string.format("      %-13s %4d coins a shift, %4.1f of 10 sold, %3d%% of maximum", name, coins, sales, earned * 100))
		end
		for name, coins in results do
			if name ~= "reader" then
				check.truthy(results.reader > coins * 1.08, `reader should clearly beat {name}`)
			end
		end
		check.truthy(results.reader > results.sellNow * 1.4, "haggling is well worth it")
		check.truthy(results.greedy == 0, "never selling earns nothing")
		check.truthy(results.random < results.sellNow, "mashing buttons is worse than just selling")
		-- Room to improve: careful play must not already earn everything.
		check.truthy(share < 0.9, `careful play already earns {share} of the maximum`)
	end,
}
