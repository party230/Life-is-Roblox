--!strict
-- Chef Crabracadabra: a crab in a chef's checked jacket and tall hat, with a curly moustache and a frying pan.

local Kit = require("../Kit")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local RED = "#E2492F"
local RED_DARK = "#B8331E"
local WHITE = "#F8F8F6"

return function(): Model
	local k = Kit.new("Chef Crabracadabra", 5.9, 4)
	k:blob("Shell", V(3.6, 2.4, 2.6), V(0, 2.55, 0), RED)
	k:blob("Jacket", V(3.3, 2.0, 2.7), V(0, 2.1, -0.08), WHITE)
	-- checked apron
	k:box("Apron", V(1.6, 1.3, 0.14), V(0, 1.8, -1.36), WHITE, nil, V(-6, 0, 0))
	for row = -1, 1 do
		for i = -2, 2 do
			if (row + i) % 2 == 0 then
				k:box(
					`Check{row}{i}`,
					V(0.32, 0.42, 0.06),
					V(i * 0.32, 1.8 + row * 0.42, -1.44 + row * -0.045),
					RED,
					DETAIL,
					V(-6, 0, 0)
				)
			end
		end
	end
	k:blob("Scarf", V(1.7, 0.5, 0.7), V(0, 2.72, -1.0), "#2F7FD0")
	k:blob("ScarfKnot", V(0.42, 0.42, 0.32), V(0, 2.62, -1.4), "#2567AC")
	-- eyes on stalks
	for side = -1, 1, 2 do
		k:limb(`Stalk{side}`, V(side * 0.5, 3.3, -0.75), V(side * 0.55, 4.0, -0.95), 0.28, RED)
	end
	k:eyes(4.15, 0.55, -1.05, 0.66)
	-- moustache and smile
	for side = -1, 1, 2 do
		k:blob(
			`Moustache{side}`,
			V(0.85, 0.3, 0.28),
			V(side * 0.4, 3.2, -1.22),
			"#2B1B14",
			V(0, side * -14, side * -10),
			DETAIL
		)
		k:blob(
			`MoustacheCurl{side}`,
			V(0.26, 0.4, 0.24),
			V(side * 0.86, 3.3, -1.08),
			"#2B1B14",
			V(0, 0, side * -20),
			DETAIL
		)
	end
	-- hat
	k:post("HatBand", 0.7, 1.7, V(0, 4.0, 0.1), WHITE)
	for i = 0, 4 do
		local a = i * 2 * math.pi / 5
		k:blob(`HatPuff{i}`, V(1.2, 1.15, 1.2), V(math.sin(a) * 0.6, 4.75, 0.1 + math.cos(a) * 0.6), WHITE)
	end
	k:blob("HatTop", V(1.5, 1.1, 1.5), V(0, 5.1, 0.1), WHITE)
	for side = -1, 1, 2 do
		-- three walking legs each side
		for i = -1, 1 do
			local knee = V(side * 2.15, 1.75, i * 0.75 + 0.2)
			k:limb(`LegTop{side}{i}`, V(side * 1.3, 2.0, i * 0.5 + 0.2), knee, 0.38, RED)
			k:blob(`LegKnee{side}{i}`, V(0.42, 0.42, 0.42), knee, RED_DARK)
			k:limb(`LegLow{side}{i}`, knee, V(side * 2.35, 0.05, i * 0.95 + 0.2), 0.3, RED_DARK)
		end
		-- arms and claws
		local elbow, wrist = V(side * 2.15, 2.85, -0.85), V(side * 1.95, 3.35, -1.6)
		k:limb(`Arm{side}`, V(side * 1.35, 2.6, -0.4), elbow, 0.46, RED)
		k:blob(`Elbow{side}`, V(0.5, 0.5, 0.5), elbow, RED_DARK)
		k:limb(`Forearm{side}`, elbow, wrist, 0.44, RED)
		k:blob(`Claw{side}`, V(1.0, 1.1, 0.7), wrist + V(0, 0.35, -0.1), RED)
		k:blob(
			`PincerA{side}`,
			V(0.42, 1.0, 0.45),
			wrist + V(side * 0.34, 1.0, -0.1),
			RED,
			V(0, 0, side * 14)
		)
		k:blob(
			`PincerB{side}`,
			V(0.34, 0.85, 0.4),
			wrist + V(side * -0.3, 0.95, -0.1),
			RED_DARK,
			V(0, 0, side * -16)
		)
	end
	-- frying pan in one claw
	k:limb("PanHandle", V(1.95, 4.0, -1.75), V(2.05, 5.0, -1.85), 0.18, "#2B2D35")
	k:post("Pan", 0.24, 1.35, V(2.1, 5.65, -1.9), "#2B2D35", V(74, 0, 0))
	k:post("Egg", 0.28, 0.85, V(2.1, 5.65, -1.92), "#FFFFFF", V(74, 0, 0), DETAIL)
	k:blob("Yolk", V(0.36, 0.36, 0.2), V(2.1, 5.65, -2.08), "#FFC02E", nil, DETAIL)

	return k:finish({ idle = "sway" })
end
