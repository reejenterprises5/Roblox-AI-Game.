--!strict
-- How each customer is built from plain parts. Positions are relative to the
-- floor under the customer, who faces +Z (towards the player).
-- Every look needs parts named LeftBrow, RightBrow and Mouth for expressions.

export type LookPart = {
	name: string,
	position: Vector3,
	size: Vector3,
	color: Color3,
	shape: Enum.PartType?,
	transparency: number?,
}

local BLACK = Color3.fromRGB(30, 26, 40)
local WHITE = Color3.fromRGB(255, 255, 255)

local function face(y: number, z: number, spread: number, browColor: Color3): { LookPart }
	return {
		{ name = "LeftEye", position = Vector3.new(-spread, y, z), size = Vector3.new(0.7, 0.8, 0.2), color = WHITE },
		{ name = "RightEye", position = Vector3.new(spread, y, z), size = Vector3.new(0.7, 0.8, 0.2), color = WHITE },
		{ name = "LeftPupil", position = Vector3.new(-spread, y - 0.05, z + 0.1), size = Vector3.new(0.3, 0.4, 0.2), color = BLACK },
		{ name = "RightPupil", position = Vector3.new(spread, y - 0.05, z + 0.1), size = Vector3.new(0.3, 0.4, 0.2), color = BLACK },
		{ name = "LeftBrow", position = Vector3.new(-spread, y + 0.65, z + 0.1), size = Vector3.new(0.9, 0.18, 0.2), color = browColor },
		{ name = "RightBrow", position = Vector3.new(spread, y + 0.65, z + 0.1), size = Vector3.new(0.9, 0.18, 0.2), color = browColor },
		{ name = "Mouth", position = Vector3.new(0, y - 0.95, z + 0.1), size = Vector3.new(1, 0.3, 0.2), color = BLACK },
	}
end

local function look(body: { LookPart }, faceParts: { LookPart }): { LookPart }
	for _, part in faceParts do
		table.insert(body, part)
	end
	return body
end

local SLIME = Color3.fromRGB(110, 224, 120)
local BONE = Color3.fromRGB(240, 236, 220)
local CAPE = Color3.fromRGB(150, 30, 60)
local SUIT = Color3.fromRGB(46, 40, 66)
local PALE = Color3.fromRGB(214, 206, 236)

local looks: { [string]: { LookPart } } = {
	slime = look({
		{ name = "Puddle", position = Vector3.new(0, 0.4, 0), size = Vector3.new(5, 0.8, 4.4), color = SLIME },
		{ name = "Body", position = Vector3.new(0, 2.6, 0), size = Vector3.new(4, 4, 3.6), color = SLIME },
		{ name = "Top", position = Vector3.new(0, 5, 0), size = Vector3.new(3, 1.2, 2.8), color = SLIME },
		{ name = "Drip", position = Vector3.new(1.2, 5.9, 0), size = Vector3.new(0.7, 0.8, 0.7), color = SLIME },
	}, face(4, 1.85, 0.85, Color3.fromRGB(40, 120, 60))),

	vampire = look({
		{ name = "Legs", position = Vector3.new(0, 1, 0), size = Vector3.new(1.8, 2, 1.2), color = SUIT },
		{ name = "Body", position = Vector3.new(0, 2.9, 0), size = Vector3.new(2.4, 2.2, 1.4), color = SUIT },
		{ name = "Shirt", position = Vector3.new(0, 3.1, 0.72), size = Vector3.new(0.9, 1.6, 0.1), color = WHITE },
		{ name = "Cape", position = Vector3.new(0, 2.7, -0.9), size = Vector3.new(4.2, 4.6, 0.3), color = CAPE },
		{ name = "LeftCollar", position = Vector3.new(-1.6, 4.3, -0.4), size = Vector3.new(0.4, 1.4, 1.2), color = CAPE },
		{ name = "RightCollar", position = Vector3.new(1.6, 4.3, -0.4), size = Vector3.new(0.4, 1.4, 1.2), color = CAPE },
		{ name = "Head", position = Vector3.new(0, 5.2, 0), size = Vector3.new(2.4, 2.5, 2.1), color = PALE },
		{ name = "Hair", position = Vector3.new(0, 6.6, -0.1), size = Vector3.new(2.6, 0.5, 2.3), color = BLACK },
		{ name = "LeftFang", position = Vector3.new(-0.3, 4.3, 1.25), size = Vector3.new(0.15, 0.35, 0.15), color = WHITE },
		{ name = "RightFang", position = Vector3.new(0.3, 4.3, 1.25), size = Vector3.new(0.15, 0.35, 0.15), color = WHITE },
	}, face(5.4, 1.05, 0.6, BLACK)),

	skeleton = look({
		{ name = "LeftLeg", position = Vector3.new(-0.6, 1, 0), size = Vector3.new(0.4, 2, 0.4), color = BONE },
		{ name = "RightLeg", position = Vector3.new(0.6, 1, 0), size = Vector3.new(0.4, 2, 0.4), color = BONE },
		{ name = "Hips", position = Vector3.new(0, 2.1, 0), size = Vector3.new(1.7, 0.4, 0.8), color = BONE },
		{ name = "Spine", position = Vector3.new(0, 3.2, 0), size = Vector3.new(0.4, 2.2, 0.4), color = BONE },
		{ name = "RibLow", position = Vector3.new(0, 2.9, 0), size = Vector3.new(1.7, 0.25, 1), color = BONE },
		{ name = "RibMid", position = Vector3.new(0, 3.4, 0), size = Vector3.new(2.1, 0.25, 1), color = BONE },
		{ name = "RibTop", position = Vector3.new(0, 3.9, 0), size = Vector3.new(2.5, 0.25, 1), color = BONE },
		{ name = "LeftArm", position = Vector3.new(-1.6, 3, 0), size = Vector3.new(0.35, 2, 0.35), color = BONE },
		{ name = "RightArm", position = Vector3.new(1.6, 3, 0), size = Vector3.new(0.35, 2, 0.35), color = BONE },
		{ name = "Skull", position = Vector3.new(0, 5.5, 0), size = Vector3.new(2.5, 2.4, 2.1), color = BONE },
		{ name = "HatBrim", position = Vector3.new(0, 6.8, 0), size = Vector3.new(3.4, 0.25, 3), color = SUIT },
		{ name = "HatTop", position = Vector3.new(0, 7.3, 0), size = Vector3.new(2, 0.9, 1.8), color = SUIT },
	}, face(5.7, 1.05, 0.6, BLACK)),
}

return looks
