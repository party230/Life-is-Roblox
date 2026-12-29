--!strict
-- Agarrini La Palini: a sad shovel. The face is on the steel blade, the wooden handle sticks up like a neck.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local STEEL = "#A9B4C0"
local STEEL_DARK = "#76828F"
local WOOD = "#B87A3D"
local BOOT = "#7A4A2A"

return function(): Model
	local k = Kit.new("Agarrini La Palini", 6.6, 3)
	k:box("Blade", V(2.7, 2.0, 0.42), V(0, 2.75, 0), STEEL)
	k:box("BladeTop", V(2.9, 0.3, 0.6), V(0, 3.8, 0), STEEL_DARK)
	Shapes.triangle(k, "BladePoint", 2.7, 1.25, 0.42, V(0, 1.13, 0), STEEL, V(0, 0, 180))
	for side = -1, 1, 2 do
		k:box(`BladeEdge{side}`, V(0.2, 2.0, 0.5), V(side * 1.3, 2.75, 0), "#CBD4DC")
	end
	k:post("Socket", 0.95, 0.62, V(0, 4.3, 0.02), STEEL_DARK)
	k:blob("Ridge", V(0.5, 1.7, 0.3), V(0, 3.4, 0.2), STEEL_DARK)
	-- handle and grip
	local wood = { material = Enum.Material.Wood }
	k:post("Handle", 1.9, 0.42, V(0, 5.3, 0), WOOD, nil, wood)
	for side = -1, 1, 2 do
		k:limb(`GripArm{side}`, V(0, 6.1, 0), V(side * 0.6, 6.75, 0), 0.3, "#C8372F")
	end
	k:limb("Grip", V(-0.75, 6.8, 0), V(0.75, 6.8, 0), 0.4, "#C8372F")
	-- sad face
	k:eyes(3.05, 0.56, -0.25, 0.8)
	Shapes.brows(k, 3.62, 0.58, -0.32, 0.72, -22, "#3E4650")
	Shapes.smile(k, 2.2, -0.26, 1.0, "#3E4650", true)
	k:blob("Tear", V(0.24, 0.42, 0.16), V(-0.72, 2.42, -0.28), "#6CC6F5", nil, DETAIL)
	k:blob("Dirt", V(0.9, 0.35, 0.3), V(0.25, 1.35, -0.14), "#6B4526", nil, DETAIL)
	-- arms and boots
	for side = -1, 1, 2 do
		local elbow = V(side * 2.0, 2.45, -0.1)
		k:limb(`UpperArm{side}`, V(side * 1.35, 3.1, 0), elbow, 0.26, STEEL_DARK)
		k:limb(`Forearm{side}`, elbow, V(side * 1.95, 1.7, -0.35), 0.26, STEEL_DARK)
		k:blob(`Glove{side}`, V(0.58, 0.58, 0.58), V(side * 1.95, 1.55, -0.38), "#E9B43A")
		k:limb(`Leg{side}`, V(side * 0.85, 1.7, 0.1), V(side * 0.85, 0.75, 0.1), 0.36, STEEL_DARK)
		Shapes.boot(k, `Boot{side}`, V(side * 0.85, 0, 0.1), BOOT, 0.95)
	end

	return k:finish({ idle = "sway" })
end
