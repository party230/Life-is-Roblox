--!strict
-- Cocofanto Elefanto: an elephant merged with a big coconut, cut open on top with coconut water inside.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local GREY = "#A5ACB6"
local GREY_DARK = "#858D98"

return function(): Model
	local k = Kit.new("Cocofanto Elefanto", 5.6, 3.6)
	Shapes.coconut(k, "Shell", V(3.6, 3.4, 3.7), V(0, 2.45, 0.45))
	k:post("MeatRim", 0.36, 2.3, V(0, 3.88, 0.55), "#5B3519", V(8, 0, 0))
	k:post("Meat", 0.4, 2.05, V(0, 3.92, 0.55), "#FBF7EA", V(8, 0, 0))
	k:post("Water", 0.42, 1.45, V(0, 3.94, 0.55), "#BDE8F5", V(8, 0, 0))
	k:limb("Straw", V(0.25, 3.9, 0.6), V(0.7, 5.3, 1.0), 0.18, "#F0569A")
	k:limb("StrawTop", V(0.7, 5.3, 1.0), V(1.25, 5.45, 0.85), 0.18, "#F0569A")
	Shapes.elephantHead(k, V(0, 3.75, -1.5), 0.95, GREY, "#E9B3A6")
	for side = -1, 1, 2 do
		for i, z in { -0.55, 1.45 } do
			k:post(`Leg{side}{i}`, 1.4, 0.98, V(side * 0.88, 0.8, z), GREY)
			k:post(`Foot{side}{i}`, 0.35, 1.12, V(side * 0.88, 0.18, z), GREY_DARK)
			for t = -1, 1 do
				k:blob(
					`Nail{side}{i}{t}`,
					V(0.26, 0.26, 0.2),
					V(side * 0.88 + t * 0.32, 0.18, z - 0.52 + math.abs(t) * 0.09),
					"#F4EBD8",
					nil,
					DETAIL
				)
			end
		end
	end
	k:limb("Tail", V(0, 2.8, 2.2), V(0.1, 1.9, 2.75), 0.16, GREY)
	k:blob("TailTuft", V(0.3, 0.55, 0.3), V(0.12, 1.7, 2.8), "#5B3519")

	return k:finish({ idle = "bob" })
end
