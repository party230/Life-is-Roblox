--!strict
-- Tralalero Tralala: a blue-grey shark with a white belly standing on three legs in blue sneakers.
-- Built from the commonly known meme image (no reference in assets/reference yet). No brand logos on the shoes.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

return function(): Model
	local k = Kit.new("Tralalero Tralala", 5.0, 3.4)
	Shapes.shark(k, {
		skin = "#6F8FB2",
		belly = "#EEF3F6",
		dark = "#4E6A88",
		leg = "#DCE6EE",
		shoe = "#2667E0",
		sole = "#FFFFFF",
	})
	return k:finish({ idle = "bob" })
end
