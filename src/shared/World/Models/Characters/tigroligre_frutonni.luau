--!strict
-- Tigroligre Frutonni: a tiger whose middle is a thick slice of pink grapefruit, with more slices on its tail and paws.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local FUR = "#F28A25"
local BLACK = "#2A1C1A"

return function(): Model
	local k = Kit.new("Tigroligre Frutonni", 5, 3.4)
	Shapes.citrus(k, "Slice", CFrame.new(0, 2.6, 0.3), 3.1, 1.75)
	k:blob("Chest", V(1.7, 1.8, 1.4), V(0, 2.75, -1.15), FUR)
	k:blob("Rump", V(1.6, 1.6, 1.3), V(0, 2.55, 1.65), FUR)
	Shapes.tigerHead(k, V(0, 3.7, -1.75), 1)
	for side = -1, 1, 2 do
		for i, z in { -1.05, 1.6 } do
			k:post(`Leg{side}{i}`, 1.7, 0.75, V(side * 0.7, 1.1, z), FUR)
			for s = 0, 1 do
				k:box(
					`LegStripe{side}{i}{s}`,
					V(0.5, 0.14, 0.6),
					V(side * 0.86, 1.5 - s * 0.42, z),
					BLACK,
					DETAIL
				)
			end
			k:blob(`Paw{side}{i}`, V(0.95, 0.55, 1.15), V(side * 0.72, 0.27, z - 0.18), "#FFF4E2")
		end
		-- a slice on each front paw
		Shapes.citrus(
			k,
			`PawSlice{side}`,
			CFrame.new(side * 0.74, 0.62, -1.4) * CFrame.Angles(0, 0, math.rad(78)),
			0.66,
			0.12
		)
	end
	local bend = V(0, 3.4, 2.75)
	k:limb("Tail", V(0, 2.9, 2.0), bend, 0.4, FUR)
	k:limb("TailTop", bend, V(0, 4.4, 2.9), 0.36, FUR)
	k:blob("TailBend", V(0.42, 0.42, 0.42), bend, BLACK)
	Shapes.citrus(k, "TailSlice", CFrame.new(0, 4.85, 2.9), 1.15, 0.3)

	return k:finish({ idle = "bob" })
end
