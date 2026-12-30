--!strict
-- One shift: a run of customers for one player. Pure, like Haggle.

local Customers = require("../Config/Customers")
local Haggle = require("./Haggle")
local HaggleConfig = require("../Config/HaggleConfig")
local HaggleTypes = require("../Types/HaggleTypes")
local Items = require("../Config/Items")
local Lines = require("../Config/Lines")

type ShiftState = HaggleTypes.ShiftState
type HaggleState = HaggleTypes.HaggleState
type Roll = HaggleTypes.Roll

local Shift = {}

local function pick<T>(list: { T }, roll: Roll): T
	return list[math.min(#list, math.floor(roll() * #list) + 1)]
end

local function lineFor(haggle: HaggleState, roll: Roll): string
	local set = Lines[haggle.customer.id]
	local choices = set[haggle.lastOutcome] or set.raised
	local values = { item = haggle.item.name, price = tostring(haggle.offer) }
	return (string.gsub(pick(choices, roll), "{(%w+)}", values))
end

local function nextHaggle(lastCustomerId: string?, roll: Roll): HaggleState
	-- Never the same customer twice in a row.
	local choices = {}
	for _, customer in Customers do
		if customer.id ~= lastCustomerId then
			table.insert(choices, customer)
		end
	end
	return Haggle.new(pick(choices, roll), pick(Items, roll), roll)
end

function Shift.new(roll: Roll): ShiftState
	local haggle = nextHaggle(nil, roll)
	return {
		phase = "haggling",
		customerNumber = 1,
		customersPerShift = HaggleConfig.customersPerShift,
		coins = 0,
		sales = 0,
		bestDeal = 0,
		lastCustomerId = haggle.customer.id,
		haggle = haggle,
		line = lineFor(haggle, roll),
	}
end

-- Every action a player can ask for goes through here. "action" is untrusted.
-- An action that makes no sense right now returns the same state and false.
function Shift.act(state: ShiftState, action: unknown, roll: Roll): (ShiftState, boolean)
	if state.phase == "shiftOver" then
		if action == "restart" then
			return Shift.new(roll), true
		end
		return state, false
	end

	local after = table.clone(state)

	if state.phase == "result" then
		if action ~= "next" then
			return state, false
		end
		if state.customerNumber >= state.customersPerShift then
			after.phase = "shiftOver"
			return after, true
		end
		after.phase = "haggling"
		after.customerNumber += 1
		after.haggle = nextHaggle(state.lastCustomerId, roll)
		after.lastCustomerId = after.haggle.customer.id
		after.line = lineFor(after.haggle, roll)
		return after, true
	end

	local haggle, ok
	if action == "sell" then
		haggle, ok = Haggle.accept(state.haggle)
	elseif Haggle.isMove(action) then
		haggle, ok = Haggle.applyMove(state.haggle, action :: HaggleTypes.Move, roll)
	else
		return state, false
	end
	if not ok then
		return state, false
	end

	after.haggle = haggle
	after.line = lineFor(haggle, roll)
	if haggle.status == "sold" then
		after.coins += haggle.offer
		after.sales += 1
		after.bestDeal = math.max(after.bestDeal, haggle.offer)
	end
	if haggle.status ~= "haggling" then
		after.phase = "result"
	end
	return after, true
end

-- What the player may know. The secret limit is left out until the end.
function Shift.view(state: ShiftState): HaggleTypes.PublicView
	local haggle = state.haggle
	local finished = haggle.status ~= "haggling"
	return {
		phase = state.phase,
		customerNumber = state.customerNumber,
		customersPerShift = state.customersPerShift,
		coins = state.coins,
		sales = state.sales,
		bestDeal = state.bestDeal,
		customerId = haggle.customer.id,
		customerName = haggle.customer.name,
		itemName = haggle.item.name,
		itemWorth = haggle.item.worth,
		offer = haggle.offer,
		openingOffer = haggle.openingOffer,
		patience = haggle.patience / haggle.maxPatience,
		mood = Haggle.mood(haggle),
		outcome = haggle.lastOutcome,
		walkUsed = haggle.walkUsed,
		turns = haggle.turns,
		line = state.line,
		revealedLimit = if finished then haggle.limit else nil,
		stars = if finished then Haggle.stars(haggle) else nil,
	}
end

return Shift
