--!strict
-- Pipi Kiwi: a raccoon whose body is half a kiwi fruit, cut side forward, on grey legs with bare feet.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local PEEL = "#7D5A34"
local FLESH = "#7CC83A"
local FUR = "#8D929C"
local MASK = "#33343C"
local SKIN = "#E9B99A"

return function(): Model
	local k = Kit.new("Pipi Kiwi", 5.9, 3.2)
	k:blob("Peel", V(3.1, 3.1, 1.7), V(0, 2.5, 0.25), PEEL)
	k:rod("PeelRim", 0.45, 3.1, V(0, 2.5, -0.35), PEEL)
	k:rod("Flesh", 0.1, 2.85, V(0, 2.5, -0.6), FLESH)
	k:rod("FleshPale", 0.1, 1.75, V(0, 2.5, -0.64), "#B5E26A")
	k:blob("Core", V(0.8, 1.05, 0.2), V(0, 2.5, -0.68), "#F6F7DC")
	for i = 0, 13 do
		local a = i * math.pi / 7
		k:blob(
			`Seed{i}`,
			V(0.13, 0.26, 0.12),
			V(math.sin(a) * 0.98, 2.5 + math.cos(a) * 0.98, -0.66),
			"#231F1A",
			V(0, 0, -math.deg(a)),
			DETAIL
		)
	end
	-- raccoon head
	k:blob("Head", V(2.3, 1.8, 1.8), V(0, 4.75, -0.1), FUR)
	k:blob("Brow", V(1.7, 0.5, 0.5), V(0, 5.18, -0.78), "#E8E9EC")
	k:blob("Muzzle", V(0.95, 0.7, 0.9), V(0, 4.42, -0.95), "#F1F1F3")
	k:blob("Nose", V(0.34, 0.26, 0.26), V(0, 4.58, -1.4), "#1B1A20", nil, DETAIL)
	Shapes.smile(k, 4.3, -1.36, 0.5, "#3A2A2E")
	for side = -1, 1, 2 do
		k:blob(
			`Mask{side}`,
			V(1.0, 0.72, 0.5),
			V(side * 0.55, 4.82, -0.78),
			MASK,
			V(0, side * -18, side * -14)
		)
		k:blob(`Ear{side}`, V(0.7, 0.75, 0.35), V(side * 0.85, 5.6, 0), FUR)
		k:blob(`EarIn{side}`, V(0.42, 0.46, 0.2), V(side * 0.85, 5.58, -0.12), MASK)
		-- arms, legs and feet
		k:limb(`Arm{side}`, V(side * 1.4, 3.0, 0), V(side * 1.95, 2.1, -0.4), 0.42, FUR)
		k:blob(`Paw{side}`, V(0.5, 0.5, 0.5), V(side * 1.97, 2.02, -0.45), MASK)
		k:post(`Leg{side}`, 1.0, 0.6, V(side * 0.65, 0.8, 0), FUR)
		Shapes.foot(k, `Foot{side}`, V(side * 0.68, 0, -0.1), SKIN)
	end
	k:eyes(4.85, 0.5, -1.0, 0.44)
	-- ringed tail
	for i = 0, 4 do
		k:blob(
			`Tail{i}`,
			V(0.75, 0.75, 0.75),
			V(0, 1.5 + i * 0.42, 1.2 + i * 0.32),
			if i % 2 == 0 then FUR else MASK
		)
	end

	return k:finish({ idle = "bob" })
end
