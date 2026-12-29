--!strict
-- Mushmallow (Nature, "Spore Bomb"): a soft marshmallow with toasted edges under a big spotted mushroom cap.
-- DESIGN PROPOSAL (see toastronaut.luau).

local Kit = require("../../../../src/shared/World/Models/Kit")

local MALLOW = "#FFF4EC"
local MALLOW_SHADE = "#FFDCE4"
local TOAST = "#D79A58"
local CAP = "#E8436A"
local CAP_DARK = "#C22C54"
local LEAF = "#4CC04A"
local SPORE = "#B8FF6A"

return function(): Model
	local k = Kit.new("Mushmallow", 5.4, 3.4)
	local V = Vector3.new

	k:post("Mallow", 2.0, 2.7, V(0, 1.65, 0), MALLOW)
	k:blob("MallowBottom", V(2.7, 0.8, 2.7), V(0, 0.68, 0), TOAST)
	k:blob("MallowTop", V(2.7, 0.8, 2.7), V(0, 2.65, 0), MALLOW)
	k:post("ToastBand", 0.18, 2.74, V(0, 0.86, 0), "#EDBF87")

	-- cap: dome, frilled edge, gills underneath
	k:post("Gills", 0.24, 3.9, V(0, 2.98, 0), MALLOW_SHADE)
	k:post("CapEdge", 0.5, 4.7, V(0, 3.28, 0), CAP_DARK)
	k:blob("Cap", V(4.6, 3.3, 4.6), V(0, 3.45, 0), CAP)
	for i, s in
		{
			{ V(0, 4.72, -1.15), 1.15 },
			{ V(-1.45, 4.3, -0.75), 0.95 },
			{ V(1.5, 4.25, -0.6), 1.0 },
			{ V(0.95, 4.55, 0.95), 1.05 },
			{ V(-0.95, 4.6, 0.9), 0.95 },
			{ V(0.85, 3.85, -1.85), 0.7 },
			{ V(-0.75, 3.8, -1.95), 0.62 },
			{ V(-2.05, 3.7, 0.4), 0.7 },
			{ V(2.05, 3.7, 0.45), 0.72 },
		}
	do
		local d = s[2] :: number
		k:blob(`Spot{i}`, V(d, d * 0.62, d), s[1] :: Vector3, "#FFFFFF")
	end
	k:post("Stem", 0.45, 0.2, V(0, 5.2, 0), LEAF)
	k:blob("LeafL", V(0.9, 0.2, 0.46), V(-0.42, 5.5, 0), LEAF, V(0, 0, -28))
	k:blob("LeafR", V(0.9, 0.2, 0.46), V(0.42, 5.5, 0), LEAF, V(0, 0, 28))

	-- sleepy, rosy face
	k:eyes(1.95, 0.52, -1.28, 0.58)
	for side = -1, 1, 2 do
		k:blob(`Cheek{side}`, V(0.5, 0.3, 0.2), V(side * 0.9, 1.5, -1.02), "#FF9DB8")
		k:blob(`Hand{side}`, V(0.66, 0.9, 0.7), V(side * 1.5, 1.45, -0.25), MALLOW, V(0, 0, side * 24))
		k:blob(`Foot{side}`, V(0.95, 0.5, 1.15), V(side * 0.68, 0.25, -0.35), TOAST)
	end
	k:box("Mouth", V(0.36, 0.1, 0.08), V(0, 1.52, -1.35), "#B0304F", { role = "detail" })
	-- spores drifting off the cap
	for i, p in { V(-2.4, 4.6, -0.6), V(2.3, 5.0, -0.3), V(1.6, 5.5, 0.8), V(-1.7, 5.4, 0.6) } do
		k:blob(`Spore{i}`, V(0.24, 0.24, 0.24), p, SPORE, nil, {
			material = Enum.Material.Neon,
			role = "glow",
		})
	end
	return k:finish({ idle = "bob" })
end
