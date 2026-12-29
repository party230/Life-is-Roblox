--!strict
-- Teapotamus (Water, "Boiling Geyser"): a porcelain teapot with a hippo's head and legs: spout on one side,
-- handle on the other, lid on top, always steaming. DESIGN PROPOSAL (see toastronaut.luau).

local Kit = require("../../../../src/shared/World/Models/Kit")

local CHINA = "#F3F8FF"
local BLUE = "#2F6FD0"
local BLUE_LIGHT = "#7FB2F2"
local HIDE = "#8FB4E3"
local HIDE_LIGHT = "#B4D0F3"
local GOLD = "#FFD23F"

return function(): Model
	local k = Kit.new("Teapotamus", 5.6, 3.8)
	local V = Vector3.new

	k:blob("Pot", V(4.0, 3.2, 3.7), V(0, 2.55, 0.3), CHINA)
	k:post("Band", 0.42, 3.86, V(0, 2.55, 0.3), BLUE)
	k:post("BandGold", 0.1, 3.9, V(0, 2.82, 0.3), GOLD)
	k:post("BandGold2", 0.1, 3.9, V(0, 2.28, 0.3), GOLD)
	k:post("LidRim", 0.24, 2.5, V(0, 3.96, 0.3), GOLD)
	k:blob("Lid", V(2.4, 1.05, 2.4), V(0, 4.1, 0.3), BLUE)
	k:blob("Knob", V(0.62, 0.62, 0.62), V(0, 4.78, 0.3), GOLD)

	-- spout (left), handle (right)
	k:limb("Spout1", V(-1.6, 2.2, 0.3), V(-2.55, 2.9, 0.3), 1.0, CHINA)
	k:blob("SpoutJoint", V(0.95, 0.95, 0.95), V(-2.55, 2.9, 0.3), CHINA)
	k:limb("Spout2", V(-2.55, 2.9, 0.3), V(-2.85, 3.95, 0.3), 0.72, CHINA)
	k:limb("SpoutTip", V(-2.83, 3.85, 0.3), V(-2.9, 4.1, 0.3), 0.9, BLUE)
	local h =
		{ V(1.65, 3.4, 0.3), V(2.55, 3.45, 0.3), V(2.95, 2.75, 0.3), V(2.6, 1.95, 0.3), V(1.8, 1.7, 0.3) }
	for i = 1, #h - 1 do
		k:limb(`Handle{i}`, h[i], h[i + 1], 0.42, BLUE)
		k:blob(`HandleJoint{i}`, V(0.44, 0.44, 0.44), h[i + 1], BLUE)
	end
	-- steam and boiling drops from the spout
	for i, p in { V(-2.95, 4.6, 0.3), V(-2.7, 5.05, 0.2), V(-3.05, 5.45, 0.4) } do
		local d = 0.45 + i * 0.12
		k:blob(`Steam{i}`, V(d, d, d), p, "#FFFFFF", nil, { transparency = 0.35 })
	end

	-- hippo head
	k:blob("Head", V(2.3, 1.9, 1.7), V(0, 2.95, -1.75), HIDE)
	k:blob("Snout", V(2.6, 1.45, 1.5), V(0, 2.3, -2.4), HIDE_LIGHT)
	k:box("Mouth", V(1.7, 0.12, 0.1), V(0, 1.95, -3.06), "#31507E", { role = "detail" })
	for side = -1, 1, 2 do
		k:blob(
			`Nostril{side}`,
			V(0.3, 0.22, 0.2),
			V(side * 0.5, 2.72, -2.98),
			"#31507E",
			nil,
			{ role = "detail" }
		)
		k:box(`Tooth{side}`, V(0.26, 0.34, 0.16), V(side * 0.6, 1.78, -3.0), "#FFFFFF", { role = "detail" })
		k:blob(`Ear{side}`, V(0.55, 0.62, 0.3), V(side * 0.85, 3.95, -1.6), HIDE)
		k:blob(`EarIn{side}`, V(0.3, 0.36, 0.2), V(side * 0.85, 3.94, -1.74), "#FF9DB8")
	end
	k:eyes(3.35, 0.5, -2.42, 0.52)

	for _, z in { -0.7, 1.35 } do
		for side = -1, 1, 2 do
			k:post(`Leg{side}{z}`, 1.2, 1.1, V(side * 1.1, 0.6, z), HIDE)
			k:post(`Hoof{side}{z}`, 0.3, 1.2, V(side * 1.1, 0.15, z), BLUE_LIGHT)
		end
	end
	return k:finish({ idle = "sway" })
end
