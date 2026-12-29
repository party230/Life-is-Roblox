--!strict
-- La Vaca Saturno Saturnita: a cow whose body is the planet Saturn, rings and all, on two human feet.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local PLANET = "#E9C37E"
local WHITE = "#F8F7F2"
local BLACK = "#26252B"
local PINK = "#F2A3AE"
local SKIN = "#E9B48C"

return function(): Model
	local k = Kit.new("La Vaca Saturno Saturnita", 6, 4)
	k:blob("Planet", V(3.4, 3.3, 3.4), V(0, 3.0, 0.2), PLANET)
	for i, y in { 0.62, -0.75 } do
		local d = 3.4 * math.sqrt(1 - (y / 1.65) ^ 2)
		k:blob(`Band{i}`, V(d + 0.08, 0.5, d + 0.08), V(0, 3.0 + y * 0.96, 0.2), "#CF9B50")
	end
	-- rings: a gap, then two flat bands, tilted
	local ring = CFrame.new(0, 3.0, 0.2) * CFrame.Angles(math.rad(-10), 0, math.rad(12))
	Shapes.disc(k, "RingInner", ring, 2.1, 2.5, 18, "#F6E2B8")
	Shapes.disc(k, "RingOuter", ring, 2.62, 3.1, 18, "#D9A45C")
	-- cow spots
	for i, s in
		{
			V(-0.95, 3.95, -0.7),
			V(1.05, 3.75, -0.85),
			V(1.35, 2.1, -0.35),
			V(-1.2, 1.95, -0.5),
			V(0.3, 4.4, 0.9),
		} :: { Vector3 }
	do
		local dir = (s - V(0, 3.0, 0.2)).Unit
		k:part(
			`Spot{i}`,
			V(1.05, 0.85, 0.3),
			CFrame.fromMatrix(
				V(0, 3.0, 0.2) + dir * 1.62,
				V(dir.Z, 0, -dir.X).Unit,
				V(dir.Z, 0, -dir.X).Unit:Cross(dir) * -1
			),
			BLACK,
			{ shape = "ellipsoid" }
		)
	end
	-- cow head
	k:blob("Head", V(1.85, 1.7, 1.7), V(0, 4.85, -1.3), WHITE)
	k:blob("Patch", V(0.95, 1.1, 0.7), V(0.45, 5.05, -1.85), BLACK)
	k:blob("Muzzle", V(1.45, 0.95, 1.0), V(0, 4.4, -2.05), PINK)
	for side = -1, 1, 2 do
		k:blob(`Nostril{side}`, V(0.2, 0.24, 0.12), V(side * 0.34, 4.55, -2.5), "#A8505F", nil, DETAIL)
		k:blob(
			`Ear{side}`,
			V(1.0, 0.5, 0.3),
			V(side * 1.2, 5.1, -1.15),
			if side == 1 then BLACK else WHITE,
			V(0, 0, side * -14)
		)
		k:blob(`EarIn{side}`, V(0.65, 0.28, 0.2), V(side * 1.22, 5.08, -1.25), PINK, V(0, 0, side * -14))
		Shapes.horn(k, `Horn{side}`, V(side * 0.55, 5.55, -1.2), V(side * 0.95, 6.25, -1.3), 0.36, "#F1E3C6")
		-- legs
		k:limb(`Leg{side}`, V(side * 0.7, 1.7, 0.1), V(side * 0.75, 0.3, 0.05), 0.62, SKIN)
		k:blob(`Knee{side}`, V(0.7, 0.55, 0.7), V(side * 0.73, 1.0, 0.02), SKIN)
		k:within(CFrame.new(side * 0.78, 0, 0), 1.2, function()
			Shapes.foot(k, `Foot{side}`, V(0, 0, 0), SKIN)
		end)
	end
	Shapes.smile(k, 4.2, -2.53, 0.7, "#A8505F")
	k:eyes(5.2, 0.42, -2.12, 0.5)
	-- bell and udder
	k:post("Bell", 0.45, 0.5, V(0, 3.75, -1.75), "#F2C230", nil, DETAIL)
	k:blob("Udder", V(1.0, 0.6, 0.9), V(0, 1.35, 0.1), PINK)
	k:limb("Tail", V(0, 3.3, 1.8), V(0.3, 2.2, 2.5), 0.16, WHITE)
	k:blob("TailTuft", V(0.36, 0.65, 0.36), V(0.33, 1.95, 2.58), BLACK)

	return k:finish({ idle = "sway" })
end
