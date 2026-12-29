--!strict
-- Bombombini Gusini: a white goose fused with a jet fighter: swept wings, twin tail fins and a turbine under each wing.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

return function(): Model
	local k = Kit.new("Bombombini Gusini", 4.6, 4)
	Shapes.jetGoose(k, { plane = "#8D98A5", tip = "#C8372F", happy = false })

	return k:finish({ hover = 1.3, idle = "fly" })
end
