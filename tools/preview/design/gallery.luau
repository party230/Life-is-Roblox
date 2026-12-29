--!nocheck
-- DESIGN TOOL (not game code): one labelled-sheet cell per brainrot, for showing models to the owner before they spawn.
-- Usage (repo root):
--   lune run tools/preview/design/gallery.luau <mutation> <id,id,...> [yaw] [shots name] > build/gallery.json
--   node tools/preview/world.mjs build/gallery.json build/gallery build/gallery-shots.json
--   python3 tools/preview/design/sheet.py ...     (puts the cells on one sheet)

local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local roblox = require("@lune/roblox")
local Runtime = require("../runtime")
local V4 = require("./v4")
local CFrame, Vector3 = Runtime.CFrame, roblox.Vector3

local mutation = process.args[1] or "Normal"
local ids = string.split(process.args[2] or "", ",")
local yaw = tonumber(process.args[3] or "") or -28

local shots = {}
for i, id in ids do
	local pos = Vector3.new(i * 60, 0, 0) -- one line, so nothing stands behind another
	V4.Blocks.cyl(V4.world, "Pedestal", 5.4, 0.5, CFrame.new(pos - Vector3.new(0, 0.25, 0)), "#D8D8DC")
	local model = V4.brainrot(
		id,
		"Common",
		mutation,
		CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw), 0),
		{ nameplate = false }
	)
	-- bounds as the camera sees them (world x and y)
	local lo, hi = Vector3.new(-2.8, -0.5, 0), Vector3.new(2.8, 0, 0)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.99 and p.Name ~= "Bolt" and p.Name ~= "Sparkle" then
			local c, s = p.CFrame, p.Size / 2
			local half = Vector3.new(
				math.abs(c.RightVector.X) * s.X
					+ math.abs(c.UpVector.X) * s.Y
					+ math.abs(c.LookVector.X) * s.Z,
				math.abs(c.RightVector.Y) * s.X
					+ math.abs(c.UpVector.Y) * s.Y
					+ math.abs(c.LookVector.Y) * s.Z,
				0
			)
			local at = Vector3.new(c.Position.X - pos.X, c.Position.Y, 0)
			lo, hi = lo:Min(at - half), hi:Max(at + half)
		end
	end
	local mid, midX = (lo.Y + hi.Y) / 2, pos.X + (lo.X + hi.X) / 2
	local half = math.max((hi.Y - lo.Y) / 2 * 1.06, (hi.X - lo.X) / 2) * 1.05
	table.insert(shots, {
		name = if mutation == "Normal" then id else `{id}-{string.lower(mutation)}`,
		mode = "day",
		world = true,
		transparent = true,
		camera = { midX, mid + 5, pos.Z - 26 },
		target = { midX, mid, pos.Z },
		fov = math.deg(2 * math.atan(half / 24.5)),
		width = 480,
		height = 480,
		labelDistance = 0,
		shadowRadius = 14,
	})
end
fs.writeFile(`build/{process.args[4] or "gallery"}-shots.json`, serde.encode("json", shots))
print(Runtime.dump({}))
