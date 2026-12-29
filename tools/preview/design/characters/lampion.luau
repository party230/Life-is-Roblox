--!strict
-- Lampion (Fire, "Blinding Roar"): a paper lantern that is also a lion: ribbed red lantern body, gold caps, a mane
-- of flames and a burning tail. DESIGN PROPOSAL (see toastronaut.luau).

local Kit = require("../../../../src/shared/World/Models/Kit")

local PAPER = "#E8362E"
local RIB = "#FF7A3D"
local GOLD = "#FFC93A"
local GOLD_DARK = "#C98A1C"
local FLAME = "#FF8A1F"
local FLAME_LIGHT = "#FFD84A"
local MUZZLE = "#FFE9C4"

return function(): Model
	local k = Kit.new("Lampion", 5.6, 3.4)
	local V = Vector3.new
	local cy = 2.95

	k:blob("Lantern", V(4.1, 3.4, 3.7), V(0, cy, 0.4), PAPER)
	for i, off in { -1.15, -0.6, 0, 0.6, 1.15 } do
		local r = math.sqrt(1 - (off / 1.7) ^ 2)
		k:blob(`Rib{i}`, V(r * 4.1 + 0.08, 0.13, r * 3.7 + 0.08), V(0, cy + off, 0.4), RIB)
	end
	k:post("CapTop", 0.4, 1.7, V(0, 4.55, 0.3), GOLD)
	k:post("CapTopRim", 0.16, 2.0, V(0, 4.38, 0.3), GOLD_DARK)
	k:post("CapBottom", 0.36, 1.7, V(0, 1.38, 0.3), GOLD)
	-- carry hook
	k:limb("HookL", V(-0.45, 4.7, 0.3), V(-0.3, 5.35, 0.3), 0.14, GOLD_DARK)
	k:limb("HookR", V(0.45, 4.7, 0.3), V(0.3, 5.35, 0.3), 0.14, GOLD_DARK)
	k:limb("HookTop", V(-0.34, 5.35, 0.3), V(0.34, 5.35, 0.3), 0.16, GOLD_DARK)

	-- flame mane around the face
	for i = 0, 11 do
		local a = i * 30
		local rad = math.rad(a)
		local long = i % 2 == 0
		local r = if long then 1.2 else 1.08
		k:blob(
			`Mane{i}`,
			V(0.62, if long then 1.05 else 0.8, 0.5),
			V(math.sin(rad) * r, cy + 0.05 + math.cos(rad) * r, -1.3),
			if long then FLAME else FLAME_LIGHT,
			V(0, 0, -a),
			{ material = Enum.Material.Neon, role = "glow" }
		)
	end
	k:blob("Face", V(1.95, 1.9, 1.2), V(0, cy + 0.05, -1.35), "#F7A53B")
	k:blob("MuzzleL", V(0.74, 0.6, 0.6), V(-0.28, cy - 0.34, -1.9), MUZZLE)
	k:blob("MuzzleR", V(0.74, 0.6, 0.6), V(0.28, cy - 0.34, -1.9), MUZZLE)
	k:blob("Nose", V(0.46, 0.3, 0.3), V(0, cy - 0.1, -2.15), "#5A1E14", nil, { role = "detail" })
	k:box("Jaw", V(0.7, 0.24, 0.3), V(0, cy - 0.7, -1.8), "#7A1414", { role = "detail" })
	for side = -1, 1, 2 do
		k:box(
			`Fang{side}`,
			V(0.14, 0.26, 0.12),
			V(side * 0.26, cy - 0.64, -2.02),
			"#FFFFFF",
			{ role = "detail" }
		)
		k:blob(`Ear{side}`, V(0.6, 0.6, 0.3), V(side * 0.8, cy + 0.98, -1.45), "#F7A53B")
		k:box(
			`Brow{side}`,
			V(0.5, 0.14, 0.12),
			V(side * 0.42, cy + 0.62, -1.94),
			"#5A1E14",
			{ role = "detail" },
			V(0, 0, side * 18)
		)
	end
	k:eyes(cy + 0.32, 0.4, -1.88, 0.46)

	-- legs
	for _, z in { -0.55, 1.15 } do
		for side = -1, 1, 2 do
			k:post(`Leg{side}{z}`, 1.1, 0.72, V(side * 0.95, 0.85, z), PAPER)
			k:blob(`Paw{side}{z}`, V(0.95, 0.5, 1.1), V(side * 0.95, 0.25, z - 0.12), GOLD)
		end
	end
	-- tail with a burning tip
	k:limb("Tail1", V(0, 2.4, 1.8), V(0.4, 2.9, 2.6), 0.26, PAPER)
	k:limb("Tail2", V(0.4, 2.9, 2.6), V(0.6, 3.9, 2.7), 0.24, PAPER)
	k:blob("TailFlame", V(0.75, 1.25, 0.75), V(0.62, 4.4, 2.7), FLAME, nil, {
		material = Enum.Material.Neon,
		role = "glow",
	})
	k:blob("TailFlameCore", V(0.42, 0.8, 0.8), V(0.62, 4.28, 2.7), FLAME_LIGHT, nil, {
		material = Enum.Material.Neon,
		role = "glow",
	})
	return k:finish({ idle = "sway" })
end
