--!strict
-- Shared types for the haggling prototype.

export type Move = "charm" | "joke" | "firm" | "walk"
export type Taste = "loves" | "hates" | "neutral"
export type Status = "haggling" | "sold" | "left"
export type Mood = "happy" | "calm" | "annoyed" | "furious"

-- What just happened, used to choose the customer's line and face.
export type Outcome =
	"greeting"
	| "raised"
	| "loved"
	| "hated"
	| "jokeLanded"
	| "jokeFlopped"
	| "cameBack"
	| "walkedOut"
	| "stormedOut"
	| "atLimit"
	| "sold"

export type CustomerType = {
	id: string,
	name: string,
	patience: number,
	-- How much the customer will pay at most, compared with the item's worth.
	budgetMin: number,
	budgetMax: number,
	tastes: { [string]: Taste },
}

export type Item = {
	id: string,
	name: string,
	worth: number,
}

export type HaggleState = {
	customer: CustomerType,
	item: Item,
	offer: number,
	openingOffer: number,
	limit: number, -- secret: never send this to a player while haggling
	patience: number,
	maxPatience: number,
	status: Status,
	lastMove: Move?,
	lastOutcome: Outcome,
	walkUsed: boolean,
	turns: number,
}

-- Returns a number from 0 up to 1. Passed in so tests can control luck.
export type Roll = () -> number

export type Phase = "haggling" | "result" | "shiftOver"

export type ShiftState = {
	phase: Phase,
	customerNumber: number,
	customersPerShift: number,
	coins: number,
	sales: number,
	bestDeal: number,
	lastCustomerId: string?,
	haggle: HaggleState,
	line: string,
}

-- The only thing a player's device ever receives.
export type PublicView = {
	phase: Phase,
	customerNumber: number,
	customersPerShift: number,
	coins: number,
	sales: number,
	bestDeal: number,
	customerId: string,
	customerName: string,
	itemName: string,
	itemWorth: number,
	offer: number,
	openingOffer: number,
	patience: number, -- 0 to 1
	mood: Mood,
	outcome: Outcome,
	walkUsed: boolean,
	turns: number,
	line: string,
	-- Filled in only once the customer is finished.
	revealedLimit: number?,
	stars: number?,
}

return {}
