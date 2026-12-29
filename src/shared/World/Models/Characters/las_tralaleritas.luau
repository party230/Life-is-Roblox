--!strict
-- Las Tralaleritas: three little pink sharks with bows, Tralalita's daughters.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new

return function(): Model
	local k = Kit.new("Las Tralaleritas", 3.2, 4)
	for i, at in { V(0, 0, -1.05), V(-1.95, 0, 0.7), V(1.95, 0, 0.7) } :: { Vector3 } do
		k:within(
			CFrame.new(at) * CFrame.Angles(0, math.rad(if i == 1 then 0 elseif i == 2 then -10 else 10), 0),
			0.5,
			function()
				Shapes.shark(k, {
					skin = if i == 1 then "#F59AC1" elseif i == 2 then "#FBB4D2" else "#EE84B3",
					belly = "#FFF0F6",
					dark = "#C96A97",
					leg = "#FFE1EC",
					shoe = "#F0509A",
					sole = "#FFFFFF",
					small = true,
				})
				Shapes.sharkBow(k, if i == 1 then "#FF6FB5" elseif i == 2 then "#C86FF0" else "#FF8E5E", true)
			end
		)
	end

	return k:finish({ idle = "bob" })
end
