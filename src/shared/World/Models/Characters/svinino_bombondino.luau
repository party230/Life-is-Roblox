--!strict
-- Svinino Bombondino: a pig in the shape of a hand grenade: ridged green body, pin and lever on top, pink head and
-- trotters.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local GREEN = "#5C7A3A"
local GREEN_DARK = "#3F5727"
local PINK = "#F4A3AE"
local PINK_DARK = "#E07F92"
local METAL = "#A7AFB8"

return function(): Model
	local k = Kit.new("Svinino Bombondino", 5.8, 3.4)
	k:blob("Shell", V(3.0, 3.5, 2.8), V(0, 2.45, 0.1), GREEN)
	Shapes.bands(k, "Groove", 2.95, 3.5, V(0, 2.45, 0.1), "y", { -0.95, -0.3, 0.35, 1.0 }, 0.14, GREEN_DARK)
	for i = 0, 3 do
		k:blob(`Rib{i}`, V(0.5, 3.56, 2.9), V(0, 2.45, 0.1), GREEN_DARK, V(0, i * 45 + 22.5, 0))
	end
	-- fuse head: neck, lever and pin
	k:post("Neck", 0.7, 1.15, V(0, 4.3, 0.1), METAL)
	k:post("Cap", 0.35, 1.3, V(0, 4.75, 0.1), "#7E8792")
	k:box("LeverTop", V(0.6, 0.18, 1.5), V(0, 5.0, 0.6), METAL)
	k:box("LeverBack", V(0.6, 2.3, 0.18), V(0, 3.95, 1.65), METAL, nil, V(14, 0, 0))
	Shapes.ring(
		k,
		"Pin",
		CFrame.new(1.1, 4.7, 0.1) * CFrame.Angles(0, math.rad(20), 0),
		0.42,
		0.14,
		8,
		"#F2C230"
	)
	-- pig head
	k:blob("Head", V(2.2, 1.9, 1.5), V(0, 3.35, -1.2), PINK)
	k:rod("Snout", 0.5, 0.95, V(0, 3.1, -2.0), PINK_DARK)
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.16, 0.28, 0.12), V(side * 0.2, 3.1, -2.26), "#8B3F50", nil, DETAIL)
		Shapes.triangle(
			k,
			`Ear{side}`,
			0.75,
			0.75,
			0.25,
			V(side * 0.78, 4.35, -1.15),
			PINK_DARK,
			V(-15, 0, side * -22)
		)
		k:blob(`Blush{side}`, V(0.4, 0.26, 0.16), V(side * 0.82, 3.0, -1.72), "#F07D8E", nil, DETAIL)
		-- arms and trotters
		k:limb(`Arm{side}`, V(side * 1.05, 2.75, -0.35), V(side * 1.95, 1.75, -0.8), 0.6, PINK)
		k:blob(`Hoof{side}`, V(0.6, 0.55, 0.6), V(side * 2.0, 1.68, -0.85), "#8B4A56")
		k:post(`Leg{side}`, 0.9, 0.8, V(side * 0.72, 0.75, 0), PINK)
		k:post(`Trotter{side}`, 0.36, 0.95, V(side * 0.72, 0.18, -0.05), "#8B4A56")
	end
	k:eyes(3.72, 0.5, -1.86, 0.52)
	Shapes.smile(k, 2.62, -1.82, 0.7, "#8B3F50")

	return k:finish({ idle = "bob" })
end
