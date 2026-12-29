--!strict
-- Burbaloni Luliloli: a sleepy capybara with a coconut for a body, on four short legs, with a flower behind its ear.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#A9713F"
local FUR_DARK = "#7F5029"

return function(): Model
	local k = Kit.new("Burbaloni Luliloli", 4.6, 3.2)
	Shapes.coconut(k, "Shell", V(3.0, 2.8, 3.7), V(0, 2.1, 0.5))
	k:rod("ShellRim", 0.35, 2.75, V(0, 2.15, -0.75), "#5B3519")
	k:rod("Meat", 0.42, 2.5, V(0, 2.15, -0.8), "#FBF7EA")
	k:blob("Neck", V(1.8, 1.7, 1.4), V(0, 2.45, -1.1), FUR)
	-- capybara head: long and blunt
	k:blob("Head", V(1.75, 1.6, 2.0), V(0, 3.05, -1.75), FUR)
	k:blob("Muzzle", V(1.6, 1.35, 1.5), V(0, 2.8, -2.4), FUR)
	k:blob("MuzzleTip", V(1.4, 1.15, 0.7), V(0, 2.82, -2.8), FUR_DARK)
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.2, 0.16, 0.12), V(side * 0.26, 3.12, -3.08), "#2A1810", nil, DETAIL)
		k:blob(`Ear{side}`, V(0.42, 0.46, 0.26), V(side * 0.66, 3.85, -1.35), FUR_DARK)
		k:blob(`Lid{side}`, V(0.5, 0.3, 0.42), V(side * 0.56, 3.62, -2.28), FUR)
		for i, z in { -0.55, 1.45 } do
			k:post(`Leg{side}{i}`, 0.9, 0.75, V(side * 0.8, 0.6, z), FUR)
			k:blob(`Foot{side}{i}`, V(0.85, 0.4, 1.05), V(side * 0.8, 0.2, z - 0.15), FUR_DARK)
		end
	end
	k:eyes(3.45, 0.56, -2.3, 0.42)
	Shapes.smile(k, 2.55, -3.1, 0.6, "#2A1810")
	-- flower
	for i = 0, 4 do
		local a = i * 2 * math.pi / 5
		k:blob(
			`Petal{i}`,
			V(0.4, 0.4, 0.14),
			V(0.75 + math.sin(a) * 0.26, 4.05 + math.cos(a) * 0.26, -1.65),
			"#FF6FA5"
		)
	end
	k:blob("FlowerMid", V(0.26, 0.26, 0.24), V(0.75, 4.05, -1.7), "#FFE05A")

	return k:finish({ idle = "sway" })
end
