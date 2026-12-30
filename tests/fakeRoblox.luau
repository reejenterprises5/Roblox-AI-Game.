--!nocheck
-- A pretend Roblox. It opens the place file that Rojo built and runs its real
-- scripts. Lune checks every property name and value type against Roblox's own
-- list, so a misspelt property fails here. It does NOT draw, play sound or copy
-- Roblox's engine, so it cannot replace a test in Roblox itself.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local fakeRoblox = {}

local current -- the pretend game being run; one at a time

-- Instances may be wrapped again on each access, so compare them with ==.
local function signalFor(owner, name)
	for _, entry in current.signals do
		if entry.owner == owner and entry.name == name then
			return entry.signal
		end
	end
	local handlers = {}
	local signal = {
		Connect = function(_, handler)
			table.insert(handlers, handler)
		end,
		fire = function(...)
			for _, handler in handlers do
				handler(...)
			end
		end,
		count = function()
			return #handlers
		end,
	}
	table.insert(current.signals, { owner = owner, name = name, signal = signal })
	return signal
end

for _, pair in {
	{ "TextButton", "Activated" },
	{ "RemoteEvent", "OnServerEvent" },
	{ "RemoteEvent", "OnClientEvent" },
	{ "Players", "PlayerRemoving" },
} do
	roblox.implementProperty(pair[1], pair[2], function(owner)
		return signalFor(owner, pair[2])
	end, function()
		error(pair[2] .. " cannot be set")
	end)
end

roblox.implementMethod("RemoteEvent", "FireServer", function(remote, ...)
	signalFor(remote, "OnServerEvent").fire(current.player, ...)
end)
roblox.implementMethod("RemoteEvent", "FireClient", function(remote, player, view)
	assert(player == current.player, "sent to the wrong player")
	table.insert(current.views, view)
	signalFor(remote, "OnClientEvent").fire(view)
end)
roblox.implementMethod("Instance", "WaitForChild", function(parent, name)
	return assert(parent:FindFirstChild(name), `{name} is missing from {parent.Name}`)
end)
roblox.implementMethod("RunService", "BindToRenderStep", function(_, _, _, step)
	table.insert(current.renderSteps, step)
end)
roblox.implementMethod("StarterGui", "SetCoreGuiEnabled", function() end)
roblox.implementMethod("Sound", "Play", function() end)
-- Tweens jump straight to the end.
roblox.implementMethod("TweenService", "Create", function(_, object, _, goals)
	return {
		Play = function()
			for key, value in goals do
				object[key] = value
			end
		end,
	}
end)
roblox.implementMethod("Model", "GetPivot", function(model)
	return model:FindFirstChild("Root").CFrame
end)
roblox.implementMethod("Model", "PivotTo", function(model, target)
	local change = target * model:FindFirstChild("Root").CFrame:Inverse()
	for _, part in model:GetChildren() do
		part.CFrame = change * part.CFrame
	end
end)

local function startSide(side)
	local cache = {}
	local function run(container)
		local environment
		environment = setmetatable({
			game = current.game,
			script = container,
			Instance = roblox.Instance,
			Enum = roblox.Enum,
			Vector3 = roblox.Vector3,
			CFrame = roblox.CFrame,
			Color3 = roblox.Color3,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			TweenInfo = { new = function() return {} end },
			Random = {
				new = function()
					return { NextNumber = function() return current.roll() end }
				end,
			},
			os = { clock = function() return current.now end },
			task = {
				delay = function(seconds, callback)
					table.insert(current.delayed, { at = current.now + seconds, callback = callback })
				end,
			},
			require = function(target)
				if type(target) == "string" then
					local node = container.Parent
					for step in string.gmatch(target, "[^/]+") do
						if step == ".." then
							node = node.Parent
						elseif step ~= "." then
							node = assert(node:FindFirstChild(step), `cannot find {target}`)
						end
					end
					target = node
				end
				assert(target.ClassName == "ModuleScript", "only modules can be required")
				local key = target:GetFullName()
				if cache[key] == nil then
					cache[key] = run(target)
				end
				return cache[key]
			end,
		}, { __index = getfenv and getfenv(0) or _G })
		return luau.load(container.Source, { debugName = `{side}:{container.Name}`, environment = environment })()
	end
	return run
end

function fakeRoblox.start(placeFile, roll)
	local place = roblox.deserializePlace(fs.readFile(placeFile))
	current = {
		game = place,
		roll = roll,
		now = 100,
		signals = {},
		views = {},
		delayed = {},
		renderSteps = {},
	}
	local players = place:GetService("Players")
	local player = roblox.Instance.new("Player")
	player.Name = "Tester"
	player.Parent = players
	local gui = roblox.Instance.new("PlayerGui")
	gui.Name = "PlayerGui"
	gui.Parent = player
	current.player = player
	players.LocalPlayer = player
	current.gui = gui
	-- Roblox always makes a camera on the player's device.
	local workspace = place:GetService("Workspace")
	local camera = roblox.Instance.new("Camera")
	camera.Parent = workspace
	workspace.CurrentCamera = camera

	startSide("server")(place:GetService("ServerScriptService"):FindFirstChild("Server"))
	startSide("client")(place:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Client"))

	local run = current
	function run.wait(seconds)
		run.now += seconds
		for index = #run.delayed, 1, -1 do
			if run.delayed[index].at <= run.now then
				table.remove(run.delayed, index).callback()
			end
		end
		for _, step in run.renderSteps do
			step(1 / 60)
		end
	end
	function run.view()
		return run.views[#run.views]
	end
	function run.find(name)
		return assert(gui:FindFirstChild(name, true), `{name} is not on screen`)
	end
	-- Taps like a person: only a button that is really showing can be tapped.
	function run.tap(name)
		local button = run.find(name)
		local node = button
		while node.ClassName ~= "ScreenGui" do
			assert(node.Visible ~= false, `{name} is hidden`)
			node = node.Parent
		end
		signalFor(button, "Activated").fire()
	end
	function run.request(...)
		place:GetService("ReplicatedStorage").Remotes.Request:FireServer(...)
	end
	return run
end

-- Where everything lands on a screen of this size, in pixels.
function fakeRoblox.layout(run, width, height)
	local found = {}
	local function visit(parent, x, y, w, h, depth)
		for _, child in parent:GetChildren() do
			if not child:IsA("GuiObject") or child.Visible == false then
				continue
			end
			local position, size = child.Position, child.Size
			local rect = {
				object = child,
				name = child.Name,
				depth = depth,
				x = x + w * position.X.Scale + position.X.Offset,
				y = y + h * position.Y.Scale + position.Y.Offset,
				w = w * size.X.Scale + size.X.Offset,
				h = h * size.Y.Scale + size.Y.Offset,
			}
			table.insert(found, rect)
			visit(child, rect.x, rect.y, rect.w, rect.h, depth + 1)
		end
	end
	visit(run.gui.ShopScreen, 0, 0, width, height, 0)
	return found
end

return fakeRoblox
