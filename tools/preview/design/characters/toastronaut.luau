--!strict
-- Toastronaut (Electric, "Burnt Orbit"): a slice of toast in a glass helmet, in a white space suit with a jetpack.
-- DESIGN PROPOSAL: moves to src/shared/World/Models/Characters once approved (only the Kit require changes).

local Kit = require("../../../../src/shared/World/Models/Kit")

local SUIT = "#F4F6FA"
local SUIT_SHADE = "#C9D0DC"
local ORANGE = "#FF8A3D"
local CRUST = "#B0642A"
local BREAD = "#F2CB8A"
local VOLT = "#FFE23D"

return function(): Model
	local k = Kit.new("Toastronaut", 6.4, 3)
	local V = Vector3.new

	-- suit
	k:box("Torso", V(1.8, 1.6, 1.15), V(0, 2.4, 0), SUIT)
	k:box("Belt", V(1.86, 0.3, 1.21), V(0, 1.72, 0), ORANGE)
	k:box("Panel", V(1, 0.7, 0.1), V(0, 2.55, -0.6), "#3B3F47")
	k:box("BoltTop", V(0.2, 0.36, 0.06), V(0.06, 2.66, -0.67), VOLT, { role = "glow" }, V(0, 0, -28))
	k:box("BoltBottom", V(0.2, 0.36, 0.06), V(-0.06, 2.44, -0.67), VOLT, { role = "glow" }, V(0, 0, -28))
	k:post("NeckRing", 0.32, 2.1, V(0, 3.32, 0), ORANGE)

	-- the toast (head)
	k:box("Crust", V(2.3, 1.7, 0.72), V(0, 4.35, 0), CRUST)
	k:box("Bread", V(1.94, 1.5, 0.78), V(0, 4.36, 0), BREAD)
	for side = -1, 1, 2 do
		k:rod(`CrustLobe{side}`, 0.72, 1.36, V(side * 0.56, 5.2, 0), CRUST)
		k:rod(`BreadLobe{side}`, 0.78, 1.02, V(side * 0.52, 5.14, 0), BREAD)
	end
	k:box("Butter", V(0.62, 0.56, 0.16), V(0.36, 5.26, -0.42), "#FFE58A", nil, V(0, 0, 12))
	k:eyes(4.62, 0.44, -0.42, 0.5)
	k:box("Mouth", V(0.6, 0.12, 0.06), V(0, 4.12, -0.42), "#5A2E12", { role = "detail" })
	k:box("MouthL", V(0.14, 0.2, 0.06), V(-0.32, 4.19, -0.42), "#5A2E12", { role = "detail" }, V(0, 0, 25))
	k:box("MouthR", V(0.14, 0.2, 0.06), V(0.32, 4.19, -0.42), "#5A2E12", { role = "detail" }, V(0, 0, -25))

	-- helmet and antenna
	k:part("Helmet", V(3.5, 3.5, 3.5), CFrame.new(0, 4.72, 0), "#BFE6FF", {
		shape = "ball",
		material = Enum.Material.Glass,
		transparency = 0.78,
	})
	k:post("Antenna", 0.7, 0.12, V(0.8, 6.45, 0), SUIT_SHADE, V(0, 0, -20))
	k:blob("AntennaTip", V(0.36, 0.36, 0.36), V(0.94, 6.85, 0), VOLT, nil, {
		material = Enum.Material.Neon,
		role = "glow",
	})

	-- jetpack
	k:box("Pack", V(1.5, 1.6, 0.6), V(0, 2.5, 0.85), SUIT_SHADE)
	for side = -1, 1, 2 do
		k:post(`Tank{side}`, 1.7, 0.62, V(side * 0.5, 2.55, 1.2), ORANGE)
		k:blob(`TankTop{side}`, V(0.62, 0.5, 0.62), V(side * 0.5, 3.4, 1.2), SUIT)
		k:post(`Nozzle{side}`, 0.35, 0.44, V(side * 0.5, 1.58, 1.2), "#3B3F47")
	end

	-- arms: one waving, one low
	k:limb("ArmL", V(-0.95, 2.95, 0), V(-1.7, 3.55, -0.2), 0.6, SUIT)
	k:blob("GloveL", V(0.72, 0.72, 0.72), V(-1.85, 3.75, -0.25), ORANGE)
	k:limb("ArmR", V(0.95, 2.95, 0), V(1.55, 2.05, -0.35), 0.6, SUIT)
	k:blob("GloveR", V(0.72, 0.72, 0.72), V(1.62, 1.88, -0.4), ORANGE)
	for side = -1, 1, 2 do
		k:post(`Leg{side}`, 1.1, 0.74, V(side * 0.48, 1.05, 0), SUIT)
		k:box(`Boot{side}`, V(0.86, 0.5, 1.15), V(side * 0.48, 0.25, -0.12), ORANGE)
		k:box(`Sole{side}`, V(0.9, 0.16, 1.2), V(side * 0.48, 0.08, -0.12), "#3B3F47")
	end
	return k:finish({ hover = 0.3, idle = "bob" })
end
