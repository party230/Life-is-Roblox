--!strict
-- Tric Trac Baraboom: a giant zucchini with a long snout, zucchini leaves for ears, no arms and very big human feet.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local GREEN = "#4C8F3A"
local GREEN_DARK = "#2F6428"
local GREEN_LIGHT = "#8FC46A"
local SKIN = "#E0AE84"

return function(): Model
	local k = Kit.new("Tric Trac Baraboom", 6.5, 3)
	k:blob("Zucchini", V(2.4, 4.6, 2.3), V(0, 3.45, 0), GREEN)
	for i = 0, 3 do
		k:blob(`Rib{i}`, V(0.75, 4.65, 2.35), V(0, 3.45, 0), GREEN_DARK, V(0, i * 45 + 22.5, 0))
	end
	for i = 0, 15 do
		local y = -1.5 + (i % 8) * 0.42
		local a = i * 2.39996
		local r = 1.19 * math.sqrt(1 - (y / 2.3) ^ 2)
		k:blob(
			`Speck{i}`,
			V(0.18, 0.24, 0.18),
			V(math.sin(a) * r, 3.45 + y, math.cos(a) * r),
			GREEN_LIGHT,
			nil,
			DETAIL
		)
	end
	k:post("Stem", 0.7, 0.55, V(0, 5.95, 0.05), "#7FAE5A", V(8, 0, 10))
	-- long drooping snout
	k:blob("Snout", V(1.0, 0.95, 1.9), V(0, 4.05, -1.55), GREEN_LIGHT, V(-14, 0, 0))
	k:blob("SnoutTip", V(0.85, 0.85, 0.8), V(0, 3.75, -2.35), "#6FA552")
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.14, 0.18, 0.1), V(side * 0.18, 3.85, -2.72), "#24401C", nil, DETAIL)
	end
	k:box("Mouth", V(0.8, 0.1, 0.12), V(0, 3.45, -1.28), "#24401C", DETAIL)
	k:eyes(4.75, 0.42, -0.95, 0.4)
	Shapes.brows(k, 5.08, 0.42, -0.95, 0.42, 14, "#24401C")
	for side = -1, 1, 2 do
		-- leaf ears
		k:limb(`EarStem{side}`, V(side * 0.8, 5.0, 0), V(side * 1.35, 5.5, 0), 0.18, "#7FAE5A")
		k:blob(
			`Ear{side}`,
			V(1.5, 1.25, 0.24),
			V(side * 1.75, 5.75, 0),
			"#5FAE45",
			V(0, side * -20, side * 32)
		)
		k:blob(
			`EarVein{side}`,
			V(1.2, 0.12, 0.28),
			V(side * 1.75, 5.75, 0),
			"#A9D888",
			V(0, side * -20, side * 32)
		)
		-- legs and big feet
		k:post(`Leg{side}`, 1.3, 0.75, V(side * 0.62, 0.95, 0), GREEN)
		k:within(CFrame.new(side * 0.78, 0, -0.1), 1.45, function()
			Shapes.foot(k, `Foot{side}`, V(0, 0, 0), SKIN)
		end)
	end

	return k:finish({ idle = "sway" })
end
