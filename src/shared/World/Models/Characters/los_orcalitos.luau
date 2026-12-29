--!strict
-- Los Orcalitos: three baby orcas with big blue eyes, each on two legs in white trainers.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new

return function(): Model
	local k = Kit.new("Los Orcalitos", 3.6, 4)
	for i, at in { V(0, 0, -1.05), V(-1.95, 0, 0.7), V(1.95, 0, 0.7) } :: { Vector3 } do
		k:within(
			CFrame.new(at) * CFrame.Angles(0, math.rad(if i == 1 then 0 elseif i == 2 then -10 else 10), 0),
			0.5,
			function()
				Shapes.orca(k, 2, "#5FC1F5", "#F4F6F8", "#2B2E38")
			end
		)
	end

	return k:finish({ idle = "bob" })
end
