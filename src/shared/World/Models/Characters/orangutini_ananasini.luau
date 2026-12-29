--!strict
-- Orangutini Ananasini: an orangutan with a pineapple body, long orange arms and pineapple leaves for hair.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#D9621E"
local FUR_DARK = "#B34C12"
local FACE = "#8A5A48"

return function(): Model
	local k = Kit.new("Orangutini Ananasini", 6.3, 3.4)
	Shapes.pineapple(k, "Fruit", 2.7, 3.5, V(0, 2.55, 0), false)
	k:blob("Head", V(2.3, 2.0, 1.9), V(0, 4.75, -0.1), FUR)
	for side = -1, 1, 2 do
		k:blob(`CheekPad{side}`, V(0.8, 1.35, 0.6), V(side * 0.85, 4.6, -0.6), FACE)
		k:blob(`EyePatch{side}`, V(0.8, 0.72, 0.4), V(side * 0.4, 4.95, -0.86), "#A97560")
	end
	k:blob("Muzzle", V(1.35, 0.95, 0.9), V(0, 4.3, -0.95), "#A97560")
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.13, 0.1, 0.1), V(side * 0.13, 4.6, -1.32), "#3A211A", nil, DETAIL)
	end
	Shapes.smile(k, 4.15, -1.38, 0.85, "#3A211A")
	k:eyes(4.98, 0.4, -1.02, 0.44)
	k:blob("Beard", V(1.2, 0.8, 0.7), V(0, 3.75, -0.75), FUR_DARK)
	Shapes.crown(k, "Crown", V(0, 5.6, -0.05), 0.75)
	for side = -1, 1, 2 do
		-- long arms with hands almost at the ground
		local shoulder, elbow, hand =
			V(side * 1.15, 3.6, 0), V(side * 2.05, 2.6, 0.05), V(side * 2.05, 1.15, -0.4)
		k:blob(`Shoulder{side}`, V(0.95, 0.95, 0.95), shoulder, FUR)
		k:limb(`UpperArm{side}`, shoulder, elbow, 0.72, FUR)
		k:blob(`Elbow{side}`, V(0.76, 0.76, 0.76), elbow, FUR)
		k:limb(`Forearm{side}`, elbow, hand, 0.62, FUR)
		k:blob(`Hand{side}`, V(0.72, 0.8, 0.6), hand + V(0, -0.2, 0), FACE)
		for f = -1, 1 do
			k:limb(
				`Finger{side}{f}`,
				hand + V(f * 0.2, -0.4, -0.05),
				hand + V(f * 0.22, -0.82, -0.12),
				0.2,
				FACE
			)
		end
		k:post(`Leg{side}`, 0.9, 0.78, V(side * 0.72, 0.7, 0), FUR)
		k:blob(`Foot{side}`, V(0.95, 0.5, 1.45), V(side * 0.78, 0.25, -0.35), FACE)
	end

	return k:finish({ idle = "bob" })
end
