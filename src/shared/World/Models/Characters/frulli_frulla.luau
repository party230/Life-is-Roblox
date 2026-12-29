--!strict
-- Frulli Frulla: a round penguin with a toucan's beak, yellow-rimmed goggles, two antennas on its back and a cup of
-- coffee in its flipper.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local BLACK = "#22252F"
local WHITE = "#F7F7F2"
local ORANGE = "#F5912B"

return function(): Model
	local k = Kit.new("Frulli Frulla", 5.9, 3)
	k:blob("Torso", V(2.7, 3.5, 2.4), V(0, 2.25, 0), BLACK)
	k:blob("Belly", V(2.1, 2.8, 1.4), V(0, 2.05, -0.6), WHITE)
	k:blob("Head", V(2.2, 2.0, 2.0), V(0, 4.3, 0), BLACK)
	k:blob("Face", V(1.6, 1.3, 0.8), V(0, 4.15, -0.68), WHITE)
	-- toucan beak
	k:blob("Beak", V(0.95, 0.95, 1.9), V(0, 3.95, -1.7), ORANGE, V(-10, 0, 0))
	k:blob("BeakTop", V(0.72, 0.5, 1.6), V(0, 4.22, -1.6), "#FFD23C", V(-14, 0, 0))
	k:blob("BeakTip", V(0.62, 0.66, 0.6), V(0, 3.74, -2.5), "#26222A", nil, DETAIL)
	-- goggles: yellow rims, dark lenses (the eyes) and a strap
	Shapes.bands(k, "Strap", 2.2, 2.0, V(0, 4.3, 0), "y", { 0.35 }, 0.3, "#5B3A22", DETAIL)
	for side = -1, 1, 2 do
		k:rod(`Rim{side}`, 0.4, 0.95, V(side * 0.52, 4.68, -0.95), "#FFCB2E")
		k:rod(`EyeLens{side}`, 0.42, 0.72, V(side * 0.52, 4.68, -0.99), "#FFF6CF", { role = "eye" })
		k:blob(
			`Pupil{side}`,
			V(0.38, 0.42, 0.14),
			V(side * 0.48, 4.66, -1.2),
			"#15131A",
			nil,
			{ role = "pupil" }
		)
		k:blob(`Shine{side}`, V(0.12, 0.12, 0.08), V(side * 0.48 + 0.1, 4.78, -1.27), "#FFFFFF", nil, DETAIL)
		-- antennas on the back
		local tip = V(side * 0.95, 6.1, 1.35)
		k:limb(`Antenna{side}`, V(side * 0.4, 3.6, 1.0), tip, 0.1, "#8C93A0")
		k:blob(`AntennaTip{side}`, V(0.34, 0.34, 0.34), tip, "#E8433B")
		Shapes.webFoot(k, `Foot{side}`, V(side * 0.65, 0, -0.25), ORANGE, 1.0)
	end
	k:blob("FlipperL", V(0.4, 1.9, 0.95), V(-1.45, 2.35, 0), BLACK, V(0, 0, -18))
	k:limb("FlipperR", V(1.15, 2.9, -0.1), V(1.65, 2.2, -1.05), 0.55, BLACK)
	k:blob("FlipperTip", V(0.6, 0.55, 0.75), V(1.62, 2.18, -1.15), BLACK)
	-- coffee
	k:post("Cup", 0.75, 0.8, V(1.6, 2.75, -1.35), "#FFFFFF")
	k:post("CupRim", 0.12, 0.9, V(1.6, 3.12, -1.35), "#FFFFFF")
	k:post("Coffee", 0.06, 0.74, V(1.6, 3.17, -1.35), "#5A331B", nil, DETAIL)
	k:post("CupBand", 0.24, 0.83, V(1.6, 2.72, -1.35), "#C5382F")
	k:blob("Tail", V(0.9, 0.35, 0.9), V(0, 0.75, 1.15), BLACK, V(25, 0, 0))

	return k:finish({ idle = "sway" })
end
