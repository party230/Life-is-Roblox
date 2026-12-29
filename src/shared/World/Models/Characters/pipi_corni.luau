--!strict
-- Pipi Corni: a happy dormouse with a corn cob for a body and the husk peeled back around its feet.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#C98A4B"
local FUR_LIGHT = "#F3D9B1"
local CORN = "#F7C52D"
local KERNEL = "#FFDD5C"
local HUSK = "#6FB445"

return function(): Model
	local k = Kit.new("Pipi Corni", 6.1, 3)
	k:blob("Cob", V(2.1, 3.7, 2.1), V(0, 2.5, 0), CORN)
	for row = -3, 3 do
		local y = row * 0.42
		local r = 1.05 * math.sqrt(1 - (y / 1.85) ^ 2)
		for i = -2, 2 do
			local a = (i + (row % 2) * 0.5) * 0.52
			k:blob(
				`Kernel{row}{i}`,
				V(0.46, 0.42, 0.3),
				V(math.sin(a) * r, 2.5 + y, -math.cos(a) * r),
				KERNEL,
				V(0, -math.deg(a), 0)
			)
		end
	end
	-- husk leaves
	for i = 0, 5 do
		local a = i * math.pi / 3 + 0.5
		k:blob(
			`Husk{i}`,
			V(1.1, 2.0, 0.3),
			V(math.sin(a) * 1.05, 1.35, math.cos(a) * 1.05),
			if i % 2 == 0 then HUSK else "#8CCB5A",
			V(math.cos(a) * 24, math.deg(a), -math.sin(a) * 24)
		)
	end
	-- dormouse head
	k:blob("Head", V(2.3, 1.9, 1.9), V(0, 4.75, -0.1), FUR)
	k:blob("Cheeks", V(1.7, 0.95, 0.8), V(0, 4.45, -0.78), FUR_LIGHT)
	k:blob("Nose", V(0.28, 0.22, 0.22), V(0, 4.72, -1.2), "#E8788A", nil, DETAIL)
	Shapes.smile(k, 4.42, -1.16, 0.62, "#5A3324")
	k:eyes(4.95, 0.56, -0.95, 0.46)
	for side = -1, 1, 2 do
		k:blob(`Blush{side}`, V(0.34, 0.22, 0.14), V(side * 0.75, 4.5, -0.98), "#F59A8B", nil, DETAIL)
		k:blob(`Ear{side}`, V(0.95, 1.0, 0.34), V(side * 0.92, 5.65, 0.05), FUR)
		k:blob(`EarIn{side}`, V(0.62, 0.68, 0.2), V(side * 0.92, 5.62, -0.08), "#F5B9A0")
		k:limb(`Arm{side}`, V(side * 0.6, 3.6, -0.1), V(side * 1.35, 2.75, -0.95), 0.42, FUR)
		k:blob(`Paw{side}`, V(0.46, 0.44, 0.46), V(side * 1.35, 2.7, -0.95), FUR_LIGHT)
		k:blob(`Foot{side}`, V(0.85, 0.5, 1.5), V(side * 0.62, 0.25, -0.35), FUR)
	end
	-- bushy tail
	k:limb("TailStem", V(0, 1.1, 0.9), V(0.3, 1.8, 1.9), 0.4, FUR)
	k:blob("Tail", V(0.9, 1.7, 0.95), V(0.35, 2.7, 2.05), FUR, V(12, 0, 0))

	return k:finish({ idle = "bob" })
end
