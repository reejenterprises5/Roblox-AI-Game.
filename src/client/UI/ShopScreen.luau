--!strict
-- Everything drawn on screen. Sizes are shares of the screen so that they fit
-- phones and computers. Shows what the server sent and reports taps; no rules.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local HaggleTypes = require(ReplicatedStorage.Shared.Types.HaggleTypes)

type Props = { [string]: any }

local INK = Color3.fromRGB(44, 34, 66)
local PAPER = Color3.fromRGB(255, 250, 238)
local GOLD = Color3.fromRGB(255, 200, 70)
local GREEN = Color3.fromRGB(74, 190, 100)
local RED = Color3.fromRGB(226, 84, 84)
local GREY = Color3.fromRGB(150, 146, 160)
local WHITE = Color3.fromRGB(255, 255, 255)

local MOVES = {
	{ id = "charm", title = "Charm", hint = "Small and safe", color = Color3.fromRGB(226, 104, 170) },
	{ id = "joke", title = "Joke", hint = "Might flop", color = Color3.fromRGB(240, 142, 50) },
	{ id = "firm", title = "Hold firm", hint = "Big, but annoying", color = Color3.fromRGB(70, 130, 220) },
	{ id = "walk", title = "Walk away", hint = "Risky! One try", color = Color3.fromRGB(136, 92, 206) },
}

local MOODS = {
	happy = { text = "Happy", color = GREEN },
	calm = { text = "Calm", color = Color3.fromRGB(120, 190, 220) },
	annoyed = { text = "Annoyed", color = Color3.fromRGB(240, 160, 60) },
	furious = { text = "About to leave!", color = RED },
}

local REACTIONS: { [string]: { text: string, color: Color3 } } = {
	loved = { text = "They loved that!", color = GREEN },
	hated = { text = "They hated that!", color = RED },
	jokeLanded = { text = "Joke landed!", color = GREEN },
	jokeFlopped = { text = "Joke flopped!", color = RED },
	cameBack = { text = "They came back!", color = GREEN },
	atLimit = { text = "That is their limit!", color = GOLD },
}

local ShopScreen = {}
ShopScreen.__index = ShopScreen

