--!strict
-- Chimpanzini Bananini: a chimpanzee zipped into a banana, with its face, arms and legs sticking out.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local PEEL = "#FFD52E"
local PEEL_DARK = "#D9A81C"
local FUR = "#4A3326"
local FACE = "#D9A27C"

return function(): Model
	local k = Kit.new("Chimpanzini Bananini", 6.6, 3)
	-- a gently curved banana, tip on top
	k:blob("Banana", V(2.5, 3.4, 2.2), V(0, 2.65, 0), PEEL)
	k:blob("BananaTop", V(2.35, 3.0, 2.1), V(0, 4.3, 0.12), PEEL, V(8, 0, 0))
	k:blob("BananaNeck", V(1.2, 1.5, 1.1), V(0, 5.75, 0.4), PEEL, V(20, 0, 0))
	k:post("Stem", 0.7, 0.4, V(0, 6.4, 0.62), "#7A5A1E", V(20, 0, 0))
	for side = -1, 1, 2 do
		-- the peel folded back below the face
		k:blob(
			`Flap{side}`,
			V(0.85, 1.35, 0.2),
			V(side * 0.5, 3.2, -1.2),
			"#FFE98A",
			V(-10, side * -10, side * 24)
		)
		k:blob(
			`FlapBack{side}`,
			V(0.75, 1.2, 0.18),
			V(side * 0.52, 3.16, -1.13),
			PEEL_DARK,
			V(-10, side * -10, side * 24)
		)
	end
	-- face in the opening
	k:blob("Hood", V(1.85, 1.85, 0.9), V(0, 4.4, -0.72), FUR)
	k:blob("Face", V(1.5, 1.35, 0.6), V(0, 4.45, -1.0), FACE)
	k:blob("Muzzle", V(1.2, 0.8, 0.8), V(0, 4.08, -1.25), "#EBC09C")
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.12, 0.09, 0.08), V(side * 0.12, 4.28, -1.6), "#4A2A20", nil, DETAIL)
	end
	Shapes.smile(k, 3.95, -1.62, 0.8, "#4A2A20")
	k:eyes(4.72, 0.36, -1.24, 0.42)
	Shapes.brows(k, 5.06, 0.36, -1.22, 0.42, 8, FUR)
	for side = -1, 1, 2 do
		k:blob(`Ear{side}`, V(0.4, 0.75, 0.62), V(side * 1.32, 4.5, -0.15), FACE)
		local shoulder, elbow, hand =
			V(side * 1.05, 3.4, 0), V(side * 1.9, 2.75, -0.05), V(side * 1.85, 1.85, -0.55)
		k:limb(`UpperArm{side}`, shoulder, elbow, 0.5, FUR)
		k:blob(`Elbow{side}`, V(0.54, 0.54, 0.54), elbow, FUR)
		k:limb(`Forearm{side}`, elbow, hand, 0.46, FUR)
		k:blob(`Hand{side}`, V(0.58, 0.58, 0.58), hand + V(0, -0.12, -0.05), FACE)
		k:post(`Leg{side}`, 1.1, 0.62, V(side * 0.6, 0.85, 0), FUR)
		Shapes.foot(k, `Foot{side}`, V(side * 0.66, 0, -0.05), FACE)
	end

	return k:finish({ idle = "bob" })
end
