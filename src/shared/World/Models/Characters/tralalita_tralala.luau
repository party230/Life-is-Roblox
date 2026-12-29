--!strict
-- Tralalita Tralala: a pink shark with long lashes, red lipstick and a big pink bow, on three legs in pink trainers.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }

return function(): Model
	local k = Kit.new("Tralalita Tralala", 5.4, 3.4)
	Shapes.shark(k, {
		skin = "#F59AC1",
		belly = "#FFF0F6",
		dark = "#C96A97",
		leg = "#FFE1EC",
		shoe = "#F0509A",
		sole = "#FFFFFF",
	})
	Shapes.sharkBow(k, "#FF6FB5")
	-- floating hearts
	for i, at in { V(-1.75, 4.9, -0.4), V(1.85, 4.4, 0.6), V(1.6, 5.4, -1.0) } :: { Vector3 } do
		local s = 0.55 - i * 0.06
		for side = -1, 1, 2 do
			k:blob(
				`Heart{i}{side}`,
				V(0.62, 0.95, 0.4) * s,
				at + V(side * 0.2 * s, 0, 0),
				"#F0407A",
				V(0, 0, side * 38 * -1),
				DETAIL
			)
		end
	end

	return k:finish({ idle = "bob" })
end
