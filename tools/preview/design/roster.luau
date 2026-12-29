--!nocheck
-- DESIGN PROPOSAL (not game code): the v4 roster and mutation looks on a studded stage, with the real Kit and
-- VariantLook. Usage (repo root): lune run tools/preview/design/roster.luau > build/roster.json
-- then: node tools/preview/world.mjs build/roster.json assets/mockups/v4 tools/preview/design/roster-shots.json

local Runtime = require("../runtime")
local V4 = require("./v4")
local roblox = require("@lune/roblox")
local Vector3 = roblox.Vector3
local CFrame = Runtime.CFrame
local Blocks = V4.Blocks
local world = V4.world

Blocks.box(
	world,
	"Stage",
	Vector3.new(160, 1, 160),
	CFrame.new(0, -0.5, 0),
	Blocks.FLOOR_BLUE,
	{ studs = true }
)

local function pedestal(pos, color)
	Blocks.cyl(world, "Pedestal", 5.4, 1.6, CFrame.new(pos + Vector3.new(0, 0.8, 0)), "#D8D8DC")
	Blocks.cyl(world, "Rim", 5.8, 0.3, CFrame.new(pos + Vector3.new(0, 0.2, 0)), color, {
		material = roblox.Enum.Material.Neon,
	})
end

-- front row: one of each, at different rarities (any brainrot can roll any rarity)
for i, entry in
	{
		{ "brr_brr_patapim", "Epic" },
		{ "tung_tung_tung_sahur", "Common" },
		{ "ballerina_cappuccina", "Rare" },
		{ "tralalero_tralala", "Legendary" },
		{ "bombardiro_crocodilo", "Uncommon" },
		{ "cappuccino_assassino", "Mythic" },
	}
do
	local pos = Vector3.new((i - 3.5) * 9, 0, 0)
	pedestal(pos, V4.RARITY[entry[2]].color)
	V4.brainrot(
		entry[1],
		entry[2],
		"Normal",
		CFrame.new(pos + Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, math.rad(-22), 0),
		{ typeLine = true }
	)
end

-- back stage: Gold / Rainbow / Dark rows
for row, mutation in { "Gold", "Rainbow", "Dark" } do
	for i, id in V4.ROSTER do
		local pos = Vector3.new((i - 3.5) * 9 + 200, (row - 1) * 3, (row - 1) * 11)
		Blocks.box(
			world,
			"Step",
			Vector3.new(60, 3 * (row - 1) + 1, 11),
			CFrame.new(200, (3 * (row - 1) + 1) / 2 - 1, pos.Z),
			Blocks.FLOOR_BLUE,
			{ studs = true }
		)
		V4.brainrot(
			id,
			"Rare",
			mutation,
			CFrame.new(pos) * CFrame.Angles(0, math.rad(-22), 0),
			{ nameplate = i == 6 and "mutation" or false }
		)
	end
end

print(Runtime.dump({}))
