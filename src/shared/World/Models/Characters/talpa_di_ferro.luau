--!strict
-- Talpa Di Ferro, the iron mole: riveted steel armour with spikes, round goggles, big digging claws and a drill for a
-- mouth. The drill turns.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local STEEL = "#8E9AA8"
local STEEL_DARK = "#5E6876"
local FUR = "#3E4048"
local BRASS = "#D9A23B"

return function(): Model
	local k = Kit.new("Talpa Di Ferro", 5.6, 3.4)
	k:blob("Armour", V(2.9, 3.2, 2.6), V(0, 2.3, 0.1), STEEL)
	k:blob("ChestPlate", V(1.9, 2.1, 1.0), V(0, 2.2, -0.85), "#B4BECA")
	Shapes.bands(k, "Belt", 2.75, 3.2, V(0, 2.3, 0.1), "y", { -0.55 }, 0.3, STEEL_DARK)
	for side = -1, 1, 2 do
		for i = 0, 1 do
			k:blob(
				`Rivet{side}{i}`,
				V(0.2, 0.2, 0.16),
				V(side * 0.62, 2.75 - i * 0.95, -1.18),
				STEEL_DARK,
				nil,
				DETAIL
			)
		end
	end
	k:blob("Head", V(2.2, 1.9, 2.1), V(0, 4.05, -0.1), FUR)
	k:blob("Helmet", V(2.3, 1.5, 2.1), V(0, 4.45, 0.15), STEEL)
	-- goggles
	for side = -1, 1, 2 do
		k:rod(`Rim{side}`, 0.42, 0.96, V(side * 0.53, 4.4, -0.98), BRASS)
		k:rod(`EyeLens{side}`, 0.44, 0.72, V(side * 0.53, 4.4, -1.02), "#8FE3F2", { role = "eye" })
		k:blob(
			`Pupil{side}`,
			V(0.34, 0.38, 0.14),
			V(side * 0.48, 4.36, -1.24),
			"#141018",
			nil,
			{ role = "pupil" }
		)
		k:blob(`Shine{side}`, V(0.12, 0.12, 0.08), V(side * 0.48 + 0.1, 4.48, -1.3), "#FFFFFF", nil, DETAIL)
	end
	-- drill: discs that shrink to a point, turning about the front-back axis
	k:rod("DrillCollar", 0.4, 1.15, V(0, 3.65, -1.1), STEEL_DARK)
	local hub = k:rod("DrillHub", 0.4, 0.95, V(0, 3.62, -1.45), "#C9D1DA")
	k:spinner(hub, 2.5)
	for i = 1, 5 do
		k:weldTo(
			k:rod(
				`Drill{i}`,
				0.34,
				0.95 - i * 0.15,
				V(0, 3.62, -1.45 - i * 0.3),
				if i % 2 == 0 then "#C9D1DA" else "#9AA5B2"
			),
			hub
		)
	end
	for i = 0, 3 do
		k:weldTo(
			k:blob(
				`DrillThread{i}`,
				V(1.12 - i * 0.24, 1.12 - i * 0.24, 0.16),
				V(0, 3.62, -1.5 - i * 0.38),
				STEEL_DARK,
				V(20, 0, 0)
			),
			hub
		)
	end
	-- spikes over the back
	for row = 0, 2 do
		for i = -1, 1 do
			local at =
				V(i * 0.85, 4.75 - row * 1.0 - math.abs(i) * 0.25, 0.7 + row * 0.34 - math.abs(i) * 0.25)
			Shapes.horn(k, `Spike{row}{i}`, at, at + V(i * 0.55, 0.6, 0.85), 0.42, "#C9D1DA")
		end
	end
	-- arms with digging claws, stubby feet
	for side = -1, 1, 2 do
		local shoulder, hand = V(side * 1.3, 2.9, 0), V(side * 1.95, 2.05, -0.75)
		k:blob(`Shoulder{side}`, V(1.0, 1.0, 1.0), shoulder, STEEL_DARK)
		k:limb(`Arm{side}`, shoulder, hand, 0.62, STEEL)
		k:blob(`Paw{side}`, V(0.95, 0.85, 0.75), hand, FUR)
		for c = -1, 1 do
			Shapes.horn(
				k,
				`Claw{side}{c}`,
				hand + V(c * 0.28, -0.05, -0.2),
				hand + V(c * 0.4, -0.35, -1.15),
				0.32,
				"#F1EDE0"
			)
		end
		k:post(`Leg{side}`, 0.7, 0.9, V(side * 0.7, 0.7, 0.1), STEEL_DARK)
		k:blob(`Foot{side}`, V(1.1, 0.62, 1.5), V(side * 0.75, 0.3, -0.25), STEEL)
	end

	return k:finish({ idle = "sway" })
end
