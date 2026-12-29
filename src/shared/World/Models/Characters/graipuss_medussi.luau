--!strict
-- Graipuss Medussi: a big purple jellyfish with a grape stalk on top, a happy face and curling tentacles. It floats.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local PURPLE = "#8A4FC4"
local PURPLE_DARK = "#6A35A3"
local LILAC = "#C79BEA"

return function(): Model
	local k = Kit.new("Graipuss Medussi", 5.6, 3.6)
	k:blob("Bell", V(3.7, 3.0, 3.6), V(0, 3.9, 0), PURPLE)
	k:blob("BellShine", V(1.1, 0.7, 0.8), V(-0.85, 4.95, -0.75), "#B783E3", V(-24, 0, 28))
	-- frilly rim of grapes
	for i = 0, 11 do
		local a = i * math.pi / 6
		k:blob(
			`Grape{i}`,
			V(0.95, 0.9, 0.95),
			V(math.sin(a) * 1.55, 3.15, math.cos(a) * 1.5),
			if i % 2 == 0 then PURPLE_DARK else PURPLE
		)
	end
	-- stalk and leaf
	k:limb("Stalk", V(0, 5.2, 0), V(0.2, 6.0, 0.1), 0.24, "#7A5A2E")
	k:blob("Leaf", V(1.3, 0.16, 0.8), V(-0.5, 5.65, 0), "#5FAE45", V(0, 20, -20))
	k:blob("LeafB", V(0.9, 0.16, 0.6), V(0.75, 5.75, -0.1), "#4C9A38", V(0, -30, 18))
	-- face
	k:eyes(4.25, 0.62, -1.62, 0.78)
	Shapes.smile(k, 3.6, -1.82, 1.1, "#3A1C5C")
	for side = -1, 1, 2 do
		k:blob(
			`Blush{side}`,
			V(0.46, 0.28, 0.16),
			V(side * 1.12, 3.75, -1.46),
			"#F08BD0",
			V(0, side * -32, 0),
			DETAIL
		)
	end
	-- tentacles: each hangs down and curls outwards
	for i = 0, 7 do
		local a = i * math.pi / 4 + math.pi / 8
		local out = V(math.sin(a), 0, math.cos(a))
		local p0, p1, p2, p3 =
			V(0, 2.9, 0) + out * 0.95,
			V(0, 1.75, 0) + out * 1.25,
			V(0, 0.75, 0) + out * 1.0,
			V(0, 0.45, 0) + out * 1.75
		local c = if i % 2 == 0 then PURPLE else LILAC
		k:limb(`TentacleA{i}`, p0, p1, 0.52, c)
		k:limb(`TentacleB{i}`, p1, p2, 0.42, c)
		k:limb(`TentacleC{i}`, p2, p3, 0.32, c)
		k:blob(`JointA{i}`, V(0.52, 0.52, 0.52), p1, c)
		k:blob(`JointB{i}`, V(0.42, 0.42, 0.42), p2, c)
		k:blob(`Tip{i}`, V(0.44, 0.44, 0.44), p3 + V(0, 0.1, 0), c)
	end

	return k:finish({ hover = 1.5, idle = "fly" })
end
