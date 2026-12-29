--!strict
-- Cavallo Virtuoso: a horse with a grand piano for a body, wearing a bow tie and tall black boots.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local HORSE = "#9A5B32"
local MANE = "#2B1B14"
local PIANO = "#20212A"
local GOLD = "#E3B341"

return function(): Model
	local k = Kit.new("Cavallo Virtuoso", 6.3, 3.2)
	k:box("Piano", V(2.5, 1.4, 3.5), V(0, 2.75, 0.75), PIANO)
	k:box("PianoTrim", V(2.56, 0.12, 3.56), V(0, 2.2, 0.75), GOLD)
	k:box("Strings", V(2.1, 0.1, 2.9), V(0, 3.48, 0.8), GOLD)
	for i = -4, 4 do
		k:box(`String{i}`, V(0.05, 0.06, 2.8), V(i * 0.22, 3.55, 0.8), "#FFF1C2", DETAIL)
	end
	-- lid propped open
	k:box("Lid", V(2.5, 0.14, 3.5), V(-0.42, 4.42, 0.75), PIANO, nil, V(0, 0, -52))
	k:limb("Prop", V(1.0, 3.45, 0.75), V(0.15, 5.1, 0.75), 0.1, GOLD)
	-- a keyboard along each side
	for side = -1, 1, 2 do
		k:box(`KeyBed{side}`, V(0.7, 0.3, 3.0), V(side * 1.5, 2.72, 0.75), PIANO)
		for i = 0, 8 do
			k:box(`Key{side}{i}`, V(0.62, 0.12, 0.29), V(side * 1.52, 2.92, -0.53 + i * 0.32), "#FFFDF4")
		end
		for _, i in { 0, 1, 3, 4, 5, 7 } do
			k:box(
				`KeyBlack{side}{i}`,
				V(0.36, 0.14, 0.17),
				V(side * 1.4, 3.02, -0.37 + i * 0.32),
				"#15151B",
				DETAIL
			)
		end
		for i, z in { -0.5, 2.0 } do
			k:post(`Leg{side}{i}`, 1.0, 0.62, V(side * 0.8, 1.7, z), HORSE)
			Shapes.boot(k, `Boot{side}{i}`, V(side * 0.8, 0, z), "#17171D", 1.55)
		end
	end
	k:blob("Chest", V(1.8, 1.7, 1.3), V(0, 2.75, -1.1), HORSE)
	Shapes.horseHead(k, V(0, 3.35, -1.15), 1, HORSE, "#C98F63", MANE)
	-- bow tie
	for side = -1, 1, 2 do
		Shapes.triangle(
			k,
			`Bow{side}`,
			0.6,
			0.55,
			0.2,
			V(side * 0.36, 3.55, -1.85),
			"#C8372F",
			V(0, 0, side * 90)
		)
	end
	k:blob("BowKnot", V(0.28, 0.32, 0.28), V(0, 3.55, -1.9), "#9E2A24")
	k:blob("Tail", V(0.5, 1.7, 0.6), V(0, 2.5, 2.75), MANE, V(-16, 0, 0))

	return k:finish({ idle = "twirl" })
end
