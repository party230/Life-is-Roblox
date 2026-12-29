--!strict
-- Lirili Larila: an elephant with a cactus body, walking upright in big sandals. The alarm clock is from the meme (it
-- controls time).

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local CACTUS = "#58A845"
local CACTUS_DARK = "#3B7F33"
local GREY = "#9AA3AE"
local STRAP = "#8A5528"

return function(): Model
	local k = Kit.new("Lirili Larila", 6.3, 3.2)
	k:blob("Cactus", V(2.5, 4.0, 2.4), V(0, 2.75, 0.1), CACTUS)
	for i = 0, 3 do
		k:blob(`Rib{i}`, V(0.85, 4.05, 2.48), V(0, 2.75, 0.1), CACTUS_DARK, V(0, i * 45 + 22.5, 0))
	end
	-- spines
	for i = 0, 17 do
		local y = -1.35 + (i % 6) * 0.5
		local a = i * 2.39996
		local r = 1.2 * math.sqrt(1 - (y / 2.0) ^ 2)
		local at = V(math.sin(a) * r, 2.75 + y, 0.1 + math.cos(a) * r)
		k:limb(`Spine{i}`, at, at + V(math.sin(a) * 0.24, 0.05, math.cos(a) * 0.24), 0.06, "#FFF7DA", DETAIL)
	end
	Shapes.elephantHead(k, V(0, 4.9, -0.15), 0.88, GREY, "#E9B3A6")
	k:blob("Flower", V(0.7, 0.32, 0.7), V(0, 5.88, 0), "#F0569A")
	k:blob("FlowerMid", V(0.3, 0.3, 0.3), V(0, 5.98, 0), "#FFD94A")
	for side = -1, 1, 2 do
		-- cactus arms
		local elbow = V(side * 1.85, 2.7, 0)
		k:limb(`Arm{side}`, V(side * 0.95, 2.85, 0), elbow, 0.62, CACTUS)
		k:blob(`Elbow{side}`, V(0.68, 0.68, 0.68), elbow, CACTUS)
		k:limb(`Forearm{side}`, elbow, elbow + V(0, 0.75, -0.15), 0.6, CACTUS)
		k:blob(`Hand{side}`, V(0.62, 0.7, 0.62), elbow + V(0, 0.85, -0.15), CACTUS)
		-- legs, feet and sandals
		k:post(`Leg{side}`, 1.0, 0.85, V(side * 0.68, 0.85, 0.05), GREY)
		k:blob(`Foot{side}`, V(1.05, 0.6, 1.6), V(side * 0.72, 0.42, -0.3), GREY)
		k:box(`Sole{side}`, V(1.25, 0.18, 1.95), V(side * 0.72, 0.09, -0.32), "#6B3F1D")
		k:box(`StrapFront{side}`, V(1.14, 0.36, 0.34), V(side * 0.72, 0.5, -0.62), STRAP)
		k:box(`StrapBack{side}`, V(1.0, 0.26, 0.3), V(side * 0.72, 0.68, 0.12), STRAP)
	end
	-- alarm clock on its chest
	k:rod("Clock", 0.35, 1.0, V(0, 2.3, -1.22), "#D9382F")
	k:rod("ClockFace", 0.38, 0.8, V(0, 2.3, -1.24), "#FFFFFF", DETAIL)
	k:box("HandA", V(0.07, 0.32, 0.06), V(0, 2.42, -1.45), "#1B1A20", DETAIL)
	k:box("HandB", V(0.24, 0.07, 0.06), V(0.09, 2.3, -1.45), "#1B1A20", DETAIL)
	for side = -1, 1, 2 do
		k:blob(`Bell{side}`, V(0.36, 0.28, 0.3), V(side * 0.3, 2.84, -1.22), "#F2C230", V(0, 0, side * -28))
	end

	return k:finish({ idle = "sway" })
end
