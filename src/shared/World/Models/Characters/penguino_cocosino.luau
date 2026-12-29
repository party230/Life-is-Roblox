--!strict
-- Penguino Cocosino: a fluffy baby penguin sitting in half a coconut, with the other bit of shell as a hat.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local FLUFF = "#8F98A6"
local BLACK = "#2A2D38"
local MEAT = "#FBF7EA"
local ORANGE = "#F39A2E"

return function(): Model
	local k = Kit.new("Penguino Cocosino", 5.4, 3.2)
	Shapes.coconut(k, "Shell", V(3.3, 2.7, 3.1), V(0, 1.6, 0))
	k:post("ShellRim", 0.2, 3.0, V(0, 2.25, 0), "#5B3519")
	k:blob("Meat", V(2.85, 1.3, 2.75), V(0, 2.32, 0), MEAT)
	k:blob("Torso", V(2.2, 2.6, 2.0), V(0, 2.95, 0), FLUFF)
	k:blob("Tummy", V(1.6, 1.5, 1.0), V(0, 2.95, -0.62), "#E9EDF2")
	-- head: black cap, white face
	k:blob("Head", V(2.1, 1.9, 1.9), V(0, 4.35, -0.05), BLACK)
	for side = -1, 1, 2 do
		k:blob(`Face{side}`, V(1.05, 1.25, 0.8), V(side * 0.42, 4.25, -0.62), "#FFFFFF")
		k:limb(`Flipper{side}`, V(side * 0.95, 3.4, 0), V(side * 1.75, 2.75, -0.35), 0.5, FLUFF)
		k:blob(`FlipperTip{side}`, V(0.55, 0.42, 0.6), V(side * 1.8, 2.7, -0.4), BLACK)
		Shapes.webFoot(k, `Foot{side}`, V(side * 0.72, 0, -0.45), ORANGE, 0.9)
	end
	k:eyes(4.38, 0.43, -1.0, 0.5)
	k:blob("Beak", V(0.5, 0.36, 0.6), V(0, 4.0, -1.15), ORANGE)
	-- shell hat with a little palm leaf
	k:blob("Hat", V(1.9, 1.1, 1.8), V(0, 5.1, 0.05), "#7A4B27", nil, { material = Enum.Material.Wood })
	k:post("HatRim", 0.14, 1.9, V(0, 5.0, 0.05), MEAT)
	k:blob("LeafA", V(1.1, 0.12, 0.45), V(0.4, 5.75, 0.05), "#4FAE3F", V(0, 20, 18))
	k:blob("LeafB", V(1.0, 0.12, 0.42), V(-0.35, 5.75, 0.05), "#6CC44E", V(0, -30, -18))

	return k:finish({ idle = "sway" })
end
