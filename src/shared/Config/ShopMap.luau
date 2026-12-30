--!strict
-- The shop, as plain parts. The player looks from behind the counter (+Z)
-- towards the door (-Z). Customers stand just past the counter at the origin.

export type Piece = {
	name: string,
	position: Vector3,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
}

local parts: { Piece } = {}

local function add(name: string, position: Vector3, size: Vector3, color: Color3, material: Enum.Material?)
	table.insert(parts, { name = name, position = position, size = size, color = color, material = material })
end

local WOOD = Color3.fromRGB(150, 98, 62)
local DARK_WOOD = Color3.fromRGB(104, 66, 44)
local WALL = Color3.fromRGB(108, 88, 158)
local TRIM = Color3.fromRGB(255, 200, 92)
local SKY = Color3.fromRGB(150, 220, 255)

-- Room
add("Floor", Vector3.new(0, -0.5, -2), Vector3.new(36, 1, 28), Color3.fromRGB(196, 160, 122), Enum.Material.WoodPlanks)
add("BackWallLeft", Vector3.new(-10.5, 7, -15), Vector3.new(15, 14, 1), WALL)
add("BackWallRight", Vector3.new(10.5, 7, -15), Vector3.new(15, 14, 1), WALL)
add("BackWallTop", Vector3.new(0, 11.75, -15), Vector3.new(6, 4.5, 1), WALL)
add("LeftWall", Vector3.new(-17.5, 7, -2), Vector3.new(1, 14, 26), WALL)
add("RightWall", Vector3.new(17.5, 7, -2), Vector3.new(1, 14, 26), WALL)
add("Skirting", Vector3.new(-10.5, 0.5, -14.4), Vector3.new(15, 1, 0.4), TRIM)
add("Skirting", Vector3.new(10.5, 0.5, -14.4), Vector3.new(15, 1, 0.4), TRIM)

-- Doorway and the bright street outside
add("DoorPost", Vector3.new(-3.25, 4.75, -14.6), Vector3.new(0.6, 9.5, 1), TRIM)
add("DoorPost", Vector3.new(3.25, 4.75, -14.6), Vector3.new(0.6, 9.5, 1), TRIM)
add("DoorTop", Vector3.new(0, 9.75, -14.6), Vector3.new(7.1, 0.6, 1), TRIM)
add("Street", Vector3.new(0, 5, -20), Vector3.new(12, 12, 1), SKY, Enum.Material.Neon)
add("Pavement", Vector3.new(0, -0.5, -18), Vector3.new(12, 1, 4), Color3.fromRGB(170, 170, 180))

-- Counter
add("CounterFront", Vector3.new(0, 1.4, 3.5), Vector3.new(16, 2.8, 2), WOOD, Enum.Material.WoodPlanks)
add("CounterTop", Vector3.new(0, 2.95, 3.5), Vector3.new(16.6, 0.3, 2.6), DARK_WOOD, Enum.Material.Wood)
add("Till", Vector3.new(5, 3.7, 3.5), Vector3.new(1.6, 1.2, 1.2), Color3.fromRGB(230, 92, 92))
add("TillScreen", Vector3.new(5, 4.6, 3.3), Vector3.new(1.2, 0.6, 0.3), Color3.fromRGB(140, 255, 180), Enum.Material.Neon)

-- Shelves with odd stock on each side
local STOCK = {
	Color3.fromRGB(255, 122, 122),
	Color3.fromRGB(122, 214, 255),
	Color3.fromRGB(255, 220, 110),
	Color3.fromRGB(160, 236, 140),
	Color3.fromRGB(226, 150, 255),
}
for _, side in { -1, 1 } do
	for level = 1, 3 do
		local y = level * 2.6
		add("Shelf", Vector3.new(side * 10.5, y, -13.6), Vector3.new(11, 0.3, 1.8), DARK_WOOD, Enum.Material.Wood)
		for slot = 1, 5 do
			local height = 0.8 + ((slot * 3 + level * 2) % 4) * 0.3
			local colour = STOCK[(slot + level) % #STOCK + 1]
			local x = side * 10.5 + (slot - 3) * 2.1
			add("Stock", Vector3.new(x, y + 0.15 + height / 2, -13.6), Vector3.new(1, height, 1), colour)
		end
	end
end

return {
	parts = parts,
	cameraPosition = Vector3.new(0, 6.6, 11),
	cameraTarget = Vector3.new(0, 4.2, 0),
	customerSpot = Vector3.new(0, 0, 0),
	doorSpot = Vector3.new(0, 0, -17),
}
