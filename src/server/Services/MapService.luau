--!strict
-- Builds the shop from plain parts listed in Config/ShopMap.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ShopMap = require(ReplicatedStorage.Shared.Config.ShopMap)

local MapService = {}

function MapService.start()
	local folder = Instance.new("Folder")
	folder.Name = "Shop"
	for _, piece in ShopMap.parts do
		local part = Instance.new("Part")
		part.Name = piece.name
		part.Anchored = true
		part.Size = piece.size
		part.CFrame = CFrame.new(piece.position)
		part.Color = piece.color
		part.Material = piece.material or Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = folder
	end
	folder.Parent = Workspace
end

return MapService
