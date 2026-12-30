--!strict
-- Connects the buttons, the server and the customer on screen.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local HaggleTypes = require(ReplicatedStorage.Shared.Types.HaggleTypes)
local CustomerStage = require(script.Parent.CustomerStage)
local ShopScreen = require(script.Parent.Parent.UI.ShopScreen)

local REPLY_TIMEOUT = 1.5

local ShopController = {}

function ShopController.start()
	local remotes = ReplicatedStorage.Remotes
	local waiting = false
	local requestNumber = 0

	-- There is no walking in the prototype, so hide the thumbstick and lists.
	GuiService.TouchControlsEnabled = false
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
	end)

	local function send(action: string)
		if waiting then
			return
		end
		waiting = true
		requestNumber += 1
		local sent = requestNumber
		remotes.Request:FireServer(action)
		-- Never leave the buttons stuck if an answer goes missing.
		task.delay(REPLY_TIMEOUT, function()
			if requestNumber == sent then
				waiting = false
			end
		end)
	end

	local stage = CustomerStage.new()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local screen = ShopScreen.new(playerGui, send)

	remotes.View.OnClientEvent:Connect(function(view: HaggleTypes.PublicView)
		waiting = false
		stage:update(view)
		screen:update(view)
	end)

	send("ready")
end

return ShopController
