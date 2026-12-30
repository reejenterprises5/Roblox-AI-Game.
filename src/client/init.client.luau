--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

ReplicatedStorage:WaitForChild("Shared")
ReplicatedStorage:WaitForChild("Remotes")

local ShopController = require(script:WaitForChild("Controllers"):WaitForChild("ShopController"))

ShopController.start()
