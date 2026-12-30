--!strict
-- Owns every player's shift. Players only send the name of an action; this
-- service checks it, works out the result and sends back what they may see.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HaggleConfig = require(ReplicatedStorage.Shared.Config.HaggleConfig)
local HaggleTypes = require(ReplicatedStorage.Shared.Types.HaggleTypes)
local RateLimiter = require(ReplicatedStorage.Shared.Modules.RateLimiter)
local Shift = require(ReplicatedStorage.Shared.Modules.Shift)

type Session = { shift: HaggleTypes.ShiftState, limiter: RateLimiter.Limiter }

local ShopService = {}

local sessions: { [Player]: Session } = {}
local random = Random.new()

local function roll(): number
	return random:NextNumber()
end

function ShopService.start()
	local remotes = ReplicatedStorage.Remotes
	local request = remotes.Request
	local view = remotes.View

	request.OnServerEvent:Connect(function(player: Player, action: unknown)
		local session = sessions[player]
		if not session then
			-- Ignore a request that arrives after the player has left.
			if player.Parent ~= Players then
				return
			end
			session = {
				shift = Shift.new(roll),
				limiter = RateLimiter.new(HaggleConfig.maxRequestsPerSecond),
			}
			sessions[player] = session
		end
		if not RateLimiter.allow(session.limiter, os.clock()) then
			return
		end
		if action ~= "ready" then
			session.shift = Shift.act(session.shift, action, roll)
		end
		view:FireClient(player, Shift.view(session.shift))
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		sessions[player] = nil
	end)
end

return ShopService
