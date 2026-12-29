--!strict
-- Shapes that several brainrots share: feet, melons, coconuts, pointed ears, smiles, whole sharks and planes for the
-- groups. Same coordinates as Kit: feet at y = 0, front is -Z.

local Kit = require("./Kit")

type K = Kit.Kit

local V = Vector3.new
local rad = math.rad

local Shapes = {}

local DETAIL: Kit.PartOpts = { role = "detail" }

-- Trainer standing at ground point `at`. No brand marks (LEGAL_REVIEW).
function Shapes.sneaker(k: K, name: string, at: Vector3, color: string, sole: string?)
	k:box(name, V(0.95, 0.55, 0.95), at + V(0, 0.44, 0.06), color)
	k:blob(`{name}Toe`, V(0.98, 0.68, 1.15), at + V(0, 0.36, -0.52), color)
	k:box(`{name}Sole`, V(0.94, 0.17, 1.4), at + V(0, 0.085, -0.25), sole or "#FFFFFF")
	k:box(`{name}Laces`, V(0.42, 0.08, 0.48), at + V(0, 0.72, -0.32), "#FFFFFF", DETAIL, V(-22, 0, 0))
end

-- Bare human foot with toes.
function Shapes.foot(k: K, name: string, at: Vector3, color: string)
	k:blob(name, V(0.85, 0.55, 1.5), at + V(0, 0.27, -0.3), color)
	for t = -1, 1 do
		k:blob(`{name}Toe{t}`, V(0.26, 0.24, 0.3), at + V(t * 0.24, 0.16, -1.02), color, nil, DETAIL)
	end
end

-- Tall boot: `height` is the top of the shaft.
function Shapes.boot(k: K, name: string, at: Vector3, color: string, height: number, sole: string?)
	k:post(name, height - 0.3, 0.85, at + V(0, (height + 0.3) / 2, 0), color)
	k:blob(`{name}Toe`, V(0.92, 0.72, 1.35), at + V(0, 0.38, -0.4), color)
	k:post(`{name}Cuff`, 0.2, 0.98, at + V(0, height - 0.1, 0), color)
	k:box(`{name}Sole`, V(0.84, 0.14, 1.25), at + V(0, 0.07, -0.33), sole or "#1B1B20")
end

-- Three-toed bird foot.
function Shapes.birdFoot(k: K, name: string, at: Vector3, color: string)
	for t = -1, 1 do
		k:limb(`{name}Toe{t}`, at + V(0, 0.16, 0.1), at + V(t * 0.36, 0.12, -0.62), 0.24, color)
	end
	k:blob(`{name}Heel`, V(0.36, 0.28, 0.42), at + V(0, 0.15, 0.1), color)
end

-- Webbed foot (penguins, geese) on a leg that reaches up to `top`.
function Shapes.webFoot(k: K, name: string, at: Vector3, color: string, top: number)
	k:post(`{name}Leg`, top - 0.15, 0.5, at + V(0, (top + 0.15) / 2, 0.05), color)
	k:blob(name, V(0.95, 0.36, 1.2), at + V(0, 0.18, -0.3), color)
	for t = -1, 1 do
		k:blob(`{name}Toe{t}`, V(0.34, 0.28, 0.4), at + V(t * 0.3, 0.14, -0.85), color)
	end
end

-- Upright triangle (cat ears, fins, spikes): `w` wide at the base, `h` tall, `depth` thick. `rot` in degrees.
function Shapes.triangle(
	k: K,
	name: string,
	w: number,
	h: number,
	depth: number,
	pos: Vector3,
	color: string,
	rot: Vector3?,
	opts: Kit.PartOpts?
)
	local r = rot or Vector3.zero
	local base = CFrame.new(pos) * CFrame.Angles(rad(r.X), rad(r.Y), rad(r.Z))
	local o: Kit.PartOpts = table.clone(opts or {})
	o.shape = "wedge"
	for _, side in { -1, 1 } do
		k:part(
			`{name}{side}`,
			V(depth, h, w / 2),
			base * CFrame.new(side * w / 4, 0, 0) * CFrame.Angles(0, rad(-90 * side), 0),
			color,
			o
		)
	end
end

-- Ring of straight pieces in the XY plane of `cf` (wheels, planet rings, the pin of a grenade).
function Shapes.ring(
	k: K,
	name: string,
	cf: CFrame,
	radius: number,
	thickness: number,
	pieces: number,
	color: string,
	opts: Kit.PartOpts?
): { BasePart }
	local made = {}
	local o: Kit.PartOpts = table.clone(opts or {})
	o.shape = "cylinder"
	local length = 2 * radius * math.tan(math.pi / pieces) + thickness * 0.35
	for i = 1, pieces do
		local a = CFrame.Angles(0, 0, i * 2 * math.pi / pieces)
		table.insert(
			made,
			k:part(`{name}{i}`, V(length, thickness, thickness), cf * a * CFrame.new(0, radius, 0), color, o)
		)
	end
	return made
