--!strict
-- Girafa Celeste: a giraffe astronaut with a watermelon body, a glass helmet and white space boots.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#F5C14B"
local SPOT = "#A8602A"
local SUIT = "#F2F4F7"
local TRIM = "#3F7FD9"

return function(): Model
	local k = Kit.new("Girafa Celeste", 7, 3.2)
	Shapes.melon(k, "Melon", 2.6, 3.5, V(0, 2.55, 0.5), "z")
	-- neck with spots, suit collar
	local from, to = V(0, 3.1, -0.65), V(0, 5.5, -1.15)
	k:limb("Neck", from, to, 0.95, FUR)
	k:blob("NeckBase", V(1.5, 1.1, 1.4), V(0, 3.15, -0.7), SUIT)
	for i = 0, 6 do
		local a = i * 2.39996
		k:blob(
			`Spot{i}`,
			V(0.42, 0.42, 0.42),
			from + (to - from) * (0.2 + i * 0.1) + V(math.sin(a) * 0.34, 0, math.cos(a) * 0.34),
			SPOT
		)
	end
	-- head
	k:blob("Head", V(1.25, 1.15, 1.4), V(0, 5.85, -1.35), FUR)
	k:blob("Muzzle", V(0.95, 0.8, 1.0), V(0, 5.6, -2.0), "#FBE3B0")
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.12, 0.14, 0.1), V(side * 0.18, 5.75, -2.46), "#5B3A22", nil, DETAIL)
		k:limb(`Horn{side}`, V(side * 0.3, 6.25, -1.15), V(side * 0.34, 6.72, -1.1), 0.14, FUR)
		k:blob(`HornTip{side}`, V(0.26, 0.26, 0.26), V(side * 0.34, 6.76, -1.1), SPOT)
		k:blob(`Ear{side}`, V(0.55, 0.3, 0.24), V(side * 0.75, 6.15, -1.05), FUR, V(0, 0, side * 16))
	end
	Shapes.smile(k, 5.42, -2.42, 0.5, "#5B3A22")
	k:eyes(6.02, 0.42, -1.88, 0.4)
	-- helmet
	k:blob("Helmet", V(2.7, 2.7, 2.8), V(0, 5.95, -1.45), "#BFE6FA", nil, { transparency = 0.72 })
	k:post("HelmetRing", 0.3, 1.95, V(0, 4.92, -1.4), TRIM)
	k:post("HelmetRingLow", 0.24, 1.6, V(0, 4.68, -1.25), SUIT)
	-- backpack
	k:box("Pack", V(1.4, 1.2, 0.95), V(0, 4.1, 0.75), SUIT)
	k:box("PackPanel", V(0.8, 0.12, 0.5), V(0, 4.74, 0.75), TRIM)
	for side = -1, 1, 2 do
		k:post(`Tank{side}`, 1.3, 0.42, V(side * 0.42, 4.2, 1.35), "#C9D1DA")
		for i, z in { -0.55, 1.5 } do
			k:post(`Leg{side}{i}`, 1.6, 0.6, V(side * 0.75, 1.4, z), FUR)
			k:blob(`LegSpot{side}{i}`, V(0.4, 0.42, 0.42), V(side * 0.9, 1.65, z - 0.1), SPOT)
			Shapes.boot(k, `Boot{side}{i}`, V(side * 0.75, 0, z), SUIT, 1.0, TRIM)
		end
	end
	k:limb("Tail", V(0, 3.0, 2.2), V(0, 2.0, 2.7), 0.16, FUR)
	k:blob("TailTuft", V(0.3, 0.55, 0.3), V(0, 1.8, 2.78), SPOT)

	return k:finish({ idle = "sway" })
end
