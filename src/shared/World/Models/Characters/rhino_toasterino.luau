--!strict
-- Rhino Toasterino: a smiling rhino with a chrome toaster for a body and two slices of toast popping out of its back.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local GREY = "#8C929C"
local GREY_DARK = "#666C78"
local CHROME = "#D3DBE3"
local CHROME_DARK = "#97A2AE"

return function(): Model
	local k = Kit.new("Rhino Toasterino", 5.2, 3.4)
	k:box("Toaster", V(2.5, 2.1, 3.4), V(0, 2.45, 0.6), CHROME)
	k:box("ToasterTop", V(2.2, 0.3, 3.1), V(0, 3.62, 0.6), "#EDF2F6")
	k:box("ToasterBase", V(2.65, 0.4, 3.55), V(0, 1.4, 0.6), "#3A3D47")
	for side = -1, 1, 2 do
		k:box(`Panel{side}`, V(0.12, 1.3, 2.6), V(side * 1.27, 2.55, 0.6), CHROME_DARK)
		k:box(`Slot{side}`, V(0.5, 0.1, 2.4), V(side * 0.52, 3.76, 0.6), "#2B2C33", DETAIL)
		-- toast: crust and crumb
		k:box(`Toast{side}`, V(0.36, 1.15, 1.75), V(side * 0.52, 4.1, 0.6), "#B9772F")
		k:blob(`ToastTop{side}`, V(0.36, 0.7, 1.95), V(side * 0.52, 4.7, 0.6), "#B9772F")
		k:box(`Crumb{side}`, V(0.4, 1.0, 1.45), V(side * 0.52, 4.12, 0.6), "#F0C27C")
		for i, z in { -0.6, 1.8 } do
			k:post(`Leg{side}{i}`, 1.25, 0.95, V(side * 0.78, 0.7, z), GREY)
			k:post(`Foot{side}{i}`, 0.3, 1.1, V(side * 0.78, 0.15, z), GREY_DARK)
			for t = -1, 1 do
				k:blob(
					`Nail{side}{i}{t}`,
					V(0.26, 0.24, 0.2),
					V(side * 0.78 + t * 0.3, 0.16, z - 0.5 + math.abs(t) * 0.08),
					"#F0E9DA",
					nil,
					DETAIL
				)
			end
		end
	end
	-- lever and dial on the side, glowing coils in the slots
	k:box("Lever", V(0.45, 0.24, 0.3), V(1.5, 2.95, 1.5), "#C8372F")
	k:rod("Dial", 0.16, 0.5, V(0, 2.4, 2.38), "#C8372F")
	-- rhino head
	k:blob("Neck", V(2.0, 1.9, 1.4), V(0, 2.75, -1.1), GREY)
	k:blob("Head", V(1.95, 1.8, 2.1), V(0, 2.95, -1.95), GREY)
	k:blob("Snout", V(1.6, 1.25, 1.4), V(0, 2.6, -2.85), GREY)
	Shapes.horn(k, "HornBig", V(0, 3.0, -3.05), V(0, 4.75, -3.75), 0.75, "#F4EBD8")
	Shapes.horn(k, "HornSmall", V(0, 3.55, -2.55), V(0, 4.35, -2.85), 0.5, "#F4EBD8")
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.18, 0.22, 0.14), V(side * 0.36, 2.72, -3.5), "#2B2C33", nil, DETAIL)
		k:blob(`Ear{side}`, V(0.46, 0.85, 0.34), V(side * 0.78, 3.95, -1.6), GREY_DARK, V(0, 0, side * -20))
	end
	k:eyes(3.3, 0.66, -2.68, 0.46)
	Shapes.smile(k, 2.28, -3.42, 0.85, "#2B2C33")
	k:limb("Tail", V(0, 2.6, 2.3), V(0.1, 1.9, 2.85), 0.18, GREY)
	k:blob("TailTuft", V(0.3, 0.5, 0.3), V(0.12, 1.75, 2.92), GREY_DARK)

	return k:finish({ idle = "bob" })
end
