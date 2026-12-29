--!strict
-- Trippi Troppi: an orange tabby cat's head on a curled shrimp's body with rows of little shrimp legs.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local SHELL = "#F58E6C"
local SHELL_LIGHT = "#FFC2A3"
local LEG = "#E8734F"

return function(): Model
	local k = Kit.new("Trippi Troppi", 4.9, 3.2)
	-- the shrimp's back: segments along an arc from the head to the tail tucked under
	local function arc(t: number): Vector3
		local a = math.rad(145 - t * 215)
		return V(0, 2.25 + 1.4 * math.sin(a), 0.55 + 1.6 * math.cos(a))
	end
	for i = 0, 7 do
		local t = i / 7
		local d = 2.0 - t * 1.1
		local turn = 145 - t * 215 - 90
		k:blob(
			`Segment{i}`,
			V(d, d, d * 0.72),
			arc(t),
			if i % 2 == 0 then SHELL else SHELL_LIGHT,
			V(-turn, 0, 0)
		)
	end
	k:blob("Belly", V(1.3, 1.5, 2.0), V(0, 2.1, 0.35), SHELL_LIGHT)
	-- tail fan
	for side = -1, 1 do
		k:blob(`TailFan{side}`, V(0.6, 0.18, 1.2), V(side * 0.42, 0.72, 0.15), LEG, V(-8, side * -26, 0))
	end
	Shapes.catHead(k, V(0, 3.55, -1.35), 1, "#F2A045", "#C76B1E", "#9BD45A")
	-- shrimp legs and feelers
	for side = -1, 1, 2 do
		for i = 0, 3 do
			local top, knee = V(side * 0.6, 1.9, -0.75 + i * 0.6), V(side * 1.25, 1.25, -0.95 + i * 0.66)
			k:limb(`LegTop{side}{i}`, top, knee, 0.24, LEG)
			k:limb(`LegLow{side}{i}`, knee, V(side * 1.35, 0.05, -1.1 + i * 0.7), 0.18, LEG)
			k:blob(`LegKnee{side}{i}`, V(0.28, 0.28, 0.28), knee, LEG)
		end
		local bend = V(side * 0.9, 5.4, -2.0)
		k:limb(`Feeler{side}`, V(side * 0.3, 4.4, -1.6), bend, 0.09, LEG, DETAIL)
		k:limb(`FeelerTip{side}`, bend, V(side * 1.6, 5.5, -1.1), 0.07, LEG, DETAIL)
	end

	return k:finish({ idle = "sway" })
end
