--!strict
-- Glorbo Fruttodrillo: a crocodile with a watermelon for a body.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local CROC = "#5E8C3C"
local CROC_DARK = "#466B2C"
local BELLY = "#BFCF8C"

return function(): Model
	local k = Kit.new("Glorbo Fruttodrillo", 4.2, 3.4)
	Shapes.melon(k, "Melon", 3.2, 4.2, V(0, 2.35, 0.55), "z")
	k:blob("Neck", V(1.7, 1.6, 1.3), V(0, 2.5, -1.35), CROC)
	Shapes.crocHead(k, V(0, 2.8, -1.95), CROC, BELLY)
	for side = -1, 1, 2 do
		for i, z in { -0.75, 1.75 } do
			k:limb(`Leg{side}{i}`, V(side * 1.05, 1.7, z), V(side * 1.5, 0.45, z), 0.72, CROC)
			k:blob(`Foot{side}{i}`, V(1.0, 0.5, 1.2), V(side * 1.55, 0.25, z - 0.2), CROC_DARK)
			for t = -1, 1 do
				k:blob(
					`Claw{side}{i}{t}`,
					V(0.2, 0.18, 0.34),
					V(side * 1.55 + t * 0.28, 0.16, z - 0.82),
					"#F4EBD8",
					nil,
					DETAIL
				)
			end
		end
	end
	-- tail with scales
	k:blob("TailBase", V(1.4, 1.2, 1.8), V(0, 2.2, 2.7), CROC)
	k:blob("TailMid", V(1.0, 0.85, 1.7), V(0, 1.95, 3.6), CROC, V(12, 0, 0))
	k:blob("TailTip", V(0.55, 0.5, 1.5), V(0, 1.75, 4.5), CROC)
	for i = 0, 3 do
		k:wedge(
			`Scale{i}`,
			V(0.3, 0.42 - i * 0.05, 0.5),
			V(0, 2.95 - i * 0.24, 2.7 + i * 0.52),
			CROC_DARK,
			nil,
			DETAIL
		)
	end

	return k:finish({ idle = "sway" })
end
