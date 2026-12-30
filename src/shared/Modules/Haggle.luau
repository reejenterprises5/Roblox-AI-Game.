--!strict
-- The haggling rules. Pure: no Roblox services, and luck comes in as a parameter.
-- Only the server runs this for real sales.

local HaggleConfig = require("../Config/HaggleConfig")
local HaggleTypes = require("../Types/HaggleTypes")

type HaggleState = HaggleTypes.HaggleState
type Move = HaggleTypes.Move
type Roll = HaggleTypes.Roll
type Taste = HaggleTypes.Taste

local Haggle = {}

local MOVES: { [string]: boolean } = { charm = true, joke = true, firm = true, walk = true }

function Haggle.isMove(value: unknown): boolean
	return type(value) == "string" and MOVES[value] == true
end

local function between(low: number, high: number, roll: Roll): number
	return low + (high - low) * roll()
end

function Haggle.new(customer: HaggleTypes.CustomerType, item: HaggleTypes.Item, roll: Roll): HaggleState
	local limit = math.max(2, math.round(item.worth * between(customer.budgetMin, customer.budgetMax, roll)))
	local opening = math.round(item.worth * between(HaggleConfig.openingMin, HaggleConfig.openingMax, roll))
	opening = math.clamp(opening, 1, limit - 1)
	return {
		customer = customer,
		item = item,
		offer = opening,
		openingOffer = opening,
		limit = limit,
		patience = customer.patience,
		maxPatience = customer.patience,
		status = "haggling",
		lastMove = nil,
		lastOutcome = "greeting",
		walkUsed = false,
		turns = 0,
	}
end

function Haggle.tasteFor(state: HaggleState, move: Move): Taste
	return state.customer.tastes[move] or "neutral"
end

function Haggle.walkChance(state: HaggleState): number
	local walk = HaggleConfig.walk
	return walk.baseChance + walk.patienceChance * (state.patience / state.maxPatience)
end

-- A raise always adds at least 1 coin until the limit, and never passes the limit.
local function raisedOffer(state: HaggleState, share: number): number
	local gap = state.limit - state.offer
	if gap <= 0 then
		return state.offer
	end
	local offer = state.offer + math.max(1, math.round(gap * math.min(share, 1)))
	if state.limit - offer <= state.limit * HaggleConfig.snapToLimit then
		offer = state.limit
	end
	return math.min(offer, state.limit)
end

-- Returns the new state; the old one is left untouched.
-- A move that is not allowed returns the same state and false.
function Haggle.applyMove(state: HaggleState, move: Move, roll: Roll): (HaggleState, boolean)
	if state.status ~= "haggling" or not Haggle.isMove(move) then
		return state, false
	end
	if move == "walk" and state.walkUsed then
		return state, false
	end

	local after = table.clone(state)
	after.turns += 1
	after.lastMove = move

	if move == "walk" then
		after.walkUsed = true
		if roll() >= Haggle.walkChance(state) then
			after.status = "left"
			after.lastOutcome = "walkedOut"
			return after, true
		end
	end

	local taste = Haggle.tasteFor(state, move)
	local tasteEffect = HaggleConfig.taste[taste]
	local repeated = state.lastMove == move
	local raiseShare, cost = 0, 0

	if move == "joke" then
		local joke = HaggleConfig.joke
		if roll() < joke.chance[taste] then
			raiseShare = joke.raise * (if repeated then HaggleConfig.repeatRaise else 1)
			-- An old joke still sells, but it no longer cheers anyone up.
			cost = if repeated then 0 else joke.landedPatience
			after.lastOutcome = "jokeLanded"
		else
			cost = joke.flopPatience * (if repeated then HaggleConfig.repeatPatience else 1)
			after.lastOutcome = "jokeFlopped"
		end
	else
		local numbers = HaggleConfig[move]
		raiseShare = numbers.raise * tasteEffect.raise * (if repeated then HaggleConfig.repeatRaise else 1)
		cost = numbers.patience * tasteEffect.patience * (if repeated then HaggleConfig.repeatPatience else 1)
		if move == "walk" then
			after.lastOutcome = "cameBack"
		elseif taste == "loves" then
			after.lastOutcome = "loved"
		elseif taste == "hates" then
			after.lastOutcome = "hated"
		else
			after.lastOutcome = "raised"
		end
	end

	after.patience = math.clamp(state.patience - cost, 0, state.maxPatience)
	if after.patience <= 0 then
		after.status = "left"
		after.lastOutcome = "stormedOut"
		return after, true
	end

	if raiseShare > 0 then
		after.offer = raisedOffer(state, raiseShare)
		if after.offer >= after.limit then
			after.lastOutcome = "atLimit"
		end
	end
	return after, true
end

function Haggle.accept(state: HaggleState): (HaggleState, boolean)
	if state.status ~= "haggling" then
		return state, false
	end
	local after = table.clone(state)
	after.status = "sold"
	after.lastOutcome = "sold"
	return after, true
end

function Haggle.mood(state: HaggleState): HaggleTypes.Mood
	local left = state.patience / state.maxPatience
	local mood = HaggleConfig.mood
	if left >= mood.happy then
		return "happy"
	elseif left >= mood.calm then
		return "calm"
	elseif left >= mood.annoyed then
		return "annoyed"
	end
	return "furious"
end

function Haggle.stars(state: HaggleState): number
	if state.status ~= "sold" then
		return 0
	end
	local share = state.offer / state.limit
	if share >= HaggleConfig.stars.three then
		return 3
	elseif share >= HaggleConfig.stars.two then
		return 2
	end
	return 1
end

return Haggle