local function make(className: string, props: Props, parent: Instance): any
	local object = Instance.new(className) :: any
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function box(name: string, x: number, y: number, w: number, h: number, color: Color3, parent: Instance): any
	local frame = make("Frame", {
		Name = name,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, frame)
	return frame
end

local function text(
	name: string,
	words: string,
	x: number,
	y: number,
	w: number,
	h: number,
	color: Color3,
	maxSize: number,
	parent: Instance
): any
	local label = make("TextLabel", {
		Name = name,
		Text = words,
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundTransparency = 1,
		TextColor3 = color,
		TextScaled = true,
		TextWrapped = true,
		Font = Enum.Font.FredokaOne,
	}, parent)
	make("UITextSizeConstraint", { MaxTextSize = maxSize }, label)
	return label
end

local function button(name: string, x: number, y: number, w: number, h: number, color: Color3, parent: Instance): any
	local object = make("TextButton", {
		Name = name,
		Text = "",
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(w, h),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		AutoButtonColor = true,
	}, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, object)
	return object
end

local function sound(id: string, parent: Instance): Sound
	return make("Sound", { SoundId = id, Volume = 0.5 }, parent)
end

function ShopScreen.new(playerGui: Instance, onAction: (string) -> ())
	local gui = make("ScreenGui", { Name = "ShopScreen", ResetOnSpawn = false }, playerGui)
	local self: any = setmetatable({ gui = gui, moves = {}, lastOffer = nil }, ShopScreen)

	-- Top row
	local coins = box("Coins", 0.02, 0.03, 0.2, 0.12, INK, gui)
	self.coins = text("Label", "0 coins", 0.06, 0.12, 0.88, 0.76, GOLD, 30, coins)
	local progress = box("Progress", 0.78, 0.03, 0.2, 0.12, INK, gui)
	self.progress = text("Label", "", 0.06, 0.12, 0.88, 0.76, WHITE, 24, progress)
	local bubble = box("Bubble", 0.24, 0.02, 0.52, 0.22, PAPER, gui)
	self.line = text("Line", "A customer is coming...", 0.04, 0.1, 0.92, 0.8, INK, 26, bubble)

	-- Left: the customer
	local customer = box("Customer", 0.02, 0.19, 0.2, 0.36, PAPER, gui)
	self.name = text("Name", "", 0.06, 0.05, 0.88, 0.24, INK, 24, customer)
	self.mood = text("Mood", "", 0.06, 0.32, 0.88, 0.2, INK, 20, customer)
	text("PatienceTitle", "Patience", 0.06, 0.55, 0.88, 0.15, GREY, 16, customer)
	local track = box("PatienceTrack", 0.08, 0.74, 0.84, 0.16, Color3.fromRGB(224, 216, 204), customer)
	self.patience = box("Fill", 0, 0, 1, 1, GREEN, track)

	-- Right: the item and the offer
	local offer = box("Offer", 0.78, 0.19, 0.2, 0.42, PAPER, gui)
	self.item = text("Item", "", 0.06, 0.04, 0.88, 0.24, INK, 22, offer)
	self.worth = text("Worth", "", 0.06, 0.29, 0.88, 0.14, GREY, 16, offer)
	text("OfferTitle", "Their offer", 0.06, 0.45, 0.88, 0.14, GREY, 16, offer)
	self.offer = text("Price", "", 0.06, 0.59, 0.88, 0.36, INK, 54, offer)

	self.reaction = text("Reaction", "", 0.24, 0.25, 0.52, 0.09, WHITE, 28, gui)
	make("UIStroke", { Color = INK, Thickness = 2 }, self.reaction)

	-- Bottom: a one-line lesson, the four moves and the big sell button
	self.hint = box("Hint", 0.02, 0.62, 0.74, 0.1, INK, gui)
	text(
		"Label",
		"Pick a move to raise their offer. Press SELL before their patience runs out!",
		0.02, 0.12, 0.96, 0.76, WHITE, 20, self.hint
	)
	for index, move in MOVES do
		local object = button("Move_" .. move.id, 0.02 + (index - 1) * 0.1875, 0.75, 0.1775, 0.22, move.color, gui)
		text("Title", move.title, 0.05, 0.12, 0.9, 0.46, WHITE, 26, object)
		text("Hint", move.hint, 0.05, 0.6, 0.9, 0.28, WHITE, 15, object)
		object.Activated:Connect(function()
			self.tapSound:Play()
			onAction(move.id)
		end)
		self.moves[move.id] = { button = object, color = move.color }
	end
	self.sell = button("Sell", 0.78, 0.64, 0.2, 0.33, GREEN, gui)
	text("Title", "SELL", 0.05, 0.1, 0.9, 0.46, WHITE, 40, self.sell)
	self.sellPrice = text("Hint", "", 0.05, 0.6, 0.9, 0.28, WHITE, 20, self.sell)
	self.sell.Activated:Connect(function()
		onAction("sell")
	end)

	-- Result card, also used at the end of the shift
	self.card = box("Card", 0.26, 0.26, 0.48, 0.68, PAPER, gui)
	make("UIStroke", { Color = GOLD, Thickness = 4 }, self.card)
	self.cardTitle = text("Title", "", 0.05, 0.05, 0.9, 0.18, INK, 34, self.card)
	self.cardStars = text("Stars", "", 0.05, 0.24, 0.9, 0.2, GOLD, 48, self.card)
	self.cardDetail = text("Detail", "", 0.05, 0.46, 0.9, 0.22, INK, 22, self.card)
	self.cardButton = button("Next", 0.2, 0.72, 0.6, 0.23, GREEN, self.card)
	self.cardButtonText = text("Title", "", 0.05, 0.15, 0.9, 0.7, WHITE, 28, self.cardButton)
	self.cardAction = "next"
	self.cardButton.Activated:Connect(function()
		self.tapSound:Play()
		onAction(self.cardAction)
	end)
	self.card.Visible = false

	-- Sounds that ship with Roblox, so nothing has to be uploaded.
	self.tapSound = sound("rbxasset://sounds/clickfast.wav", SoundService)
	self.sellSound = sound("rbxasset://sounds/electronicpingshort.wav", SoundService)
	return self
end

function ShopScreen.showCard(self: any, view: HaggleTypes.PublicView)
	self.card.Visible = view.phase ~= "haggling"
	if view.phase == "shiftOver" then
		self.cardAction = "restart"
		self.cardTitle.Text = "Shop closed!"
		self.cardStars.Text = view.coins .. " coins"
		self.cardDetail.Text = `You sold to {view.sales} of {view.customersPerShift} customers. Best deal: {view.bestDeal} coins.`
		self.cardButtonText.Text = "Play again"
	elseif view.phase == "result" then
		self.cardAction = "next"
		self.cardButtonText.Text = if view.customerNumber >= view.customersPerShift
			then "Close the shop"
			else "Next customer"
		if view.outcome == "sold" then
			local stars = view.stars or 1
			self.cardTitle.Text = `Sold for {view.offer} coins!`
			self.cardStars.Text = string.rep("★", stars) .. string.rep("☆", 3 - stars)
			self.cardDetail.Text = `They would have paid up to {view.revealedLimit or view.offer}.`
		else
			self.cardTitle.Text = "They left!"
			self.cardStars.Text = "No sale"
			self.cardDetail.Text = if view.outcome == "walkedOut"
				then "They did not chase you this time."
				else "Their patience ran out. Try selling sooner."
		end
	end
end

function ShopScreen.update(self: any, view: HaggleTypes.PublicView)
	local haggling = view.phase == "haggling"
	local mood = MOODS[view.mood]

	self.coins.Text = view.coins .. " coins"
	self.progress.Text = `Customer {view.customerNumber} of {view.customersPerShift}`
	self.line.Text = view.line
	self.name.Text = view.customerName
	self.mood.Text = mood.text
	self.item.Text = view.itemName
	self.worth.Text = `Worth about {view.itemWorth}`
	self.offer.Text = tostring(view.offer)
	self.sellPrice.Text = `for {view.offer} coins`

	self.hint.Visible = haggling and view.customerNumber == 1
	self.sell.Visible = haggling
	for id, move in self.moves do
		move.button.Visible = haggling
		local usedUp = id == "walk" and view.walkUsed
		move.button.Active = not usedUp
		move.button.AutoButtonColor = not usedUp
		move.button.BackgroundColor3 = if usedUp then GREY else move.color
	end

	local reaction = REACTIONS[view.outcome]
	self.reaction.Text = if haggling and reaction then reaction.text else ""
	if reaction then
		self.reaction.TextColor3 = reaction.color
	end

	local quick = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(self.patience, quick, {
		Size = UDim2.fromScale(view.patience, 1),
		BackgroundColor3 = mood.color,
	}):Play()

	-- Flash the price green when it goes up.
	if haggling and view.turns > 0 and self.lastOffer and view.offer > self.lastOffer then
		self.offer.TextColor3 = GREEN
		TweenService:Create(self.offer, TweenInfo.new(0.8), { TextColor3 = INK }):Play()
	end
	self.lastOffer = view.offer

	if view.phase == "result" and view.outcome == "sold" then
		self.sellSound:Play()
	end
	self:showCard(view)
end

return ShopScreen
