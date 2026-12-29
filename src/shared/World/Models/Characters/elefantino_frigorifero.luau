--!strict
-- Elefantino Frigorifero: a light grey fridge with elephant ears, a trunk and tusks, on two white feet.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local BODY = "#D3DAE1"
local GREY = "#9AA3AE"

return function(): Model
	local k = Kit.new("Elefantino Frigorifero", 5.9, 3.4)
	Shapes.fridge(k, "Fridge", V(2.9, 4.3, 2.3), V(0, 3.15, 0), BODY)
	k:box("FridgeTop", V(2.7, 0.2, 2.1), V(0, 5.38, 0), "#E8EDF1")
	for side = -1, 1, 2 do
		k:blob(`Ear{side}`, V(2.3, 2.7, 0.36), V(side * 2.15, 4.2, 0.2), GREY, V(0, side * -16, side * -8))
		k:blob(
			`EarIn{side}`,
			V(1.65, 2.0, 0.3),
			V(side * 2.15, 4.16, 0.11),
			"#F6B79E",
			V(0, side * -16, side * -8)
		)
		Shapes.horn(k, `Tusk{side}`, V(side * 0.72, 3.1, -1.05), V(side * 0.95, 2.75, -2.05), 0.36, "#FFF8E6")
		k:blob(`Cheek{side}`, V(0.5, 0.3, 0.14), V(side * 1.08, 3.55, -1.18), "#F49A9A", nil, DETAIL)
		-- arms and feet
		k:limb(`Arm{side}`, V(side * 1.35, 2.5, 0), V(side * 2.0, 1.75, -0.35), 0.5, GREY)
		k:blob(`Hand{side}`, V(0.62, 0.58, 0.6), V(side * 2.03, 1.7, -0.38), "#F4F6F8")
		k:post(`Leg{side}`, 0.8, 0.85, V(side * 0.72, 0.75, 0), GREY)
		k:blob(`Foot{side}`, V(1.15, 0.66, 1.5), V(side * 0.75, 0.33, -0.3), "#F4F6F8")
	end
	k:eyes(4.55, 0.66, -1.15, 0.95)
	Shapes.brows(k, 5.18, 0.66, -1.2, 0.7, -12, "#59636F")
	-- trunk
	local trunk =
		{ V(0, 3.95, -1.05), V(0, 3.5, -1.75), V(0, 2.6, -2.0), V(0, 1.9, -1.95), V(0, 1.55, -2.35) }
	for i = 1, 4 do
		local d = 0.86 - i * 0.09
		k:limb(`Trunk{i}`, trunk[i], trunk[i + 1], d, GREY)
		k:blob(`TrunkJoint{i}`, V(d, d, d), trunk[i + 1], GREY)
	end

	return k:finish({ idle = "bob" })
end
