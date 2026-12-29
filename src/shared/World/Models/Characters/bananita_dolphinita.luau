--!strict
-- Bananita Dolphinita: a dolphin popping out of a half-peeled banana, standing on its tail flukes.

local Kit = require("../Kit")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local BLUE = "#5E93C9"
local BLUE_DARK = "#45739F"
local BELLY = "#EAF3FA"
local PEEL = "#FFD93B"
local PEEL_IN = "#FFF2B8"

return function(): Model
	local k = Kit.new("Bananita Dolphinita", 6, 3)
	k:blob("Banana", V(2.2, 3.3, 2.1), V(0, 1.95, 0), PEEL)
	k:blob("BananaLow", V(1.5, 1.8, 1.4), V(0, 1.0, 0.1), PEEL)
	k:post("FleshRim", 0.5, 1.95, V(0, 3.05, 0), PEEL_IN)
	-- four peel flaps folding outwards
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		local out = V(math.sin(a), 0, math.cos(a))
		local top, bend, tip =
			V(0, 3.05, 0) + out * 0.85, V(0, 3.05, 0) + out * 1.55, V(0, 1.75, 0) + out * 2.05
		k:part(
			`FlapTop{i}`,
			V(1.15, 0.24, 0.95),
			CFrame.new((top + bend) / 2) * CFrame.Angles(0, a, 0),
			PEEL,
			{ shape = "ellipsoid" }
		)
		k:part(
			`FlapTip{i}`,
			V(0.95, 1.65, 0.24),
			CFrame.new((bend + tip) / 2) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(-20), 0, 0),
			PEEL,
			{ shape = "ellipsoid" }
		)
	end
	-- dolphin
	k:blob("Dolphin", V(1.9, 3.0, 1.9), V(0, 3.7, 0), BLUE)
	k:blob("DolphinBelly", V(1.45, 2.4, 1.1), V(0, 3.55, -0.5), BELLY)
	k:blob("Head", V(1.95, 1.8, 2.0), V(0, 4.95, -0.15), BLUE)
	k:blob("BeakTop", V(0.95, 0.62, 2.1), V(0, 4.72, -1.45), BLUE, V(6, 0, 0))
	k:blob("BeakLow", V(0.8, 0.46, 1.8), V(0, 4.42, -1.35), BELLY, V(6, 0, 0))
	k:box("Mouth", V(0.78, 0.07, 1.3), V(0, 4.55, -1.6), "#2B4560", DETAIL, V(6, 0, 0))
	k:eyes(5.12, 0.68, -0.86, 0.44)
	k:wedge("DorsalFin", V(0.28, 1.0, 1.0), V(0, 4.15, 1.25), BLUE_DARK, V(-10, 180, 0))
	for side = -1, 1, 2 do
		k:blob(
			`Flipper{side}`,
			V(0.3, 1.5, 0.75),
			V(side * 1.3, 3.55, -0.25),
			BLUE_DARK,
			V(-18, 0, side * 48)
		)
		k:blob(`Fluke{side}`, V(1.5, 0.4, 1.0), V(side * 0.72, 0.2, -0.15), BLUE_DARK, V(0, side * 24, 0))
	end
	k:post("TailStem", 0.5, 0.8, V(0, 0.4, 0), BLUE)

	return k:finish({ idle = "sway" })
end