end

-- Pointed horn, tusk or claw from its base to its tip.
function Shapes.horn(k: K, name: string, from: Vector3, to: Vector3, diameter: number, color: string)
	local dir = (to - from).Unit
	local ref = if math.abs(dir.Y) < 0.95 then Vector3.yAxis else Vector3.xAxis
	local side = (ref - dir * ref:Dot(dir)).Unit
	-- an ellipsoid that starts a little inside the body, so only its pointed end shows
	local length = (to - from).Magnitude
	k:part(
		name,
		V(length * 1.4, diameter, diameter),
		CFrame.fromMatrix(from + dir * length * 0.3, dir, side, dir:Cross(side)),
		color,
		{ shape = "ellipsoid" }
	)
end

-- Flat ring (planet rings) around `cf`'s Y axis, from radius `inner` to `outer`.
function Shapes.disc(
	k: K,
	name: string,
	cf: CFrame,
	inner: number,
	outer: number,
	pieces: number,
	color: string
)
	local width = 2 * outer * math.tan(math.pi / pieces)
	for i = 1, pieces do
		k:part(
			`{name}{i}`,
			V(width, 0.12, outer - inner),
			cf * CFrame.Angles(0, i * 2 * math.pi / pieces, 0) * CFrame.new(0, 0, (inner + outer) / 2),
			color
		)
	end
end

-- Smile (or frown when `down`) on the front.
function Shapes.smile(k: K, y: number, z: number, w: number, color: string, down: boolean?)
	local s = if down then -1 else 1
	k:box("Mouth", V(w * 0.62, 0.1, 0.12), V(0, y, z), color, DETAIL)
	for _, side in { -1, 1 } do
		k:box(
			`MouthEnd{side}`,
			V(w * 0.3, 0.1, 0.12),
			V(side * w * 0.42, y + s * w * 0.07, z + 0.03),
			color,
			DETAIL,
			V(0, 0, side * s * 35)
		)
	end
end

-- Eyebrows. `tilt` > 0 looks angry, < 0 worried.
function Shapes.brows(k: K, y: number, spacing: number, z: number, w: number, tilt: number, color: string)
	for _, side in { -1, 1 } do
		k:box(`Brow{side}`, V(w, 0.15, 0.16), V(side * spacing, y, z), color, DETAIL, V(0, 0, side * tilt))
	end
end

-- Row of small teeth pointing down (or up) along x at the front.
function Shapes.teeth(k: K, y: number, z: number, w: number, count: number, up: boolean?)
	for i = 1, count do
		local x = (i - (count + 1) / 2) * w / count
		k:wedge(
			`Tooth{i}`,
			V(w / count * 0.7, 0.2, 0.12),
			V(x, y, z),
			"#FFFFFF",
			V(if up then 0 else 180, 0, 0),
			DETAIL
		)
	end
end

local function along(axis: string, a: number, round: number): Vector3
	return if axis == "x"
		then V(a, round, round)
		elseif axis == "y" then V(round, a, round)
		else V(round, round, a)
end

-- Rings around an ellipsoid of the given diameter and length (zebra stripes, belts). `at` holds offsets along the axis.
function Shapes.bands(
	k: K,
	name: string,
	diameter: number,
	length: number,
	pos: Vector3,
	axis: "x" | "y" | "z",
	at: { number },
	width: number,
	color: string,
	opts: Kit.PartOpts?
)
	for i, offset in at do
		local d = diameter * math.sqrt(math.max(1 - (2 * offset / length) ^ 2, 0.01)) * 1.02 + 0.03
		local o: Kit.PartOpts = table.clone(opts or {})
		if axis == "x" then
			o.shape = "cylinder"
			k:part(`{name}{i}`, V(width, d, d), CFrame.new(pos + V(offset, 0, 0)), color, o)
		elseif axis == "y" then
			k:post(`{name}{i}`, width, d, pos + V(0, offset, 0), color, nil, o)
		else
			k:rod(`{name}{i}`, width, d, pos + V(0, 0, offset), color, o)
		end
	end
end

-- Watermelon: green with dark stripes from end to end.
function Shapes.melon(
	k: K,
	name: string,
	diameter: number,
	length: number,
	pos: Vector3,
	axis: "x" | "y" | "z",
	rind: string?,
	stripe: string?
)
	k:blob(name, along(axis, length, diameter), pos, rind or "#6CC24A")
	for i = 0, 3 do
		local turn = i * 45 + 22.5
		local size = if axis == "z"
			then V(1.0, diameter * 1.03, length * 1.015)
			elseif axis == "y" then V(1.0, length * 1.015, diameter * 1.03)
			else V(length * 1.015, 1.0, diameter * 1.03)
		local rot = if axis == "z" then V(0, 0, turn) elseif axis == "y" then V(0, turn, 0) else V(turn, 0, 0)
		k:blob(`{name}Stripe{i}`, size, pos, stripe or "#1F6B33", rot)
	end
