--!strict
-- Frigo Camelo: a camel whose body is a refrigerator, in four big brown boots.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#D9A762"
local FUR_DARK = "#B07F3E"
local BOOT = "#8A5528"

return function(): Model
	local k = Kit.new("Frigo Camelo", 6.9, 3.2)
	Shapes.fridge(k, "Fridge", V(2.5, 2.7, 2.7), V(0, 2.75, 0.3), "#DCE6EC")
	for i = 0, 3 do
		k:blob(`Frost{i}`, V(0.8, 0.3, 0.3), V(-0.9 + i * 0.6, 1.5, -1.06), "#FFFFFF", nil, DETAIL)
	end
	k:box("Magnet", V(0.3, 0.3, 0.1), V(-0.7, 3.65, -1.1), "#E8433B", DETAIL)
	k:box("Note", V(0.5, 0.6, 0.06), V(-0.55, 2.65, -1.1), "#FFF3A8", DETAIL, V(0, 0, 8))
	-- hump, neck and head
	k:blob("Hump", V(1.7, 1.5, 1.6), V(0, 4.2, 0.85), FUR)
	k:blob("HumpTuft", V(0.9, 0.55, 0.9), V(0, 4.85, 0.85), FUR_DARK)
	k:blob("NeckBase", V(1.5, 1.0, 1.4), V(0, 4.15, -0.5), FUR)
	k:limb("Neck", V(0, 4.0, -0.5), V(0, 5.65, -1.05), 1.0, FUR)
	k:blob("Head", V(1.35, 1.25, 1.6), V(0, 5.95, -1.25), FUR)
	k:blob("Muzzle", V(1.15, 0.95, 1.2), V(0, 5.65, -2.1), "#E8C48C")
	k:blob("Lip", V(1.0, 0.45, 0.8), V(0, 5.35, -2.15), "#E8C48C")
	k:box("Mouth", V(0.8, 0.08, 0.1), V(0, 5.5, -2.62), "#5B3A22", DETAIL)
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.16, 0.2, 0.12), V(side * 0.22, 5.82, -2.66), "#5B3A22", nil, DETAIL)
		k:blob(`Ear{side}`, V(0.5, 0.32, 0.26), V(side * 0.78, 6.3, -0.85), FUR_DARK, V(0, 0, side * 24))
		k:blob(`Lid{side}`, V(0.52, 0.28, 0.4), V(side * 0.46, 6.4, -1.78), FUR_DARK)
		for i, z in { -0.6, 1.2 } do
			k:post(`Leg{side}{i}`, 0.8, 0.6, V(side * 0.78, 1.15, z), FUR)
			Shapes.boot(k, `Boot{side}{i}`, V(side * 0.78, 0, z), BOOT, 1.0, "#F1E3C6")
		end
	end
	k:eyes(6.22, 0.46, -1.82, 0.42)
	k:blob("ForelockTuft", V(0.6, 0.45, 0.6), V(0, 6.6, -1.0), FUR_DARK)
	k:limb("Tail", V(0, 3.4, 1.6), V(0, 2.5, 2.1), 0.18, FUR)
	k:blob("TailTuft", V(0.32, 0.6, 0.32), V(0, 2.25, 2.18), FUR_DARK)

	return k:finish({ idle = "sway" })
end
