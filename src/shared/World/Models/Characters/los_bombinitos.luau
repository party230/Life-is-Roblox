--!strict
-- Los Bombinitos: three happy little white geese with turbines, flying in formation.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new

return function(): Model
	local k = Kit.new("Los Bombinitos", 3.4, 4)
	for _, at in { V(0, 0.9, -1.5), V(-2.25, 0, 1.1), V(2.25, 0, 1.1) } :: { Vector3 } do
		k:within(CFrame.new(at), 0.5, function()
			Shapes.jetGoose(k, { plane = "#E4E9EE", tip = "#3FA9F5", happy = true })
		end)
	end

	return k:finish({ hover = 1.3, idle = "fly" })
end
