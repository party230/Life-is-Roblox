--!strict
-- Nuclearo Dinossauro: a grey bomber plane with a brown T-rex's head and feet, tiny arms and glowing green reactors.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local GREY = "#8A929D"
local GREY_DARK = "#5B636F"
local BROWN = "#8B5E3A"
local BROWN_DARK = "#664225"
local GLOW = "#6CF05A"

return function(): Model
	local k = Kit.new("Nuclearo Dinossauro", 6, 4)
	k:blob("Fuselage", V(2.3, 2.2, 6.2), V(0, 3.0, 0.7), GREY)
	k:blob("Belly", V(1.9, 1.4, 4.6), V(0, 2.45, 0.6), "#A9B1BB")
	for i = 0, 2 do
		k:rod(`Panel{i}`, 0.08, 2.24 - i * 0.18, V(0, 3.0, 0.4 + i * 0.95), GREY_DARK)
	end
	-- T-rex neck and head
	k:blob("Neck", V(1.8, 1.9, 1.9), V(0, 3.6, -1.75), BROWN)
	k:blob("Head", V(1.9, 1.6, 2.0), V(0, 4.6, -2.35), BROWN)
	k:box("Snout", V(1.4, 0.8, 1.7), V(0, 4.6, -3.55), BROWN)
	k:blob("SnoutTop", V(1.4, 0.7, 1.8), V(0, 4.95, -3.45), BROWN)
	k:box("Jaw", V(1.25, 0.35, 1.8), V(0, 3.75, -3.35), BROWN_DARK, nil, V(-8, 0, 0))
	k:box("Gum", V(1.15, 0.36, 1.6), V(0, 4.03, -3.4), "#8E2F2F", DETAIL)
	for side = -1, 1, 2 do
		for i = 0, 3 do
			k:wedge(
				`Tooth{side}{i}`,
				V(0.16, 0.3, 0.2),
				V(side * 0.62, 4.08, -2.95 - i * 0.42),
				"#FFFFFF",
				V(180, 0, 0),
				DETAIL
			)
			k:wedge(
				`ToothLow{side}{i}`,
				V(0.14, 0.22, 0.18),
				V(side * 0.54, 3.98, -2.8 - i * 0.42),
				"#FFFFFF",
				nil,
				DETAIL
			)
		end
		k:blob(`Nostril{side}`, V(0.18, 0.14, 0.14), V(side * 0.36, 5.05, -4.3), "#3A2416", nil, DETAIL)
		k:blob(`BrowBump{side}`, V(0.8, 0.4, 0.9), V(side * 0.6, 5.35, -2.75), BROWN_DARK, V(0, 0, side * 12))
		-- tiny arms
		k:limb(`Arm{side}`, V(side * 0.8, 3.0, -2.05), V(side * 1.0, 2.6, -2.75), 0.3, BROWN)
		for c = -1, 1, 2 do
			Shapes.horn(
				k,
				`ArmClaw{side}{c}`,
				V(side * 1.0 + c * 0.08, 2.6, -2.75),
				V(side * 1.0 + c * 0.16, 2.4, -3.1),
				0.14,
				"#F4EBD8"
			)
		end
		-- wings with a reactor each
		k:box(`Wing{side}`, V(3.4, 0.26, 2.0), V(side * 2.6, 3.1, 0.7), GREY, nil, V(0, side * -10, side * 3))
		k:box(
			`WingTip{side}`,
			V(0.5, 0.28, 1.5),
			V(side * 4.45, 3.2, 1.0),
			"#F2C230",
			nil,
			V(0, side * -10, side * 3)
		)
		k:rod(`Reactor{side}`, 2.0, 1.1, V(side * 2.35, 2.65, 0.4), GREY_DARK)
		k:rod(
			`ReactorGlow{side}`,
			2.12,
			0.75,
			V(side * 2.35, 2.65, 0.4),
			GLOW,
			{ role = "glow", material = Enum.Material.Neon }
		)
		k:rod(`ReactorBand{side}`, 0.3, 1.18, V(side * 2.35, 2.65, 0.4), "#F2C230")
		k:box(`Stabilizer{side}`, V(1.6, 0.2, 1.1), V(side * 1.0, 3.2, 3.35), GREY, nil, V(0, side * -12, 0))
		-- T-rex legs
		k:blob(`Thigh{side}`, V(1.05, 1.7, 1.4), V(side * 0.95, 1.9, 0.5), BROWN)
		k:limb(`Shin{side}`, V(side * 0.95, 1.4, 0.75), V(side * 0.95, 0.35, 0.3), 0.55, BROWN)
		k:blob(`Foot{side}`, V(1.05, 0.55, 1.5), V(side * 0.95, 0.28, -0.1), BROWN)
		for t = -1, 1 do
			Shapes.horn(
				k,
				`Claw{side}{t}`,
				V(side * 0.95 + t * 0.32, 0.2, -0.65),
				V(side * 0.95 + t * 0.38, 0.1, -1.15),
				0.26,
				"#F4EBD8"
			)
		end
	end
	k:eyes(5.12, 0.66, -3.05, 0.5, "#F7E04A")
	k:wedge("TailFin", V(0.3, 1.9, 1.5), V(0, 4.4, 3.2), GREY_DARK)
	-- warning sign on the tail: yellow disc, black dot and three blades
	for side = -1, 1, 2 do
		k:part(
			`Sign{side}`,
			V(0.06, 1.0, 1.0),
			CFrame.new(side * 1.12, 3.35, 1.95),
			"#F2C230",
			{ shape = "cylinder", role = "detail" }
		)
		for i = 0, 2 do
			local a = i * 2 * math.pi / 3
			k:part(
				`SignBlade{side}{i}`,
				V(0.1, 0.3, 0.34),
				CFrame.new(side * 1.13, 3.35 + math.cos(a) * 0.27, 1.95 + math.sin(a) * 0.27)
					* CFrame.Angles(a, 0, 0),
				"#1B1B20",
				DETAIL
			)
		end
	end

	return k:finish({ idle = "sway" })
end
