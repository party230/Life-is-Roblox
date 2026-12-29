--!strict
-- Zibra Zubra Zibralini: a zebra's head and legs on a watermelon body, with brown boots on the front hooves.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local WHITE = "#F4F4F2"
local BLACK = "#24232A"

return function(): Model
	local k = Kit.new("Zibra Zubra Zibralini", 5.9, 3.2)
	Shapes.melon(k, "Melon", 2.7, 3.9, V(0, 2.55, 0.45), "z")
	Shapes.horseHead(k, V(0, 3.2, -0.85), 1, WHITE, "#3B3A42", BLACK, BLACK)
	for side = -1, 1, 2 do
		for i, z in { -0.65, 1.55 } do
			k:post(`Leg{side}{i}`, 1.8, 0.62, V(side * 0.78, 1.1, z), WHITE)
			for s = 0, 1 do
				k:post(`LegStripe{side}{i}{s}`, 0.18, 0.66, V(side * 0.78, 1.65 - s * 0.38, z), BLACK)
			end
		end
		Shapes.boot(k, `Boot{side}`, V(side * 0.78, 0, -0.65), "#8A5528", 1.0)
		k:post(`Hoof{side}`, 0.4, 0.74, V(side * 0.78, 0.2, 1.55), BLACK)
	end
	-- tail
	k:limb("Tail", V(0, 3.0, 2.3), V(0, 2.2, 2.95), 0.2, WHITE)
	k:blob("TailTuft", V(0.42, 0.9, 0.42), V(0, 1.85, 3.0), BLACK, V(-12, 0, 0))

	return k:finish({ idle = "bob" })
end
