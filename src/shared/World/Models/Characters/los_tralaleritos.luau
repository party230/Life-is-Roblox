--!strict
-- Los Tralaleritos: three little Tralaleros in blue trainers.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new

return function(): Model
	local k = Kit.new("Los Tralaleritos", 3.2, 4)
	for i, at in { V(0, 0, -1.05), V(-1.95, 0, 0.7), V(1.95, 0, 0.7) } :: { Vector3 } do
		k:within(
			CFrame.new(at) * CFrame.Angles(0, math.rad(if i == 1 then 0 elseif i == 2 then -10 else 10), 0),
			0.5,
			function()
				Shapes.shark(k, {
					skin = if i == 1 then "#6F8FB2" elseif i == 2 then "#7FA6CC" else "#5E7C9E",
					belly = "#EEF3F6",
					dark = "#4E6A88",
					leg = "#DCE6EE",
					shoe = "#2667E0",
					sole = "#FFFFFF",
					small = true,
				})
			end
		)
	end

	return k:finish({ idle = "bob" })
end