end

-- Coconut husk: brown ball with fibres.
function Shapes.coconut(k: K, name: string, size: Vector3, pos: Vector3)
	k:blob(name, size, pos, "#7A4B27", nil, { material = Enum.Material.Wood })
	for i = 1, 14 do
		-- spread over the ball (golden angle)
		local y = 1 - 2 * (i - 0.5) / 14
		local ring = math.sqrt(1 - y * y)
		local a = i * 2.39996
		local dir = V(math.cos(a) * ring, y, math.sin(a) * ring)
		local surface = pos + V(dir.X * size.X, dir.Y * size.Y, dir.Z * size.Z) / 2
		k:limb(
			`{name}Fibre{i}`,
			surface - dir * 0.06,
			surface + dir * 0.1 + V(0.12, -0.18, 0),
			0.09,
			"#A8743F",
			DETAIL
		)
	end
end

-- Pineapple skin: golden ellipsoid with rows of eyes and a crown of leaves on top.
function Shapes.pineapple(k: K, name: string, diameter: number, height: number, pos: Vector3, crown: boolean?)
	k:blob(name, V(diameter, height, diameter), pos, "#F0A92B")
	for row = -2, 2 do
		local y = row * height * 0.17
		local r = diameter / 2 * math.sqrt(1 - (2 * y / height) ^ 2)
		for i = 0, 7 do
			local a = (i + (row % 2) * 0.5) * math.pi / 4
			k:part(
				`{name}Eye{row}{i}`,
				V(0.34, 0.34, 0.16),
				CFrame.new(pos + V(math.sin(a) * r, y, math.cos(a) * r))
					* CFrame.Angles(0, a, 0)
					* CFrame.Angles(0, 0, rad(45)),
				"#C97A1C",
				DETAIL
			)
		end
	end
	if crown then
		Shapes.crown(k, name, pos + V(0, height / 2, 0), 1)
	end
end

-- Spiky green leaves growing up from `at` (pineapple tops).
function Shapes.crown(k: K, name: string, at: Vector3, size: number)
	for i = 0, 5 do
		local a = i * math.pi / 3
		k:blob(
			`{name}Leaf{i}`,
			V(0.42, 1.5, 0.2) * size,
			at + V(math.sin(a) * 0.42, 0.5, math.cos(a) * 0.42) * size,
			if i % 2 == 0 then "#3F9B3A" else "#5BBE48",
			V(math.cos(a) * 28, 0, -math.sin(a) * 28)
		)
	end
	k:blob(`{name}LeafTop`, V(0.45, 1.7, 0.3) * size, at + V(0, 0.7, 0) * size, "#4FB044")
end

-- Fridge: white box with two doors, handles and a cold trim. `size` includes the doors; front is -Z.
function Shapes.fridge(k: K, name: string, size: Vector3, pos: Vector3, color: string)
	k:box(name, size, pos, color)
	local z = pos.Z - size.Z / 2
	local split = pos.Y + size.Y * 0.17
	k:box(`{name}Seam`, V(size.X * 0.98, 0.09, 0.1), V(pos.X, split, z), "#7E93A3", DETAIL)
	k:box(`{name}Frame`, V(size.X * 0.9, size.Y * 0.9, 0.08), pos + V(0, 0, -size.Z / 2), color)
	for i, dy in { 0.28, -0.12 } do
		k:post(
			`{name}Handle{i}`,
			size.Y * 0.2,
			0.14,
			V(pos.X + size.X * 0.34, pos.Y + size.Y * dy, z - 0.14),
			"#8FA0AC",
			nil,
			DETAIL
		)
	end
end

