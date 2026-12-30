--!nocheck
-- Plays the built place file from start to finish with pretend taps.
local process = require("@lune/process")
local check = require("./check")
local fakeRoblox = require("./fakeRoblox")

local PLACE = "build/game.rbxl"
local built = process.exec("rojo", { "build", "-o", PLACE })
assert(built.ok, "Rojo could not build the game: " .. built.stderr)

-- Usable areas inside the notch and top bar: small phone, large phone, tablet, computer.
local SCREENS = { { 568, 262 }, { 740, 330 }, { 1024, 710 }, { 1920, 1022 } }

local function begin(seed: number)
	return fakeRoblox.start(PLACE, check.seeded(seed))
end

local function checkLayout(run, moment: string)
	for _, screen in SCREENS do
		local width, height = screen[1], screen[2]
		local where = `{moment} at {width}x{height}`
		local rects = fakeRoblox.layout(run, width, height)
		for index, rect in rects do
			check.truthy(
				rect.x >= -0.5 and rect.y >= -0.5 and rect.x + rect.w <= width + 0.5 and rect.y + rect.h <= height + 0.5,
				`{rect.name} is off screen, {where}`
			)
			if rect.object.ClassName == "TextButton" then
				check.truthy(rect.w >= 44 and rect.h >= 40, `{rect.name} is too small to tap, {where}`)
			end
			for other = index + 1, #rects do
				local two = rects[other]
				-- The result card is meant to sit on top of the shop.
				if rect.depth == 0 and two.depth == 0 and rect.name ~= "Card" and two.name ~= "Card" then
					local apart = rect.x + rect.w <= two.x or two.x + two.w <= rect.x
						or rect.y + rect.h <= two.y or two.y + two.h <= rect.y
					check.truthy(apart, `{rect.name} overlaps {two.name}, {where}`)
				end
			end
		end
	end
end

return {
	["the shop opens with a customer and an offer"] = function()
		local run = begin(1)
		check.equal(#run.views, 1, "one answer from the server")
		check.equal(run.view().phase, "haggling", "phase")
		check.equal(run.find("Price").Text, tostring(run.view().offer), "price on screen")
		check.truthy(run.game:GetService("Workspace"):FindFirstChild("Shop"), "shop is built")
		run.wait(1)
		check.truthy(run.game:GetService("Workspace"):FindFirstChild("Customer"), "customer is there")
	end,
	["a player can play ten customers by tapping"] = function()
		for seed = 1, 12 do
			local run = begin(seed)
			local roll = check.seeded(seed * 77)
			local names = { "Move_charm", "Move_joke", "Move_firm", "Move_walk", "Sell" }
			local taps = 0
			while run.view().phase ~= "shiftOver" do
				taps += 1
				check.truthy(taps < 300, "the shift must end")
				run.wait(0.5)
				if run.view().phase == "result" then
					run.tap("Next")
				else
					run.tap(names[math.floor(roll() * #names) + 1])
				end
				check.equal(run.find("Coins").Label.Text, run.view().coins .. " coins", "coins on screen")
			end
			run.wait(2)
			run.tap("Next")
			check.equal(run.view().phase, "haggling", "play again works")
			check.equal(run.view().coins, 0, "coins reset")
		end
	end,
	["customers leave the shop and the next one comes in"] = function()
		local run = begin(7)
		local workspace = run.game:GetService("Workspace")
		run.wait(2)
		run.tap("Sell")
		run.wait(2)
		check.equal(workspace:FindFirstChild("Customer"), nil, "the shop is empty")
		run.tap("Next")
		run.wait(2)
		local customer = workspace:FindFirstChild("Customer")
		check.truthy(customer, "a new customer came in")
		check.truthy(math.abs(customer.Root.CFrame.Position.Z) < 0.5, "and stands at the counter")
	end,
	["cheating messages change nothing"] = function()
		local run = begin(2)
		local before = run.view()
		for _, bad in { "coins", 1e9, {}, true, "restart", "next" } do
			run.now += 1
			run.request(bad)
			check.equal(run.view().offer, before.offer, "offer")
			check.equal(run.view().coins, 0, "coins")
			check.equal(run.view().phase, "haggling", "phase")
		end
		run.now += 1
		run.request(nil)
		check.equal(run.view().phase, "haggling", "phase")
	end,
	["message floods are ignored"] = function()
		local run = begin(3)
		run.now += 5
		local before = #run.views
		for _ = 1, 100 do
			run.request("ready")
		end
		check.truthy(#run.views - before <= 6, "at most six answers in a second")
	end,
	["buttons work again if an answer is lost"] = function()
		local run = begin(4)
		run.now += 5
		for _ = 1, 10 do
			run.request("ready")
		end
		local count = #run.views
		run.tap("Sell") -- over the limit, so the server ignores it
		check.equal(#run.views, count, "ignored")
		run.wait(2)
		run.tap("Sell")
		check.equal(run.view().phase, "result", "the next tap works")
	end,
	["leaving clears the player's shift"] = function()
		local run = begin(5)
		run.wait(1)
		run.tap("Sell")
		check.truthy(run.view().coins > 0, "sold")
		local players = run.game:GetService("Players")
		players.PlayerRemoving.fire(run.player)
		run.now += 2
		run.request("ready")
		check.equal(run.view().coins, 0, "a returning player starts fresh")
	end,
	["buttons fit and never overlap on phones and computers"] = function()
		local run = begin(6)
		checkLayout(run, "haggling")
		run.wait(1)
		run.tap("Sell")
		checkLayout(run, "result")
	end,
}
