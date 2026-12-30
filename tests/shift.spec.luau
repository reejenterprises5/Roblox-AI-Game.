--!strict
local Customers = require("../src/shared/Config/Customers")
local Lines = require("../src/shared/Config/Lines")
local RateLimiter = require("../src/shared/Modules/RateLimiter")
local Shift = require("../src/shared/Modules/Shift")
local check = require("./check")

return {
	["ten sales make a full shift"] = function()
		local roll = check.seeded(3)
		local state = Shift.new(roll)
		local expected = 0
		for number = 1, 10 do
			check.equal(state.customerNumber, number, "customer number")
			expected += state.haggle.offer
			state = Shift.act(state, "sell", roll)
			check.equal(state.phase, "result", "phase")
			check.equal(state.coins, expected, "coins")
			state = Shift.act(state, "next", roll)
		end
		check.equal(state.phase, "shiftOver", "phase")
		check.equal(state.sales, 10, "sales")
		state = Shift.act(state, "restart", roll)
		check.equal(state.phase, "haggling", "new shift")
		check.equal(state.coins, 0, "coins reset")
	end,
	["actions at the wrong time do nothing"] = function()
		local roll = check.seeded(4)
		local fresh = Shift.new(roll)
		for _, bad in { "next", "restart", "give me coins", 999999, {}, false } :: { any } do
			local after, ok = Shift.act(fresh, bad, roll)
			check.equal(ok, false, "refused")
			check.equal(after, fresh, "unchanged")
		end
		local sold = Shift.act(fresh, "sell", roll)
		local again = Shift.act(sold, "sell", roll)
		check.equal(again.coins, sold.coins, "a double tap cannot sell twice")
	end,
	["a lost customer pays nothing"] = function()
		local roll = check.seeded(5)
		local state = Shift.new(roll)
		while state.phase == "haggling" do
			state = Shift.act(state, "firm", roll)
		end
		check.equal(state.coins, 0, "coins")
		check.equal(state.sales, 0, "sales")
	end,
	["the secret limit stays secret until the end"] = function()
		local roll = check.seeded(6)
		local state = Shift.new(roll)
		local view: any = Shift.view(state)
		check.equal(view.revealedLimit, nil, "hidden while haggling")
		for key, value in view do
			check.truthy(key ~= "limit" and type(value) ~= "table", `{key} must not leak hidden data`)
		end
		local done = Shift.view(Shift.act(state, "sell", roll))
		check.equal(done.revealedLimit, state.haggle.limit, "shown afterwards")
	end,
	["the same customer never comes twice in a row"] = function()
		local roll = check.seeded(8)
		local state = Shift.new(roll)
		for _ = 1, 300 do
			local last = state.haggle.customer.id
			state = Shift.act(Shift.act(state, "sell", roll), "next", roll)
			if state.phase == "shiftOver" then
				state = Shift.act(state, "restart", roll)
			else
				check.truthy(state.haggle.customer.id ~= last, "different customer")
			end
		end
	end,
	["every customer has a line for everything that can happen"] = function()
		for _, customer in Customers do
			local set = Lines[customer.id]
			for _, key in {
				"greeting", "raised", "jokeLanded", "jokeFlopped", "cameBack",
				"walkedOut", "stormedOut", "atLimit", "sold",
			} do
				check.truthy(set[key] and #set[key] > 0, `{customer.id} needs a "{key}" line`)
			end
			for move, taste in customer.tastes do
				if move ~= "joke" then
					local key = if taste == "loves" then "loved" else "hated"
					check.truthy(set[key], `{customer.id} needs a "{key}" line`)
				end
			end
		end
	end,
	["lines never show unfilled gaps"] = function()
		local roll = check.seeded(9)
		local actions = { "charm", "joke", "firm", "walk", "sell", "next", "restart" }
		local state = Shift.new(roll)
		for _ = 1, 5000 do
			state = Shift.act(state, actions[math.floor(roll() * #actions) + 1], roll)
			check.equal(string.find(state.line, "[{}]"), nil, state.line)
		end
	end,
	["too many taps in one second are ignored"] = function()
		local limiter = RateLimiter.new(3)
		for _ = 1, 3 do
			check.truthy(RateLimiter.allow(limiter, 10), "allowed")
		end
		check.equal(RateLimiter.allow(limiter, 10.5), false, "blocked")
		check.equal(RateLimiter.allow(limiter, 11), true, "allowed again a second later")
	end,
}
