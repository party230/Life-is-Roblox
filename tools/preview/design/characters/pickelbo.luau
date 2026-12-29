--!strict
-- Pickelbo (Water, "Brine Tsunami"): a flexing pickle with huge elbows, standing in its own jar of brine with
-- the lid as a hat. DESIGN PROPOSAL (see toastronaut.luau).

local Kit = require("../../../../src/shared/World/Models/Kit")

local PICKLE = "#5FA83A"
local PICKLE_LIGHT = "#86CC55"
local PICKLE_DARK = "#427A27"
local BRINE = "#35B8D6"
local LID = "#E8B23A"

return function(): Model
	local k = Kit.new("Pickelbo", 6.4, 3)
	local V = Vector3.new

	k:blob("Pickle", V(2.3, 4.9, 2.15), V(0, 3.5, 0), PICKLE)
	-- bumps
	for i, p in
		{
			V(-0.75, 5.0, -0.55),
			V(0.62, 5.25, -0.45),
			V(1.0, 4.35, -0.35),
			V(-1.05, 4.0, -0.2),
			V(0.95, 4.7, 0.45),
			V(-0.8, 4.7, 0.6),
			V(0.2, 5.3, 0.6),
			V(0.35, 3.2, -1.02),
			V(-0.45, 3.1, -0.98),
			V(0.3, 4.2, 1.0),
			V(-0.4, 3.5, 1.02),
		}
	do
		k:blob(`Bump{i}`, V(0.42, 0.42, 0.42), p, if i % 2 == 0 then PICKLE_LIGHT else PICKLE_DARK)
	end

	-- jar of brine
	k:post("Brine", 1.55, 2.72, V(0, 1.45, 0), BRINE, nil, {
		material = Enum.Material.Glass,
		transparency = 0.35,
	})
	k:post("Jar", 2.1, 2.95, V(0, 1.65, 0), "#DFF6FF", nil, {
		material = Enum.Material.Glass,
		transparency = 0.7,
	})
	k:post("JarRim", 0.24, 3.05, V(0, 2.72, 0), "#EAF9FF")
	k:post("JarBase", 0.2, 3.0, V(0, 0.62, 0), "#EAF9FF")
	k:box("Label", V(1.5, 0.95, 0.1), V(0, 1.6, -1.46), "#FFF8EC")
	k:blob("LabelPickle", V(0.9, 0.42, 0.1), V(0, 1.6, -1.52), PICKLE, V(0, 0, 24))

	-- lid hat
	k:post("Lid", 0.46, 1.9, V(0.12, 5.95, 0), LID, V(0, 0, -10))
	k:post("LidTop", 0.1, 1.5, V(0.17, 6.2, 0), "#FFD23F", V(0, 0, -10))

	-- face
	k:eyes(4.55, 0.42, -0.95, 0.62)
	for side = -1, 1, 2 do
		k:box(
			`Brow{side}`,
			V(0.62, 0.15, 0.12),
			V(side * 0.42, 4.98, -1.02),
			"#24480F",
			{ role = "detail" },
			V(0, 0, side * 16)
		)
	end
	k:box("Mouth", V(0.75, 0.13, 0.08), V(0.08, 3.86, -1.08), "#1D3A0C", { role = "detail" }, V(0, 0, 8))
	k:box("Tooth", V(0.2, 0.18, 0.08), V(0.2, 3.77, -1.1), "#FFFFFF", { role = "detail" })

	-- flexing arms: the elbows are the joke
	for side = -1, 1, 2 do
		local shoulder = V(side * 0.95, 3.75, 0)
		local elbow = V(side * 2.05, 3.05, -0.1)
		local fist = V(side * 2.25, 4.45, -0.45)
		k:limb(`Upper{side}`, shoulder, elbow, 0.5, PICKLE)
		k:blob(`Elbow{side}`, V(0.92, 0.92, 0.92), elbow, PICKLE_LIGHT)
		k:limb(`Fore{side}`, elbow, fist, 0.56, PICKLE)
		k:blob(`Fist{side}`, V(0.86, 0.8, 0.86), fist, PICKLE_DARK)
		k:post(`Leg{side}`, 0.5, 0.55, V(side * 0.7, 0.4, 0), PICKLE_DARK)
		k:box(`Foot{side}`, V(0.8, 0.34, 1.15), V(side * 0.72, 0.17, -0.25), "#2F5C1A")
	end
	return k:finish({ idle = "sway" })
end
