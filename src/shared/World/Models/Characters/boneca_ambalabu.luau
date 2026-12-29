--!strict
-- Boneca Ambalabu: a frog's head on a car tyre, on two human legs.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local RUBBER = "#26272D"
local SKIN = "#DDA377"

return function(): Model
	local k = Kit.new("Boneca Ambalabu", 6, 3)
	k:rod("Tyre", 1.25, 3.0, V(0, 2.65, 0), RUBBER)
	k:rod("TyreWall", 1.45, 2.55, V(0, 2.65, 0), "#33353D")
	k:rod("Rim", 1.55, 1.7, V(0, 2.65, 0), "#B9C1CA")
	k:rod("RimDark", 1.6, 1.2, V(0, 2.65, 0), "#6F7883")
	k:rod("Hub", 1.7, 0.5, V(0, 2.65, 0), "#D7DDE3")
	for i = 0, 4 do
		local a = i * 2 * math.pi / 5
		k:box(
			`Spoke{i}`,
			V(0.26, 0.62, 1.64),
			V(math.sin(a) * 0.5, 2.65 + math.cos(a) * 0.5, 0),
			"#C9D0D7",
			nil,
			V(0, 0, -math.deg(a))
		)
	end
	for i = 0, 17 do
		local a = i * math.pi / 9
		k:box(
			`Tread{i}`,
			V(0.26, 0.2, 1.34),
			V(math.sin(a) * 1.5, 2.65 + math.cos(a) * 1.5, 0),
			"#1A1B20",
			nil,
			V(0, 0, -math.deg(a))
		)
	end
	Shapes.frogHead(k, V(0, 4.75, -0.1), 1)
	for side = -1, 1, 2 do
		-- human legs
		k:limb(`Thigh{side}`, V(side * 0.6, 1.7, 0.05), V(side * 0.72, 1.0, -0.1), 0.72, SKIN)
		k:blob(`Knee{side}`, V(0.7, 0.62, 0.7), V(side * 0.72, 0.98, -0.12), SKIN)
		k:limb(`Shin{side}`, V(side * 0.72, 1.0, -0.1), V(side * 0.72, 0.3, 0.05), 0.52, SKIN)
		Shapes.foot(k, `Foot{side}`, V(side * 0.74, 0, 0), SKIN)
	end

	return k:finish({ idle = "bob" })
end
