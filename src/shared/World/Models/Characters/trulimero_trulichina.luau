--!strict
-- Trulimero Trulichina: a goldfish body with a grey tabby cat's head, walking on four human legs.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FISH = "#F08A2C"
local FISH_DARK = "#D96A17"
local BELLY = "#FFD9A0"
local FUR = "#9BA0AA"
local FUR_DARK = "#6B707C"
local SKIN = "#E9B48C"

return function(): Model
	local k = Kit.new("Trulimero Trulichina", 5.8, 3.4)
	k:blob("Fish", V(2.2, 2.7, 4.8), V(0, 3.1, 0.3), FISH)
	k:blob("FishBelly", V(1.9, 1.7, 4.2), V(0, 2.6, 0.2), BELLY)
	-- scales down each side
	for side = -1, 1, 2 do
		for row = 0, 2 do
			for i = 0, 3 do
				local y, z = 0.65 - row * 0.5, -0.75 + i * 0.68 + (row % 2) * 0.34
				local x = 1.1 * math.sqrt(math.max(1 - (y / 1.35) ^ 2 - (z / 2.4) ^ 2, 0))
				k:blob(
					`Scale{side}{row}{i}`,
					V(0.18, 0.52, 0.52),
					V(side * x, 3.1 + y, 0.3 + z),
					FISH_DARK,
					V(0, side * z * 14, 0),
					DETAIL
				)
			end
		end
		k:blob(`SideFin{side}`, V(0.18, 0.8, 1.2), V(side * 1.3, 2.5, 0.1), FISH_DARK, V(-20, 0, side * 38))
		k:blob(
			`TailLobe{side}`,
			V(0.24, 1.15, 2.2),
			V(0, 3.2 + side * 0.65, 3.25),
			FISH_DARK,
			V(side * -36, 0, 0)
		)
	end
	k:blob("DorsalFin", V(0.24, 1.3, 2.3), V(0, 4.45, 0.7), FISH_DARK, V(-12, 0, 0))
	Shapes.catHead(k, V(0, 3.95, -2.2), 1, FUR, FUR_DARK, "#B8E05A")
	for side = -1, 1, 2 do
		-- four human legs
		for i, z in { -0.95, 1.5 } do
			k:post(`Leg{side}{i}`, 1.7, 0.6, V(side * 0.68, 1.1, z), SKIN)
			k:blob(`Knee{side}{i}`, V(0.68, 0.5, 0.66), V(side * 0.68, 1.25, z - 0.04), SKIN)
			Shapes.foot(k, `Foot{side}{i}`, V(side * 0.7, 0, z), SKIN)
		end
	end

	return k:finish({ idle = "bob" })
end
