--!strict
-- Shows the customer in the 3D shop: walking in, reacting and leaving.
-- Only looks; it decides nothing.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CustomerLooks = require(ReplicatedStorage.Shared.Config.CustomerLooks)
local HaggleTypes = require(ReplicatedStorage.Shared.Types.HaggleTypes)
local ShopMap = require(ReplicatedStorage.Shared.Config.ShopMap)

local WALK_SECONDS = 0.9
local SHAKE_SECONDS = 0.45

-- Brow angle in degrees (positive looks angry) and mouth size for each mood.
local FACES = {
	happy = { brow = 0, mouth = Vector3.new(1.2, 0.55, 0.2) },
	calm = { brow = 5, mouth = Vector3.new(1, 0.25, 0.2) },
	annoyed = { brow = 16, mouth = Vector3.new(0.8, 0.15, 0.2) },
	furious = { brow = 30, mouth = Vector3.new(1.1, 0.7, 0.2) },
}

local CustomerStage = {}
CustomerStage.__index = CustomerStage

local function buildModel(customerId: string): Model
	local model = Instance.new("Model")
	model.Name = "Customer"
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.CFrame = CFrame.new()
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.Parent = model
	model.PrimaryPart = root
	for _, info in CustomerLooks[customerId] do
		local part = Instance.new("Part")
		part.Name = info.name
		part.Size = info.size
		part.Color = info.color
		part.Shape = info.shape or Enum.PartType.Block
		part.Transparency = info.transparency or 0
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CFrame = CFrame.new(info.position)
		part.Parent = model
	end
	return model
end

function CustomerStage.new()
	local self = setmetatable({
		model = nil :: Model?,
		visitor = 0,
		moveStart = 0,
		from = ShopMap.doorSpot,
		to = ShopMap.customerSpot,
		shakeStart = -math.huge,
		hopStart = -math.huge,
	}, CustomerStage)

	RunService:BindToRenderStep("ShopStage", Enum.RenderPriority.Camera.Value + 1, function()
		self:step(os.clock())
	end)
	return self
end

function CustomerStage.step(self: any, now: number)
	local camera = Workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(ShopMap.cameraPosition, ShopMap.cameraTarget)
	end

	local model = self.model
	if not model then
		return
	end
	local progress = math.clamp((now - self.moveStart) / WALK_SECONDS, 0, 1)
	local position = self.from:Lerp(self.to, progress)
	if progress >= 1 and self.to == ShopMap.doorSpot then
		model:Destroy() -- out of the door and gone
		self.model = nil
		return
	end
	local bounce = if progress < 1
		then math.abs(math.sin(progress * math.pi * 4)) * 0.8
		else (math.sin(now * 2.5) + 1) * 0.06

	local hop = now - self.hopStart
	if hop < SHAKE_SECONDS then
		bounce += math.sin(hop / SHAKE_SECONDS * math.pi) * 0.9
	end
	local shake = now - self.shakeStart
	local sideways = if shake < SHAKE_SECONDS then math.sin(shake * 60) * 0.25 else 0

	local turn = if self.to == ShopMap.doorSpot then math.pi else 0
	model:PivotTo(CFrame.new(position + Vector3.new(sideways, bounce, 0)) * CFrame.Angles(0, turn, 0))
end

function CustomerStage.setFace(self: any, mood: string)
	local model = self.model
	local face = FACES[mood]
	if not model or not face then
		return
	end
	local rootFrame = model:GetPivot()
	for _, info in CustomerLooks[self.customerId] do
		local part = model:FindFirstChild(info.name)
		if info.name == "Mouth" then
			part.Size = face.mouth
		elseif info.name == "LeftBrow" or info.name == "RightBrow" then
			local side = if info.name == "LeftBrow" then -1 else 1
			part.CFrame = rootFrame * CFrame.new(info.position) * CFrame.Angles(0, 0, math.rad(face.brow * side))
		end
	end
end

function CustomerStage.update(self: any, view: HaggleTypes.PublicView)
	local now = os.clock()
	local arriving = view.phase == "haggling"
		and (self.model == nil or view.customerNumber ~= self.visitor or self.to == ShopMap.doorSpot)

	if arriving then
		if self.model then
			self.model:Destroy()
		end
		self.customerId = view.customerId
		self.visitor = view.customerNumber
		self.model = buildModel(view.customerId)
		self.model:PivotTo(CFrame.new(ShopMap.doorSpot))
		self.model.Parent = Workspace
		self.from, self.to, self.moveStart = ShopMap.doorSpot, ShopMap.customerSpot, now
	end

	self:setFace(if view.outcome == "sold" then "happy" else view.mood)

	local outcome = view.outcome
	if outcome == "hated" or outcome == "jokeFlopped" or outcome == "stormedOut" then
		self.shakeStart = now
	elseif outcome == "loved" or outcome == "jokeLanded" or outcome == "sold" or outcome == "cameBack" then
		self.hopStart = now
	end

	if view.phase ~= "haggling" and self.to ~= ShopMap.doorSpot then
		self.from, self.to, self.moveStart = ShopMap.customerSpot, ShopMap.doorSpot, now
	end
end

return CustomerStage
