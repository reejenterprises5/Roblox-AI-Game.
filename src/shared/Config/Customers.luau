--!strict
local HaggleTypes = require("../Types/HaggleTypes")

local customers: { HaggleTypes.CustomerType } = {
	{
		id = "slime",
		name = "Gloop the Slime",
		patience = 70,
		budgetMin = 1.05,
		budgetMax = 1.6,
		tastes = { joke = "loves", firm = "hates" },
	},
	{
		id = "vampire",
		name = "Count Nibbles",
		patience = 80,
		budgetMin = 1.2,
		budgetMax = 1.9,
		tastes = { charm = "loves", joke = "hates" },
	},
	{
		id = "skeleton",
		name = "Boney Bill",
		patience = 65,
		budgetMin = 1.0,
		budgetMax = 1.7,
		tastes = { firm = "loves", charm = "hates" },
	},
}

return customers
