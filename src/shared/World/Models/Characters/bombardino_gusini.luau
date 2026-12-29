--!strict
-- Bombardino Gusini: Bombombini's older cousin: a brown goose built into an old propeller bomber, with a pilot's
-- goggles and scarf. The wikis treat the name as another spelling of Bombombini, so this look is our own. No insignia.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local OLIVE = "#7A8450"
local OLIVE_DARK = "#59623A"
local BROWN = "#9A7B57"
local CREAM = "#EADFC8"
local BLACK = "#26252B"
local METAL = "#4A4F57"

return function(): Model
	local k = Kit.new("Bombardino Gusini", 5, 4)
	k:blob("Fuselage", V(2.0, 1.9, 6.0), V(0, 2.4, 0.8), OLIVE)
	k:blob("Breast", V(2.0, 1.95, 3.0), V(0, 2.35, -0.9), BROWN)
	k:blob("Belly", V(1.7, 1.2, 3.8), V(0, 1.85, -0.1), CREAM)
	-- black neck, white cheeks
	local neckTop = V(0, 4.35, -2.75)
	k:blob("NeckBase", V(1.2, 1.2, 1.4), V(0, 2.85, -1.8), BLACK)
	k:limb("Neck", V(0, 2.8, -1.8), neckTop, 0.85, BLACK)
	k:blob("Head", V(1.3, 1.25, 1.5), neckTop + V(0, 0.2, -0.2), BLACK)
	for side = -1, 1, 2 do
		k:blob(`Cheek{side}`, V(0.5, 0.75, 0.8), neckTop + V(side * 0.46, 0.0, -0.3), "#FFFFFF")
	end
	k:blob("BeakTop", V(0.72, 0.34, 1.15), neckTop + V(0, 0.08, -1.15), "#F2902B")
	k:blob("BeakLow", V(0.6, 0.26, 0.95), neckTop + V(0, -0.14, -1.0), "#D9751A")
	-- goggles
	Shapes.bands(k, "Strap", 1.3, 1.25, neckTop + V(0, 0.2, -0.12), "y", { 0.2 }, 0.22, "#6E4B26", DETAIL)
	for side = -1, 1, 2 do
		k:rod(`Rim{side}`, 0.28, 0.62, V(side * 0.35, 4.76, -3.55), "#C9862F")
		k:rod(`EyeLens{side}`, 0.3, 0.46, V(side * 0.35, 4.76, -3.58), "#E8F7FF", { role = "eye" })
		k:blob(
			`Pupil{side}`,
			V(0.22, 0.26, 0.1),
			V(side * 0.33, 4.74, -3.74),
			"#141018",
			nil,
			{ role = "pupil" }
		)
	end
	-- red scarf blowing back
	k:limb("Scarf", V(0, 3.2, -2.02), V(0, 3.5, -2.22), 1.08, "#C8372F")
	k:blob("ScarfTailA", V(0.5, 0.16, 1.6), V(0.35, 3.45, -1.0), "#C8372F", V(-10, 14, 0))
	k:blob("ScarfTailB", V(0.45, 0.16, 1.3), V(-0.1, 3.5, -1.1), "#A32B24", V(-18, -10, 0))
	for side = -1, 1, 2 do
		k:box(`Wing{side}`, V(4.0, 0.24, 1.9), V(side * 2.7, 2.7, 0.4), OLIVE, nil, V(0, 0, side * 4))
		k:blob(`WingTip{side}`, V(1.0, 0.26, 1.9), V(side * 4.7, 2.84, 0.4), OLIVE, V(0, 0, side * 4))
		k:box(`Flap{side}`, V(3.0, 0.16, 0.4), V(side * 2.7, 2.7, 1.45), OLIVE_DARK, nil, V(-6, 0, side * 4))
		k:rod(`Engine{side}`, 1.6, 0.95, V(side * 2.3, 2.55, -0.45), METAL)
		Shapes.propeller(k, `Prop{side}`, V(side * 2.3, 2.55, -1.4), 2.0, "#22252A", 6)
		k:blob(`Bomb{side}`, V(0.6, 0.6, 1.5), V(side * 1.35, 1.75, 0.6), "#3B3F45")
		k:blob(`BombNose{side}`, V(0.4, 0.4, 0.5), V(side * 1.35, 1.75, -0.05), "#F2C230", nil, DETAIL)
		k:box(`BombFin{side}`, V(0.5, 0.5, 0.3), V(side * 1.35, 1.75, 1.3), "#2A2C31", DETAIL, V(0, 0, 45))
		k:box(`Stabilizer{side}`, V(1.7, 0.18, 1.0), V(side * 0.95, 2.6, 3.4), OLIVE)
	end
	k:wedge("TailFin", V(0.26, 1.7, 1.4), V(0, 3.7, 3.2), OLIVE_DARK)
	for i = -1, 1 do
		k:blob(`TailFeather{i}`, V(0.5, 0.18, 1.3), V(i * 0.35, 2.4, 4.0), CREAM, V(8, i * 16, 0))
	end

	return k:finish({ hover = 1.3, idle = "fly" })
end
