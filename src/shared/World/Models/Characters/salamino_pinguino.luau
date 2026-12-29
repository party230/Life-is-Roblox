--!strict
-- Salamino Pinguino: a stocky penguin whose head and chest are one thick slice of salami.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local BLACK = "#23262F"
local MEAT = "#C23B36"
local RIND = "#7E2420"
local FAT = "#F6D9CF"
local ORANGE = "#F39A2E"

return function(): Model
	local k = Kit.new("Salamino Pinguino", 5.9, 3.2)
	k:blob("Torso", V(2.6, 2.7, 2.2), V(0, 1.75, 0), BLACK)
	k:blob("Belly", V(2.0, 2.2, 1.3), V(0, 1.6, -0.55), "#F7F7F2")
	-- the slice
	k:rod("Rind", 0.95, 3.3, V(0, 4.0, 0), RIND)
	k:rod("Meat", 1.05, 3.0, V(0, 4.0, 0), MEAT)
	local spots = {
		V(-1.05, 0.55, 0.3),
		V(-0.45, 1.15, 0.36),
		V(0.6, 1.1, 0.28),
		V(1.15, 0.35, 0.34),
		V(0.95, -0.7, 0.3),
		V(-1.0, -0.6, 0.36),
		V(-0.2, -1.2, 0.3),
		V(0.45, -1.12, 0.2),
		V(-1.28, -0.02, 0.18),
		V(0.05, 0.98, 0.18),
		V(1.25, -0.2, 0.18),
	}
	for i, s in spots do
		k:rod(`Fat{i}`, 1.12, s.Z, V(s.X, 4.0 + s.Y, 0), FAT, DETAIL)
	end
	k:eyes(4.3, 0.5, -0.6, 0.72)
	k:blob("Beak", V(0.6, 0.42, 0.8), V(0, 3.75, -0.85), ORANGE)
	Shapes.brows(k, 4.88, 0.5, -0.62, 0.62, 12, "#3B1614")
	for side = -1, 1, 2 do
		k:blob(`Flipper{side}`, V(0.42, 1.9, 0.95), V(side * 1.45, 1.95, -0.05), BLACK, V(0, 0, side * 26))
		Shapes.webFoot(k, `Foot{side}`, V(side * 0.68, 0, -0.25), ORANGE, 0.95)
	end
	k:blob("Tail", V(0.8, 0.35, 0.9), V(0, 0.75, 1.1), BLACK, V(25, 0, 0))
	-- butcher's string and knot on top
	k:limb("StringA", V(0, 5.6, 0), V(0.35, 6.0, 0.1), 0.1, "#F2E6CF")
	k:limb("StringB", V(0, 5.6, 0), V(-0.35, 5.95, -0.1), 0.1, "#F2E6CF")

	return k:finish({ idle = "sway" })
end
