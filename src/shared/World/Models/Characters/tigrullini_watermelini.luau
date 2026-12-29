--!strict
-- Tigrullini Watermelini: a tiger with a watermelon for a body, and a bite out of it showing the red inside.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#F28A25"
local BLACK = "#2A1C1A"

return function(): Model
	local k = Kit.new("Tigrullini Watermelini", 5.2, 3.4)
	Shapes.melon(k, "Melon", 3.0, 4.0, V(0, 2.55, 0.45), "z")
	k:blob("Neck", V(1.8, 1.8, 1.3), V(0, 3.0, -1.15), FUR)
	Shapes.tigerHead(k, V(0, 3.8, -1.7), 1)
	-- the bite: rind, flesh and pips on one side
	for side = -1, 1, 2 do
		k:blob(`BiteRind{side}`, V(0.5, 1.5, 1.7), V(side * 1.32, 2.85, 0.85), "#E9F7D0")
		k:blob(`Bite{side}`, V(0.56, 1.25, 1.45), V(side * 1.34, 2.85, 0.85), "#F0485A")
		for i = 0, 4 do
			local a = i * 2 * math.pi / 5
			k:blob(
				`Pip{side}{i}`,
				V(0.12, 0.2, 0.12),
				V(side * 1.58, 2.85 + math.cos(a) * 0.32, 0.85 + math.sin(a) * 0.36),
				"#231F1A",
				nil,
				DETAIL
			)
		end
		for i, z in { -0.75, 1.55 } do
			k:post(`Leg{side}{i}`, 1.6, 0.78, V(side * 0.82, 1.05, z), FUR)
			for s = 0, 1 do
				k:post(`LegStripe{side}{i}{s}`, 0.16, 0.82, V(side * 0.82, 1.45 - s * 0.38, z), BLACK)
			end
			k:blob(`Paw{side}{i}`, V(0.98, 0.55, 1.2), V(side * 0.84, 0.27, z - 0.18), "#FFF4E2")
		end
	end
	local bend = V(0, 3.3, 3.1)
	k:limb("Tail", V(0, 2.8, 2.3), bend, 0.36, FUR)
	k:limb("TailTop", bend, V(0, 4.5, 3.2), 0.34, FUR)
	k:blob("TailBend", V(0.4, 0.4, 0.4), bend, BLACK)
	k:blob("TailTip", V(0.44, 0.7, 0.44), V(0, 4.6, 3.2), BLACK)

	return k:finish({ idle = "bob" })
end
