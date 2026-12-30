--!strict
local Customers = require("../src/shared/Config/Customers")
local Haggle = require("../src/shared/Modules/Haggle")
local check = require("./check")

local plain = { id = "plain", name = "Plain", patience = 100, budgetMin = 1, budgetMax = 1, tastes = {} } :: any
local item = { id = "x", name = "X", worth = 100 }

local function start(changes: { [string]: any }?): any
	local customer = table.clone(plain)
	customer.tastes = changes or {}
	-- limit 100, opening offer 55
	return Haggle.new(customer, item, check.rolls({ 0.5 }))
end

local win, lose = check.rolls({ 0 }), check.rolls({ 0.999 })

return {
	["starts below the secret limit"] = function()
		local state = start()
		check.equal(state.offer, 55, "opening offer")
		check.equal(state.limit, 100, "limit")
	end,
	["charm raises the offer and costs patience"] = function()
		local after, ok = Haggle.applyMove(start(), "charm", win)
		check.truthy(ok, "move allowed")
		check.equal(after.offer, 65, "offer")
		check.equal(after.patience, 86, "patience")
	end,
	["hold firm is bigger but more annoying than charm"] = function()
		local charm = Haggle.applyMove(start(), "charm", win)
		local firm = Haggle.applyMove(start(), "firm", win)
		check.truthy(firm.offer > charm.offer, "firm raises more")
		check.truthy(firm.patience < charm.patience, "firm costs more")
	end,
	["a joke can land or flop"] = function()
		local begin = start()
		begin.patience = 50
		local good = Haggle.applyMove(begin, "joke", win)
		check.equal(good.lastOutcome, "jokeLanded", "outcome")
		check.truthy(good.offer > begin.offer and good.patience > 50, "a landed joke helps")
		local bad = Haggle.applyMove(begin, "joke", lose)
		check.equal(bad.lastOutcome, "jokeFlopped", "outcome")
		check.equal(bad.offer, begin.offer, "offer unchanged")
		check.truthy(bad.patience < 50, "patience lost")
	end,
	["tastes change the result"] = function()
		local loved = Haggle.applyMove(start({ charm = "loves" }), "charm", win)
		local normal = Haggle.applyMove(start(), "charm", win)
		local hated = Haggle.applyMove(start({ charm = "hates" }), "charm", win)
		check.truthy(loved.offer > normal.offer and normal.offer > hated.offer, "raise order")
		check.truthy(loved.patience > normal.patience and normal.patience > hated.patience, "patience order")
		-- The same luck lands with a fan of jokes and flops with a hater.
		local luck = check.rolls({ 0.5 })
		check.equal(Haggle.applyMove(start({ joke = "loves" }), "joke", luck).lastOutcome, "jokeLanded", "fan")
		check.equal(Haggle.applyMove(start({ joke = "hates" }), "joke", luck).lastOutcome, "jokeFlopped", "hater")
	end,
	["repeating a move is weaker"] = function()
		local once = Haggle.applyMove(start(), "charm", win)
		local twice = Haggle.applyMove(once, "charm", win)
		local mixed = Haggle.applyMove(Haggle.applyMove(start(), "firm", win), "charm", win)
		check.truthy(twice.offer - once.offer < 7, "second charm is weaker")
		check.equal(once.patience - twice.patience, 21, "second charm costs more")
		check.equal(mixed.patience, 100 - 28 - 14, "alternating has no penalty")
	end,
	["walking away works once, or ends the sale"] = function()
		local back = Haggle.applyMove(start(), "walk", win)
		check.equal(back.lastOutcome, "cameBack", "outcome")
		check.truthy(back.offer > 55, "offer went up")
		local again, ok = Haggle.applyMove(back, "walk", win)
		check.equal(ok, false, "second walk refused")
		check.equal(again, back, "state unchanged")
		local gone = Haggle.applyMove(start(), "walk", lose)
		check.equal(gone.status, "left", "customer left")
	end,
	["walking away is riskier when patience is low"] = function()
		local calm, cross = start(), start()
		cross.patience = 20
		check.truthy(Haggle.walkChance(calm) > Haggle.walkChance(cross), "chance falls")
	end,
	["the customer leaves when patience runs out"] = function()
		local state = start()
		state.patience = 10
		local after = Haggle.applyMove(state, "firm", win)
		check.equal(after.status, "left", "status")
		check.equal(after.lastOutcome, "stormedOut", "outcome")
		check.equal(after.offer, state.offer, "no last-second raise")
	end,
	["nothing works after the sale is over"] = function()
		local sold = Haggle.accept(start())
		local after, ok = Haggle.applyMove(sold, "charm", win)
		check.equal(ok, false, "move refused")
		check.equal(after, sold, "state unchanged")
		local _, okAgain = Haggle.accept(sold)
		check.equal(okAgain, false, "cannot sell twice")
	end,
	["made-up moves are refused"] = function()
		for _, bad in { "steal", "", "CHARM", 5, {}, true, "__index" } :: { any } do
			local state = start()
			local after, ok = Haggle.applyMove(state, bad, win)
			check.equal(ok, false, "refused")
			check.equal(after, state, "unchanged")
		end
	end,
	["the old state is never changed"] = function()
		local state = start()
		Haggle.applyMove(state, "firm", win)
		check.equal(state.offer, 55, "offer")
		check.equal(state.patience, 100, "patience")
	end,
	["stars reward getting close to the limit"] = function()
		local function starsAt(offer: number): number
			local state = start()
			state.offer = offer
			return Haggle.stars((Haggle.accept(state)))
		end
		check.equal(starsAt(95), 3, "95%")
		check.equal(starsAt(75), 2, "75%")
		check.equal(starsAt(55), 1, "55%")
	end,
	["random play never breaks the limits"] = function()
		local roll = check.seeded(7)
		local moves = { "charm", "joke", "firm", "walk" }
		for game = 1, 5000 do
			local customer = Customers[game % #Customers + 1]
			local state = Haggle.new(customer, { id = "x", name = "X", worth = math.floor(roll() * 100) + 1 }, roll)
			check.truthy(state.offer >= 1 and state.offer < state.limit, "opening offer in range")
			for _ = 1, 40 do
				local before = state
				local ok
				state, ok = Haggle.applyMove(state, moves[math.floor(roll() * 4) + 1] :: any, roll)
				check.truthy(state.offer >= before.offer and state.offer <= state.limit, "offer in range")
				check.equal(state.offer % 1, 0, "whole coins")
				check.truthy(state.patience >= 0 and state.patience <= state.maxPatience, "patience in range")
				if ok and before.offer < before.limit and state.patience < before.patience
					and state.status == "haggling" and state.lastOutcome ~= "jokeFlopped" then
					check.truthy(state.offer > before.offer, "a working move always adds a coin")
				end
			end
			check.equal(state.status, "left", "nobody can haggle forever")
		end
	end,
}
