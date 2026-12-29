--!strict
-- Chicleteira Bicicleteira: a red bubblegum machine with a glass dome full of gumballs, riding a black bicycle. Black
-- eyebrows, a yellow gumball nose and a cheeky grin.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local RED = "#DC3230"
local RED_DARK = "#A82222"
local BLACK = "#1F2027"
local METAL = "#C3CBD3"
local GUM = { "#F2433F", "#FFC72E", "#3FA9F5", "#5CC24A", "#F26FB0", "#F58A2C", "#8E5BD0" }

return function(): Model
	local k = Kit.new("Chicleteira Bicicleteira", 6.6, 3)
	k:post("Base", 1.25, 1.9, V(0, 3.0, 0.1), RED)
	k:post("BaseFoot", 0.3, 2.3, V(0, 2.35, 0.1), RED_DARK)
	k:post("Collar", 0.3, 2.35, V(0, 3.75, 0.1), RED_DARK)
	-- coin slot and flap
	k:box("Plate", V(0.95, 0.8, 0.12), V(0, 3.05, -0.85), METAL, DETAIL)
	k:rod("Knob", 0.24, 0.42, V(0, 3.18, -0.98), "#8D98A5", DETAIL)
	k:box("KnobBar", V(0.4, 0.12, 0.1), V(0, 3.18, -1.12), "#5E6876", DETAIL, V(0, 0, 25))
	k:box("Flap", V(0.5, 0.24, 0.14), V(0, 2.78, -0.94), "#5E6876", DETAIL)
	-- dome with gumballs near the glass
	k:blob("Filling", V(2.3, 2.2, 2.3), V(0, 4.85, 0.1), "#F7C9D9")
	for i = 1, 26 do
		local y = 1 - 2 * (i - 0.5) / 26
		local ring = math.sqrt(1 - y * y)
		local a = i * 2.39996
		k:blob(
			`Gum{i}`,
			V(0.58, 0.58, 0.58),
			V(math.cos(a) * ring * 1.08, 4.85 + y * 1.0, 0.1 + math.sin(a) * ring * 1.08),
			GUM[i % #GUM + 1]
		)
	end
	k:blob("Glass", V(2.95, 2.8, 2.95), V(0, 4.85, 0.1), "#DDF3FF", nil, { transparency = 0.75 })
	k:post("Lid", 0.35, 1.5, V(0, 6.2, 0.1), RED)
	k:blob("LidTop", V(1.3, 0.55, 1.3), V(0, 6.38, 0.1), RED_DARK)
	k:blob("LidKnob", V(0.4, 0.4, 0.4), V(0, 6.68, 0.1), METAL)
	-- face
	k:eyes(5.2, 0.48, -1.32, 0.72)
	Shapes.brows(k, 5.75, 0.5, -1.36, 0.72, 18, BLACK)
	k:blob("Nose", V(0.5, 0.5, 0.5), V(0, 4.82, -1.5), "#FFC72E", nil, DETAIL)
	k:blob("Grin", V(1.25, 0.46, 0.24), V(0, 4.3, -1.3), "#5A1420", nil, DETAIL)
	for i = -2, 2 do
		k:box(
			`Tooth{i}`,
			V(0.2, 0.17, 0.08),
			V(i * 0.21, 4.4 - math.abs(i) * 0.012, -1.42 + math.abs(i) * 0.02),
			"#FFFFFF",
			DETAIL
		)
	end
	-- bicycle: wheels turn about the axle
	for i, z in { -1.75, 1.75 } do
		local at = V(0, 0.95, z)
		local hub = k:part(`WheelHub{i}`, V(0.4, 0.26, 0.26), CFrame.new(at), METAL, { shape = "cylinder" })
		k:spinner(hub, 0.7)
		for _, p in
			Shapes.ring(
				k,
				`Tyre{i}`,
				CFrame.new(at) * CFrame.Angles(0, math.rad(90), 0),
				0.82,
				0.24,
				12,
				BLACK
			)
		do
			k:weldTo(p, hub)
		end
		for s = 0, 2 do
			k:weldTo(k:box(`Spoke{i}{s}`, V(0.06, 1.6, 0.06), at, METAL, nil, V(s * 60, 0, 0)), hub)
		end
	end
	local crank, seat, head = V(0, 0.95, 0.1), V(0, 2.1, 0.55), V(0, 2.2, -1.25)
	k:limb("SeatTube", crank, seat, 0.16, BLACK)
	k:limb("DownTube", crank, head, 0.18, BLACK)
	k:limb("TopTube", V(0, 1.85, 0.45), head, 0.16, BLACK)
	k:limb("ChainStay", crank, V(0, 0.95, 1.75), 0.14, BLACK)
	k:limb("SeatStay", V(0, 1.85, 0.45), V(0, 0.95, 1.75), 0.14, BLACK)
	k:limb("Fork", head + V(0, 0.55, 0.12), V(0, 0.95, -1.75), 0.16, BLACK)
	k:limb("Bars", V(-1.15, 2.85, -1.2), V(1.15, 2.85, -1.2), 0.16, METAL)
	for side = -1, 1, 2 do
		k:limb(`Grip{side}`, V(side * 0.85, 2.85, -1.2), V(side * 1.35, 2.85, -1.15), 0.24, RED_DARK)
		-- arms to the bars, legs to the pedals
		local elbow = V(side * 1.65, 3.05, -0.35)
		k:limb(`ArmTop{side}`, V(side * 0.95, 3.45, 0), elbow, 0.34, RED)
		k:blob(`Elbow{side}`, V(0.38, 0.38, 0.38), elbow, RED)
		k:limb(`ArmLow{side}`, elbow, V(side * 1.15, 2.88, -1.15), 0.32, RED)
		k:blob(`Glove{side}`, V(0.5, 0.46, 0.5), V(side * 1.13, 2.9, -1.18), "#FFFFFF")
		local pedal = V(side * 0.5, 0.95 - side * 0.38, 0.1)
		local knee = V(side * 0.95, 1.85 - side * 0.16, -0.75)
		k:limb(`Thigh{side}`, V(side * 0.6, 2.35, 0.2), knee, 0.42, RED)
		k:blob(`Knee{side}`, V(0.46, 0.46, 0.46), knee, RED)
		k:limb(`Shin{side}`, knee, pedal + V(side * 0.15, 0.2, 0.1), 0.38, RED)
		k:within(CFrame.new(pedal + V(side * 0.15, 0.0, 0.05)), 0.7, function()
			Shapes.sneaker(k, `Shoe{side}`, V(0, 0, 0), BLACK, "#FFFFFF")
		end)
	end

	return k:finish({ idle = "bob" })
end
