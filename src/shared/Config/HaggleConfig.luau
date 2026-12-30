--!strict
-- Every balance number for haggling. Change these, then run the tests:
-- tests/balance.spec.luau checks that skilful play still beats lazy play.

return {
	customersPerShift = 10,

	-- Opening offer, as a share of the item's worth.
	openingMin = 0.45,
	openingMax = 0.65,

	-- "raise" is the share of the gap between the offer and the customer's
	-- secret limit that one move closes. "patience" is what the move costs.
	charm = { raise = 0.22, patience = 14 },
	firm = { raise = 0.38, patience = 28 },
	joke = {
		raise = 0.42,
		landedPatience = -8, -- a good joke gives patience back
		flopPatience = 26,
		chance = { neutral = 0.55, loves = 0.8, hates = 0.25 },
	},
	walk = {
		raise = 0.6,
		patience = 18,
		-- Chance they call you back = baseChance + patienceChance * patience left.
		baseChance = 0.15,
		patienceChance = 0.65,
	},

	taste = {
		loves = { raise = 1.5, patience = 0.6 },
		neutral = { raise = 1, patience = 1 },
		hates = { raise = 0.4, patience = 1.6 },
	},

	-- Using the same move twice in a row is weaker and more annoying.
	repeatRaise = 0.55,
	repeatPatience = 1.5,

	-- Offers this close to the limit jump to the limit.
	snapToLimit = 0.03,

	-- Patience left (0 to 1) needed for each mood.
	mood = { happy = 0.75, calm = 0.45, annoyed = 0.2 },

	-- Share of the secret limit needed for 3 and 2 stars.
	stars = { three = 0.88, two = 0.7 },

	-- Server-side limit on taps.
	maxRequestsPerSecond = 6,
}
