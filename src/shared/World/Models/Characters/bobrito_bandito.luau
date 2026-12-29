--!strict
-- Bobrito Bandito: a gangster beaver in a brown trench coat over a black-and-white striped suit, with a fedora and
-- gold-rimmed sunglasses. He carries a violin case instead of the meme's gun.

local Kit = require("../Kit")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local COAT = "#94572B"
local COAT_DARK = "#6E3E1C"
local FUR = "#7A4A2A"
local MUZZLE = "#C99A6B"
local BLACK = "#1D1E26"

return function(): Model
	local k = Kit.new("Bobrito Bandito", 6.2, 3.2)
	k:blob("Coat", V(2.6, 3.2, 2.1), V(0, 2.4, 0.05), COAT)
	k:blob("Suit", V(1.7, 2.7, 1.0), V(0, 2.4, -0.64), "#F4F4F4")
	for i = -2, 2 do
		local d = math.sqrt(1 - (i * 0.3 / 0.85) ^ 2)
		k:box(`Stripe{i}`, V(0.13, 2.3 * d, 0.14), V(i * 0.3, 2.4, -0.62 - 0.46 * d), BLACK)
	end
	k:box("Tie", V(0.3, 1.1, 0.1), V(0, 2.75, -1.17), "#C22F36")
	k:box("TieKnot", V(0.36, 0.26, 0.16), V(0, 3.35, -1.08), "#A3222A")
	for side = -1, 1, 2 do
		k:box(
			`Lapel{side}`,
			V(0.5, 1.9, 0.18),
			V(side * 0.82, 2.75, -0.86),
			COAT_DARK,
			nil,
			V(0, side * 24, side * -10)
		)
		-- arms
		local shoulder, elbow, hand =
			V(side * 1.1, 3.35, 0), V(side * 1.65, 2.6, -0.1), V(side * 1.75, 1.95, -0.45)
		k:limb(`UpperArm{side}`, shoulder, elbow, 0.68, COAT)
		k:limb(`Forearm{side}`, elbow, hand, 0.6, COAT)
		k:blob(`Elbow{side}`, V(0.7, 0.7, 0.7), elbow, COAT)
		k:blob(`Hand{side}`, V(0.55, 0.5, 0.55), hand + V(0, -0.2, -0.05), FUR)
		-- legs and shoes
		k:post(`Leg{side}`, 0.8, 0.8, V(side * 0.6, 0.75, 0), BLACK)
		k:blob(`Shoe{side}`, V(0.85, 0.55, 1.45), V(side * 0.62, 0.27, -0.3), BLACK)
		-- head: ears and gold-rimmed sunglasses (the lenses are the eyes)
		k:blob(`Ear{side}`, V(0.6, 0.6, 0.32), V(side * 0.92, 5.1, 0.05), FUR)
		k:blob(`EarIn{side}`, V(0.34, 0.34, 0.2), V(side * 0.94, 5.1, -0.08), MUZZLE)
		k:blob(`Rim{side}`, V(0.82, 0.62, 0.22), V(side * 0.43, 4.72, -0.88), "#F2C230", nil, DETAIL)
		k:blob(
			`EyeLens{side}`,
			V(0.68, 0.49, 0.22),
			V(side * 0.43, 4.72, -0.94),
			"#23242E",
			nil,
			{ role = "eye" }
		)
		k:blob(
			`PupilGlint{side}`,
			V(0.22, 0.1, 0.08),
			V(side * 0.43 - 0.1, 4.82, -1.05),
			"#7F8AA8",
			nil,
			{ role = "pupil" }
		)
		k:box(`Tooth{side}`, V(0.25, 0.46, 0.12), V(side * 0.135, 3.72, -1.12), "#FFF6DC", DETAIL)
	end
	k:blob("Head", V(2.1, 1.9, 1.9), V(0, 4.5, 0), FUR)
	k:blob("Muzzle", V(1.35, 0.85, 0.9), V(0, 4.12, -0.82), MUZZLE)
	k:blob("Nose", V(0.46, 0.32, 0.32), V(0, 4.4, -1.2), "#2A1A14", nil, DETAIL)
	k:box("GlassesBridge", V(0.24, 0.1, 0.1), V(0, 4.76, -1.0), "#F2C230", DETAIL)
	-- fedora
	k:post("HatBrim", 0.16, 2.9, V(0, 5.3, -0.05), BLACK, V(-4, 0, 0))
	k:post("HatBand", 0.28, 1.95, V(0, 5.48, 0), "#F4F4F4", nil, DETAIL)
	k:blob("HatCrown", V(1.95, 1.5, 1.95), V(0, 5.75, 0), BLACK)
	-- flat beaver tail
	k:blob("Tail", V(1.35, 0.35, 2.3), V(0, 0.95, 1.7), "#55331C", V(18, 0, 0))
	for i = 0, 2 do
		k:box(
			`TailLine{i}`,
			V(1.0, 0.06, 0.08),
			V(0, 0.98 - i * 0.16 + 0.32, 1.2 + i * 0.5),
			"#3D2412",
			DETAIL
		)
	end
	-- violin case
	k:blob("Case", V(0.45, 1.15, 1.15), V(1.95, 1.15, -0.5), "#2B2430")
	k:blob("CaseTop", V(0.42, 0.9, 0.9), V(1.95, 1.15, -1.25), "#2B2430")
	k:blob("CaseEnd", V(0.38, 0.5, 1.2), V(1.95, 1.15, 0.45), "#2B2430")
	k:box("CaseClasp", V(0.5, 0.18, 0.3), V(1.95, 1.62, -0.5), "#F2C230", DETAIL)

	return k:finish({ idle = "sway" })
end
