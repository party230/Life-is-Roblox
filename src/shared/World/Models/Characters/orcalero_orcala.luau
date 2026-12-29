--!strict
-- Orcalero Orcala: an orca with a tall fin walking on three white legs in black-and-white trainers.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

return function(): Model
	local k = Kit.new("Orcalero Orcala", 6.1, 3.4)
	Shapes.orca(k, 3, "#FFFFFF", "#2B2E38", "#FFFFFF")

	return k:finish({ idle = "bob" })
end
