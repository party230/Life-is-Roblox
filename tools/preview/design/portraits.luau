--!nocheck
-- DESIGN PROPOSAL (not game code): the roster on empty space, for the UI mockups' cut-out portraits.
-- Usage (repo root): lune run tools/preview/design/portraits.luau > build/portraits.json
-- then: node tools/preview/world.mjs build/portraits.json tools/mockups/v4/art tools/preview/design/portraits-shots.json
-- (the shots file is written by this script: one square shot per brainrot and mutation)

local fs = require("@lune/fs")
local net = require("@lune/serde")
local roblox = require("@lune/roblox")
local Runtime = require("../runtime")
local V4 = require("./v4")
local CFrame, Vector3 = Runtime.CFrame, roblox.Vector3

local shots = {}
for row, mutation in { "Normal", "Gold", "Rainbow", "Dark" } do
	for col, id in V4.ROSTER do
		local pos = Vector3.new((row * #V4.ROSTER + col) * 40, 0, 0) -- one line, so nothing stands behind another
		local model = V4.brainrot(
			id,
			"Common",
			mutation,
			CFrame.new(pos) * CFrame.Angles(0, math.rad(-24), 0),
			{ nameplate = false }
		)
		local lo, hi = math.huge, -math.huge
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 0.99 and p.Material.Name ~= "Neon" then
				lo = math.min(lo, p.CFrame.Position.Y - p.Size.Y / 2)
				hi = math.max(hi, p.CFrame.Position.Y + p.Size.Y / 2)
			end
		end
		local mid = (lo + hi) / 2
		table.insert(shots, {
			name = if mutation == "Normal" then id else `{id}-{string.lower(mutation)}`,
			mode = "day",
			world = true,
			transparent = true,
			camera = { pos.X, mid + 2, pos.Z - 26 },
			target = { pos.X, mid, pos.Z },
			fov = 17,
			width = 360,
			height = 360,
			labelDistance = 0,
			shadowRadius = 14,
		})
	end
end
fs.writeFile("tools/preview/design/portraits-shots.json", net.encode("json", shots))
print(Runtime.dump({}))