-- Four-bladed propeller facing -Z (or any propeller hub turned by the caller's frame).
function Shapes.propeller(k: K, name: string, at: Vector3, diameter: number, color: string, rps: number)
	local hub =
		k:part(`{name}Hub`, V(0.34, 0.42, 0.42), CFrame.new(at) * CFrame.Angles(0, rad(90), 0), "#2A2C31", {
			shape = "cylinder",
		})
	k:spinner(hub, rps)
	for i, size in { V(0.16, diameter, 0.08), V(diameter, 0.16, 0.08) } :: { Vector3 } do
		k:weldTo(k:box(`{name}Blade{i}`, size, at + V(0, 0, -0.08), color), hub)
	end
end

-- Elephant head, trunk and ears around `at` (head centre).
function Shapes.elephantHead(k: K, at: Vector3, scale: number, skin: string, earIn: string)
	k:within(CFrame.new(at), scale, function()
		k:blob("Head", V(2.2, 2.05, 2.0), V(0, 0, 0), skin)
		for side = -1, 1, 2 do
			k:blob(
				`Ear{side}`,
				V(2.1, 2.3, 0.36),
				V(side * 1.6, 0.15, 0.25),
				skin,
				V(0, side * -18, side * -8)
			)
			k:blob(
				`EarIn{side}`,
				V(1.5, 1.7, 0.3),
				V(side * 1.6, 0.12, 0.17),
				earIn,
				V(0, side * -18, side * -8)
			)
			Shapes.horn(
				k,
				`Tusk{side}`,
				V(side * 0.52, -0.6, -0.85),
				V(side * 0.74, -0.95, -1.85),
				0.36,
				"#FFF8E6"
			)
		end
		local trunk =
			{ V(0, -0.2, -0.75), V(0, -0.6, -1.4), V(0, -1.3, -1.7), V(0, -1.95, -1.75), V(0, -2.3, -2.15) }
		for i = 1, #trunk - 1 do
			local d = 0.86 - i * 0.1
			k:limb(`Trunk{i}`, trunk[i], trunk[i + 1], d, skin)
			k:blob(`TrunkJoint{i}`, V(d, d, d), trunk[i + 1], skin)
		end
		k:eyes(0.32, 0.55, -0.86, 0.52)
	end)
end

-- Horse or zebra neck and head growing from `at` (base of the neck).
function Shapes.horseHead(
	k: K,
	at: Vector3,
	scale: number,
	skin: string,
	muzzle: string,
	mane: string,
	stripe: string?
)
	k:within(CFrame.new(at), scale, function()
		local from, to = V(0, -0.4, 0.5), V(0, 1.75, -0.45)
		k:limb("NeckLow", from, to, 1.15, skin)
		k:blob("Head", V(1.3, 1.35, 1.5), V(0, 2.05, -0.7), skin)
		k:blob("Muzzle", V(1.0, 0.95, 1.6), V(0, 1.72, -1.6), skin, V(-14, 0, 0))
		k:blob("MuzzleTip", V(1.02, 0.92, 0.95), V(0, 1.55, -2.1), muzzle)
		for side = -1, 1, 2 do
			k:blob(`Nostril{side}`, V(0.16, 0.2, 0.12), V(side * 0.26, 1.68, -2.52), "#231C20", nil, DETAIL)
			Shapes.triangle(
				k,
				`Ear{side}`,
				0.42,
				0.75,
				0.22,
				V(side * 0.42, 2.95, -0.45),
				skin,
				V(0, 0, side * -14)
			)
		end
		Shapes.smile(k, 1.35, -2.5, 0.55, "#231C20")
		for i = 0, 5 do
			local t = i / 5
			local spot = from + (to - from) * (0.1 + t * 1.05) + V(0, 0.32, 0.45 - t * 0.1)
			k:blob(`Mane{i}`, V(0.34, 0.75, 0.75), spot, mane)
		end
		k:blob("Forelock", V(0.42, 0.75, 0.5), V(0, 2.75, -0.95), mane, V(-30, 0, 0))
		k:eyes(2.28, 0.48, -1.22, 0.48)
		if stripe then
			for i = 0, 3 do
				local a, b = from + (to - from) * (0.18 + i * 0.2), from + (to - from) * (0.25 + i * 0.2)
				k:limb(`NeckStripe{i}`, a, b, 1.2, stripe)
			end
			for i = 0, 1 do
				k:rod(`FaceStripe{i}`, 0.13, 1.06 - i * 0.03, V(0, 1.86 - i * 0.12, -1.3 - i * 0.36), stripe)
			end
		end
	end)
end

-- Tiger head around `at` (head centre).
function Shapes.tigerHead(k: K, at: Vector3, scale: number)
	local fur, black = "#F28A25", "#2A1C1A"
	k:within(CFrame.new(at), scale, function()
		k:blob("Head", V(2.4, 2.1, 2.0), V(0, 0, 0), fur)
		for side = -1, 1, 2 do
			k:blob(`Cheek{side}`, V(0.9, 0.75, 0.75), V(side * 0.34, -0.42, -0.86), "#FFF4E2")
			k:blob(`EyePatch{side}`, V(0.8, 0.7, 0.4), V(side * 0.52, 0.3, -0.76), "#FFF4E2")
			k:blob(`Ear{side}`, V(0.75, 0.75, 0.36), V(side * 0.86, 0.98, 0), fur)
			k:blob(`EarIn{side}`, V(0.44, 0.44, 0.2), V(side * 0.86, 0.96, -0.13), "#FFE3C4")
			for i = 0, 1 do
				k:box(
					`SideStripe{side}{i}`,
					V(0.5, 0.13, 0.5),
					V(side * 1.02, -0.1 - i * 0.32, -0.42),
					black,
					DETAIL,
					V(0, side * -28, side * 12)
				)
			end
			for i = -1, 1, 2 do
				k:limb(
					`Whisker{side}{i}`,
					V(side * 0.55, -0.4 + i * 0.07, -1.12),
					V(side * 1.35, -0.38 + i * 0.2, -1.1),
					0.05,
					"#FFFFFF",
					DETAIL
				)
			end
		end
		k:blob("Chin", V(0.7, 0.45, 0.6), V(0, -0.78, -0.75), "#FFF4E2")
		k:blob("Nose", V(0.4, 0.28, 0.28), V(0, -0.16, -1.2), "#E9707F", nil, DETAIL)
		Shapes.smile(k, -0.56, -1.2, 0.62, black)
		for i = -1, 1 do
			k:box(
				`BrowStripe{i}`,
				V(0.16, 0.62 - math.abs(i) * 0.14, 0.2),
				V(i * 0.36, 0.82, -0.6 + math.abs(i) * 0.03),
				black,
				DETAIL,
				V(-42, 0, i * -14)
			)
		end
		k:eyes(0.3, 0.52, -0.9, 0.52, "#FFE36B")
	end)
end

-- Half or slice of citrus fruit: rind, white pith and pink segments on both faces. The faces look along the local X
-- axis of `cf`.
function Shapes.citrus(k: K, name: string, cf: CFrame, diameter: number, thickness: number)
	local o: Kit.PartOpts = { shape = "cylinder" }
	k:part(name, V(thickness, diameter, diameter), cf, "#F2872F", o)
	k:part(`{name}Pith`, V(thickness * 1.04 + 0.04, diameter * 0.9, diameter * 0.9), cf, "#FFF1DC", o)
	-- thin fruit has one set of segments right through; thick fruit has a set on each face
	local faces: { number } = if thickness < 0.5
		then { 0 }
		else { -thickness / 2 - 0.05, thickness / 2 + 0.05 }
	for f, x in faces do
		for i = 0, 7 do
			k:part(
				`{name}Segment{f}{i}`,
				V(if x == 0 then thickness + 0.3 else 0.24, diameter * 0.37, diameter * 0.29),
				cf * CFrame.Angles(i * math.pi / 4, 0, 0) * CFrame.new(x, diameter * 0.25, 0),
				if i % 2 == 0 then "#F2576A" else "#F76F7C",
				{ shape = "ellipsoid" }
			)
		end
	end
end

-- Frog head around `at` (head centre).
function Shapes.frogHead(k: K, at: Vector3, scale: number)
	local frog, dark = "#63B63F", "#33501F"
	k:within(CFrame.new(at), scale, function()
		k:blob("Head", V(2.7, 1.75, 2.1), V(0, 0, 0), frog)
		k:blob("Jaw", V(2.3, 0.95, 1.8), V(0, -0.4, -0.15), "#DDEBA6")
		k:box("Mouth", V(1.3, 0.1, 0.16), V(0, -0.2, -0.98), dark, DETAIL)
		for side = -1, 1, 2 do
			k:box(
				`MouthSide{side}`,
				V(0.55, 0.1, 0.16),
				V(side * 0.86, -0.15, -0.86),
				dark,
				DETAIL,
				V(0, side * -28, side * 12)
			)
			k:blob(`Nostril{side}`, V(0.12, 0.1, 0.08), V(side * 0.2, 0.2, -1.03), dark, nil, DETAIL)
			k:blob(`EyeBump{side}`, V(1.0, 1.0, 0.95), V(side * 0.75, 0.75, -0.15), frog)
			k:blob(`Spot{side}`, V(0.5, 0.3, 0.5), V(side * 0.95, 0.25, 0.6), "#4A9330")
		end
		k:eyes(0.8, 0.75, -0.5, 0.72, "#FFF6B8")
	end)
end

-- Cat head around `at` (head centre).
function Shapes.catHead(k: K, at: Vector3, scale: number, fur: string, dark: string, eye: string)
	k:within(CFrame.new(at), scale, function()
		k:blob("Head", V(2.3, 2.0, 1.9), V(0, 0, 0), fur)
		k:blob("Cheeks", V(1.35, 0.8, 0.7), V(0, -0.4, -0.75), "#F6F4F1")
		k:blob("Nose", V(0.3, 0.2, 0.2), V(0, -0.17, -1.08), "#F08FA0", nil, DETAIL)
		Shapes.smile(k, -0.5, -1.07, 0.7, "#4A3038")
		k:eyes(0.2, 0.5, -0.78, 0.62, eye)
		for side = -1, 1, 2 do
			Shapes.triangle(
				k,
				`Ear{side}`,
				0.85,
				0.9,
				0.35,
				V(side * 0.72, 1.15, 0.05),
				fur,
				V(0, 0, side * -16)
			)
			Shapes.triangle(
				k,
				`EarIn{side}`,
				0.5,
				0.55,
				0.1,
				V(side * 0.7, 1.07, -0.16),
				"#F3A9B4",
				V(0, 0, side * -16)
			)
			for i = -1, 1, 2 do
				k:limb(
					`Whisker{side}{i}`,
					V(side * 0.5, -0.35 + i * 0.06, -0.9),
					V(side * 1.45, -0.3 + i * 0.2, -0.8),
					0.05,
					"#FFFFFF",
					DETAIL
				)
			end
		end
		for i = -1, 1 do
			local a = math.abs(i)
			k:box(
				`Tabby{i}`,
				V(0.13, 0.55, 0.12),
				V(i * 0.3, 0.77 - a * 0.08, -0.62 + a * 0.04),
				dark,
				DETAIL,
				V(-32, 0, i * -12)
			)
		end
	end)
end

-- Crocodile head, jaws and teeth. `at` is the back of the head on the belly line of Bombardiro Crocodilo's plane.
function Shapes.crocHead(k: K, at: Vector3, skin: string, belly: string)
	k:within(CFrame.new(at), 1, function()
		k:blob("Head", V(1.7, 1.2, 1.8), V(0, 0, 0), skin)
		k:box("UpperJaw", V(1.3, 0.45, 2.4), V(0, -0.05, -1.7), skin)
		k:box("LowerJaw", V(1.2, 0.35, 2.3), V(0, -0.6, -1.6), belly)
		k:box("Gum", V(1.1, 0.2, 2.2), V(0, -0.34, -1.6), "#B2453A", DETAIL)
		for side = -1, 1, 2 do
			for i = 0, 4 do
				k:wedge(
					`Tooth{side}{i}`,
					V(0.14, 0.22, 0.14),
					V(side * 0.6, -0.4, -0.8 - i * 0.42),
					"#FFFFFF",
					V(180, 0, 0),
					DETAIL
				)
			end
			k:blob(`Nostril{side}`, V(0.14, 0.1, 0.14), V(side * 0.3, 0.2, -2.75), "#2B3A20", nil, DETAIL)
			-- eyes sit on top bumps (croc eyes are yellow)
			k:blob(`EyeBump{side}`, V(0.65, 0.55, 0.65), V(side * 0.48, 0.6, 0.05), skin)
		end
		k:eyes(0.72, 0.48, -0.25, 0.45, "#F2D33A")
	end)
end

-- Orca walking in trainers (Orcalero Orcala and Los Orcalitos). `legs` = 2 or 3.
function Shapes.orca(k: K, legs: number, eye: string, shoe: string, sole: string)
	local black, white = "#22252E", "#F6F8FA"
	k:blob("Torso", V(2.7, 2.7, 6.0), V(0, 3.2, 0), black)
	k:blob("Belly", V(2.35, 1.9, 5.3), V(0, 2.72, -0.25), white)
	k:blob("Snout", V(2.2, 1.9, 2.0), V(0, 3.1, -2.5), black)
	k:blob("Chin", V(1.9, 1.0, 1.7), V(0, 2.55, -2.5), white)
	k:box("Mouth", V(1.3, 0.12, 0.12), V(0, 2.75, -3.42), "#7A3B45", DETAIL)
	for i = -2, 2 do
		k:wedge(`Tooth{i}`, V(0.18, 0.18, 0.1), V(i * 0.25, 2.65, -3.44), "#FFFFFF", V(180, 0, 0), DETAIL)
	end
	for side = -1, 1, 2 do
		k:blob(
			`EyePatch{side}`,
			V(0.4, 0.7, 1.25),
			V(side * 1.12, 3.75, -1.45),
			white,
			V(-14, side * 12, side * 28)
		)
		k:blob(`SidePatch{side}`, V(0.4, 0.8, 1.6), V(side * 1.12, 2.95, 1.35), white, V(24, side * -14, 0))
		k:blob(`Flipper{side}`, V(0.3, 1.7, 1.0), V(side * 1.65, 2.35, -0.7), black, V(-14, 0, side * 52))
		k:blob(`Fluke{side}`, V(1.7, 0.28, 1.1), V(side * 0.8, 3.35, 3.65), black, V(0, side * -28, side * 6))
	end
	k:eyes(3.62, 0.7, -3.02, if legs == 2 then 0.78 else 0.5, eye)
	k:wedge("DorsalFin", V(0.32, 2.1, 1.4), V(0, 5.1, 0.35), black, V(-8, 0, 0))
	k:blob("TailStem", V(1.0, 1.0, 2.0), V(0, 3.3, 2.8), black)
	local at: { Vector3 } = if legs == 2
		then { V(-0.8, 0, -0.3), V(0.8, 0, -0.3) }
		else { V(-0.85, 0, -1.2), V(0.85, 0, -1.2), V(0, 0, 1.4) }
	for i, foot in at do
		k:post(`Leg{i}`, 1.8, 0.72, foot + V(0, 1.4, 0.05), white)
		Shapes.sneaker(k, `Shoe{i}`, foot, shoe, sole)
	end
end

export type GooseLook = { plane: string, tip: string, happy: boolean }

-- White goose fused with a jet (Bombombini Gusini and Los Bombinitos). Hovers.
function Shapes.jetGoose(k: K, look: GooseLook)
	local white, dark, orange = "#F5F6F4", "#59636F", "#F2902B"
	k:blob("Fuselage", V(1.9, 1.8, 6.2), V(0, 2.4, 0.6), look.plane)
	k:blob("GooseBreast", V(1.95, 1.85, 3.2), V(0, 2.4, -1.0), white)
	k:blob("Canopy", V(1.0, 0.8, 1.8), V(0, 3.2, 0.2), "#7CCBEF", nil, { transparency = 0.25 })
	-- neck and head
	local neckTop = V(0, 4.3, -3.0)
	k:limb("Neck", V(0, 2.7, -1.9), neckTop, 0.85, white)
	k:blob("NeckBase", V(1.2, 1.2, 1.4), V(0, 2.75, -1.95), white)
	k:blob("Head", V(1.25, 1.2, 1.5), neckTop + V(0, 0.2, -0.2), white)
	k:blob("BeakTop", V(0.72, 0.34, 1.2), neckTop + V(0, 0.1, -1.2), orange)
	k:blob("BeakLow", V(0.6, 0.26, 1.0), neckTop + V(0, -0.12, -1.05), "#D9751A")
	k:eyes(4.72, 0.42, -3.72, if look.happy then 0.58 else 0.4)
	if look.happy then
		for side = -1, 1, 2 do
			k:blob(`Blush{side}`, V(0.3, 0.2, 0.16), V(side * 0.55, 4.4, -3.6), "#F7A6A6", nil, DETAIL)
		end
	else
		Shapes.brows(k, 5.0, 0.42, -3.74, 0.42, 16, "#2B2D35")
	end
	for side = -1, 1, 2 do
		-- swept wing in three steps
		k:box(
			`WingIn{side}`,
			V(1.9, 0.2, 2.6),
			V(side * 1.6, 2.35, 0.9),
			look.plane,
			nil,
			V(0, side * -14, 0)
		)
		k:box(
			`WingMid{side}`,
			V(1.6, 0.18, 1.8),
			V(side * 3.0, 2.35, 1.35),
			look.plane,
			nil,
			V(0, side * -18, 0)
		)
		k:box(
			`WingTip{side}`,
			V(0.9, 0.18, 1.2),
			V(side * 4.05, 2.35, 1.75),
			look.tip,
			nil,
			V(0, side * -18, 0)
		)
		-- turbine
		k:rod(`Turbine{side}`, 1.9, 0.95, V(side * 1.95, 1.75, 0.6), dark)
		k:rod(`TurbineRing{side}`, 0.25, 1.08, V(side * 1.95, 1.75, -0.35), "#C9D1DA")
		Shapes.propeller(k, `Fan{side}`, V(side * 1.95, 1.75, -0.5), 0.8, "#E4E9EE", 8)
		k:rod(`Exhaust{side}`, 0.35, 0.7, V(side * 1.95, 1.75, 1.7), "#F5A33A", { role = "glow" })
		-- tail
		k:box(`TailFin{side}`, V(0.16, 1.5, 1.2), V(side * 0.62, 3.5, 3.05), dark, nil, V(-18, 0, side * -14))
		k:box(
			`TailWing{side}`,
			V(1.5, 0.16, 1.0),
			V(side * 1.05, 2.5, 3.2),
			look.plane,
			nil,
			V(0, side * -18, 0)
		)
		-- feet tucked under
		k:limb(`Leg{side}`, V(side * 0.5, 1.7, -0.4), V(side * 0.5, 1.1, -0.2), 0.24, orange)
		k:blob(`Foot{side}`, V(0.7, 0.24, 1.0), V(side * 0.5, 1.0, -0.4), orange, V(12, 0, 0))
	end
end

-- Bow, lashes and lipstick for the pink sharks (Tralalita Tralala and Las Tralaleritas, who are `small`).
function Shapes.sharkBow(k: K, bow: string, small: boolean?)
	local pink = "#D43A86"
	for side = -1, 1, 2 do
		k:blob(
			`Bow{side}`,
			V(1.15, 0.95, 0.42),
			V(side * 0.62, 4.42, -1.9),
			bow,
			V(-18, side * -12, side * 16)
		)
		if not small then
			k:blob(
				`BowIn{side}`,
				V(0.6, 0.45, 0.36),
				V(side * 0.62, 4.42, -2.03),
				pink,
				V(-18, side * -12, side * 16)
			)
		end
		for i = if small then 1 else 0, if small then 1 else 2 do
			local from = V(side * (0.78 + i * 0.12), 3.68 - i * 0.05, -2.76)
			local tip = from
				+ V(side * (0.12 + i * 0.09), 0.26 - i * 0.08, -0.04) * (if small then 1.6 else 1)
			k:limb(`Lash{side}{i}`, from, tip, if small then 0.12 else 0.06, "#231A24", DETAIL)
		end
	end
	k:blob("BowKnot", V(0.42, 0.5, 0.42), V(0, 4.42, -2.0), pink)
	k:blob("LipTop", V(1.3, 0.24, 0.34), V(0, 2.74, -3.72), "#E0203F", nil, DETAIL)
	k:blob("LipLow", V(1.05, 0.26, 0.34), V(0, 2.44, -3.62), "#E0203F", nil, DETAIL)
end

export type SharkLook = {
	skin: string,
	belly: string,
	dark: string,
	leg: string,
	shoe: string,
	sole: string,
	small: boolean?, -- one of a group: leaves out details too fine to see at that size
}

-- The shark in trainers (Tralalero Tralala and family).
function Shapes.shark(k: K, look: SharkLook)
	-- body (first part = Body)
	k:blob("Torso", V(2.5, 2.5, 6.4), V(0, 3.15, 0), look.skin)
	k:blob("Belly", V(2.25, 1.7, 5.6), V(0, 2.72, -0.1), look.belly)
	k:blob("Snout", V(2.0, 1.75, 2.0), V(0, 3.0, -2.95), look.skin)
	k:blob("Chin", V(1.7, 0.9, 1.6), V(0, 2.5, -2.8), look.belly)
	-- mouth with a row of little teeth
	k:box("Mouth", V(1.45, 0.14, 0.12), V(0, 2.62, -3.72), "#3A2526", DETAIL)
	for i = -2, 2 do
		k:wedge(`Tooth{i}`, V(0.16, 0.18, 0.1), V(i * 0.26, 2.52, -3.75), "#FFFFFF", V(180, 0, 0), DETAIL)
	end
	if look.small then
		k:eyes(3.5, 0.74, -2.98, 0.72) -- babies have big eyes
	else
		k:eyes(3.45, 0.86, -2.55, 0.42)
	end
	if not look.small then
		for side = -1, 1, 2 do -- gills
			for i = 0, 2 do
				k:box(
					`Gill{side}{i}`,
					V(0.06, 0.75, 0.08),
					V(side * 1.22, 3.05, -1.65 + i * 0.32),
					look.dark,
					DETAIL
				)
			end
		end
	end
	-- fins
	k:wedge("DorsalFin", V(0.3, 1.7, 1.7), V(0, 4.85, 0.35), look.skin)
	for side = -1, 1, 2 do
		k:wedge(
			`PectoralFin{side}`,
			V(0.25, 0.9, 1.5),
			V(side * 1.45, 2.6, -0.9),
			look.skin,
			V(0, 0, side * 60)
		)
	end
	-- tail: stem + upper and lower lobes
	k:blob("TailStem", V(0.9, 1.0, 1.8), V(0, 3.2, 3.25), look.skin)
	k:wedge("TailTop", V(0.28, 1.9, 1.3), V(0, 4.15, 4.0), look.skin, V(-20, 0, 0))
	k:wedge("TailBottom", V(0.28, 1.2, 1.0), V(0, 2.45, 3.9), look.skin, V(200, 0, 0))
	-- three legs in trainers
	local legs = { V(-0.85, 0, -1.25), V(0.85, 0, -1.25), V(0, 0, 1.45) }
	for i, at in legs do
		k:post(`Leg{i}`, 1.9, 0.7, at + V(0, 1.45, 0), look.leg)
		k:box(`Shoe{i}`, V(0.95, 0.55, 1.45), at + V(0, 0.42, -0.22), look.shoe)
		k:box(`Sole{i}`, V(1.0, 0.18, 1.5), at + V(0, 0.09, -0.22), look.sole)
		if not look.small then
			k:box(`Laces{i}`, V(0.5, 0.08, 0.5), at + V(0, 0.72, -0.4), "#FFFFFF", DETAIL)
		end
	end
end

return table.freeze(Shapes)
