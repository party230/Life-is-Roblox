--!strict
-- Trenostruzzo Turbo 3000: an ostrich built into a green steam locomotive, on human feet, with a chimney on its head
-- and (as in the meme) a toilet on the cab roof.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local GREEN = "#2F8F57"
local GREEN_DARK = "#1F6440"
local BLACK = "#22232A"
local BRASS = "#E3B341"
local SKIN = "#E8A890"

return function(): Model
	local k = Kit.new("Trenostruzzo Turbo 3000", 7, 3.4)
	k:rod("Boiler", 3.0, 2.1, V(0, 2.95, -0.05), GREEN)
	k:rod("BoilerFront", 0.25, 2.2, V(0, 2.95, -1.6), BLACK)
	for i = -1, 1 do
		k:rod(`Hoop{i}`, 0.12, 2.18, V(0, 2.95, i * 0.95 - 0.05), BRASS)
	end
	k:box("Cab", V(2.4, 2.4, 1.5), V(0, 3.1, 2.05), GREEN_DARK)
	k:box("CabRoof", V(2.75, 0.22, 1.9), V(0, 4.38, 2.05), "#C8372F")
	k:box("Frame", V(1.9, 0.4, 4.5), V(0, 1.85, 0.6), BLACK)
	k:box("Buffer", V(2.4, 0.45, 0.25), V(0, 1.85, -1.7), "#C8372F")
	for side = -1, 1, 2 do
		k:box(`Window{side}`, V(0.1, 0.9, 0.85), V(side * 1.2, 3.4, 2.05), "#BFE6FA", DETAIL)
		k:rod(`BufferPad{side}`, 0.35, 0.5, V(side * 0.8, 1.85, -1.95), "#8D98A5")
		-- wheels and rod along the side
		for i = 0, 2 do
			k:part(
				`Wheel{side}{i}`,
				V(0.26, 1.15, 1.15),
				CFrame.new(side * 1.1, 1.75, -0.75 + i * 1.3),
				"#C8372F",
				{ shape = "cylinder" }
			)
			k:part(
				`WheelHub{side}{i}`,
				V(0.34, 0.45, 0.45),
				CFrame.new(side * 1.12, 1.75, -0.75 + i * 1.3),
				BRASS,
				{ shape = "cylinder" }
			)
		end
		k:box(`Coupling{side}`, V(0.12, 0.18, 2.9), V(side * 1.32, 1.62, 0.55), "#C9D1DA")
		-- plumes
		for i = 0, 2 do
			k:blob(
				`Plume{side}{i}`,
				V(0.35, 0.9, 1.5),
				V(side * 1.18, 3.3 - i * 0.22, 0.1 + i * 0.5),
				if i % 2 == 0 then BLACK else "#F4F4F4",
				V(20, side * -8, side * 18)
			)
		end
		-- legs with human feet
		local knee = V(side * 0.72, 1.05, 0.35)
		k:limb(`Thigh{side}`, V(side * 0.68, 1.8, 0), knee, 0.6, SKIN)
		k:limb(`Shin{side}`, knee, V(side * 0.75, 0.3, 0.05), 0.46, SKIN)
		k:within(CFrame.new(side * 0.78, 0, 0), 1.2, function()
			Shapes.foot(k, `Foot{side}`, V(0, 0, 0), SKIN)
		end)
	end
	-- neck, collar of feathers, head
	local neckTop = V(0, 5.3, -2.3)
	k:blob("Collar", V(1.4, 0.9, 1.3), V(0, 3.75, -1.35), "#F4F4F4")
	k:limb("Neck", V(0, 3.5, -1.3), neckTop, 0.62, SKIN)
	k:blob("Head", V(1.25, 1.1, 1.4), neckTop + V(0, 0.2, -0.15), SKIN)
	k:blob("BeakTop", V(0.85, 0.34, 1.15), neckTop + V(0, 0.1, -1.05), BLACK)
	k:blob("BeakLow", V(0.75, 0.24, 1.0), neckTop + V(0, -0.12, -0.95), "#3A3B45")
	k:eyes(5.68, 0.46, -2.85, 0.5, "#FFD93B")
	Shapes.brows(k, 6.02, 0.46, -2.88, 0.5, 16, BLACK)
	-- chimney on the head with smoke
	k:post("Chimney", 0.75, 0.55, V(0, 6.2, -2.35), BLACK)
	k:post("ChimneyTop", 0.2, 0.8, V(0, 6.6, -2.35), BRASS)
	for i, at in { V(0.05, 6.95, -2.2), V(0.25, 7.25, -1.8), V(0.0, 7.45, -1.3) } :: { Vector3 } do
		k:blob(`Smoke{i}`, V(0.45, 0.42, 0.45) * (1 + i * 0.25), at, "#EEF1F4", nil, { transparency = 0.15 })
	end
	-- toilet on the roof
	k:post("ToiletFoot", 0.45, 0.6, V(0, 4.72, 1.85), "#FFFFFF")
	k:blob("ToiletBowl", V(0.95, 0.6, 1.15), V(0, 5.05, 1.75), "#FFFFFF")
	k:box("ToiletSeat", V(0.85, 0.1, 0.95), V(0, 5.32, 1.75), "#C98A4B")
	k:box("ToiletTank", V(0.95, 0.85, 0.4), V(0, 5.55, 2.4), "#FFFFFF")
	k:box("ToiletLid", V(1.05, 0.12, 0.5), V(0, 6.0, 2.4), "#F0F0EE")

	return k:finish({ idle = "bob" })
end
