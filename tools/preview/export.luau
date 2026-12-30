--!nocheck
-- Writes what the game would show at a few moments to build/preview.json.
-- Usage (repository root): rojo build -o build/game.rbxl && lune run tools/preview/export
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local check = require("../../tests/check")
local fakeRoblox = require("../../tests/fakeRoblox")

local WIDTH, HEIGHT = 740, 330

local function colour(value)
	return { value.R, value.G, value.B }
end

local function capture(run, name)
	local shot = { name = name, width = WIDTH, height = HEIGHT, parts = {}, ui = {} }
	local workspace = run.game:GetService("Workspace")
	for _, part in workspace:GetDescendants() do
		if part.ClassName == "Part" and (part.Transparency or 0) < 1 then
			table.insert(shot.parts, {
				size = { part.Size.X, part.Size.Y, part.Size.Z },
				cframe = { part.CFrame:GetComponents() },
				color = colour(part.Color),
				neon = part.Material.Name == "Neon",
			})
		end
	end
	local camera = workspace.CurrentCamera
	shot.camera = { camera.CFrame:GetComponents() }
	for _, rect in fakeRoblox.layout(run, WIDTH, HEIGHT) do
		local object = rect.object
		local limit = object:FindFirstChildOfClass("UITextSizeConstraint")
		local corner = object:FindFirstChildOfClass("UICorner")
		local stroke = object:FindFirstChildOfClass("UIStroke")
		local isText = object.ClassName == "TextLabel"
		table.insert(shot.ui, {
			x = rect.x, y = rect.y, w = rect.w, h = rect.h,
			background = if object.BackgroundTransparency == 1 then nil else colour(object.BackgroundColor3),
			text = if isText then object.Text else nil,
			color = if isText then colour(object.TextColor3) else nil,
			maxSize = limit and limit.MaxTextSize,
			radius = corner and corner.CornerRadius.Offset,
			stroke = stroke and { color = colour(stroke.Color), width = stroke.Thickness },
		})
	end
	return shot
end

local shots, seen = {}, {}
for seed = 1, 30 do
	local run = fakeRoblox.start("build/game.rbxl", check.seeded(seed * 1000))
	local id = run.view().customerId
	if seen[id] then
		continue
	end
	seen[id] = true
	run.wait(2)
	table.insert(shots, capture(run, id .. "-greeting"))
	run.tap("Move_firm")
	run.wait(2)
	table.insert(shots, capture(run, id .. "-after-firm"))
	run.tap("Sell")
	table.insert(shots, capture(run, id .. "-sold"))
end
fs.writeFile("build/preview.json", serde.encode("json", shots))
print(#shots .. " pictures written to build/preview.json")
