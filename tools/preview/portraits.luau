--!nocheck
-- The brainrot pictures on the screens: every ViewportFrame that ui.luau found, with the same model and look, seen
-- by the card's own camera. Run between ui.luau and ui.mjs (see README.md):
--   lune run tools/preview/portraits.luau > build/portraits.json
--   node tools/preview/world.mjs build/portraits.json build/portraits build/portraits-shots.json

local fs = require("@lune/fs")
local serde = require("@lune/serde")
local Runtime = require("./runtime")
local CFrame = Runtime.CFrame

local Models = Runtime.load("src/shared/World/Models/init.luau")
local Variants = Runtime.load("src/shared/World/Variants.luau")

local shots, seen = {}, {}
local function visit(node)
	if type(node) ~= "table" then
		return
	end
	local b = node.brainrot
	if b then
		local name = `{b.species}-{b.variant}-{b.size[1]}x{b.size[2]}`
		if not seen[name] then
			seen[name] = true
			local model = Models.build(b.species, "Common")
			Variants.apply(model, b.variant)
			local x = #shots * 40 -- one line, so nothing stands behind another
			Runtime.place(model, CFrame.new(x, 0, 0) * CFrame.Angles(0, b.turn, 0))
			model.Parent = Runtime.workspace
			table.insert(shots, {
				name = name,
				mode = "day",
				world = true,
				transparent = true,
				camera = { b.camera[1] + x, b.camera[2], b.camera[3] },
				target = {
					b.camera[1] + x + b.look[1] * 10,
					b.camera[2] + b.look[2] * 10,
					b.camera[3] + b.look[3] * 10,
				},
				fov = b.fov,
				width = b.size[1] * 3,
				height = b.size[2] * 3,
				labelDistance = 0,
				shadowRadius = 14,
			})
		end
	end
	for _, child in node do
		visit(child)
	end
end
visit(serde.decode("json", fs.readFile("build/ui.json")))
fs.writeFile("build/portraits-shots.json", serde.encode("json", shots))
print(Runtime.dump({}))
