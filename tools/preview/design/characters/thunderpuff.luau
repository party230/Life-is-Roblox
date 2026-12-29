--!strict
-- Thunderpuff (Electric, "Static Storm"): a grumpy floating storm cloud, puffed up like a pufferfish with
-- lightning-bolt spikes. DESIGN PROPOSAL (see toastronaut.luau).

local Kit = require("../../../../src/shared/World/Models/Kit")

local CLOUD = "#6C6AD8"
local CLOUD_LIGHT = "#9D9BF5"
local CLOUD_DARK = "#4A469E"
local VOLT = "#FFE23D"

return function(): Model
	local k = Kit.new("Thunderpuff", 4.8, 3.6)
	local V = Vector3.new

	k:blob("Core", V(3.4, 2.9, 2.9), V(0, 2.5, 0), CLOUD)
	for i, p in
		{
			{ V(-1.25, 2.0, 0.1), 1.9, CLOUD_DARK },
			{ V(1.25, 2.0, 0.1), 1.9, CLOUD_DARK },
			{ V(0, 1.6, 0.5), 1.8, CLOUD_DARK },
			{ V(-1.15, 3.15, 0.15), 1.9, CLOUD },
			{ V(1.2, 3.2, 0.1), 1.8, CLOUD },
			{ V(-0.45, 3.75, 0.05), 1.7, CLOUD_LIGHT },
			{ V(0.65, 3.65, 0.25), 1.6, CLOUD_LIGHT },
			{ V(0, 2.8, 1.2), 2.0, CLOUD },
		}
	do
		local d = p[2] :: number
		k:blob(`Puff{i}`, V(d, d * 0.92, d), p[1] :: Vector3, p[3] :: string)
	end

	-- a lightning spike: two offset boxes and a tip, pointing along `deg` in the XY plane
	local function bolt(name: string, pos: Vector3, deg: number, s: number)
		local cf = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(deg))
		local opts = { material = Enum.Material.Neon, role = "glow" } :: Kit.PartOpts
		k:part(
			`{name}A`,
			V(0.34, 0.8, 0.26) * s,
			cf * CFrame.new(-0.1 * s, 0.3 * s, 0) * CFrame.Angles(0, 0, -0.35),
			VOLT,
			opts
		)
		k:part(`{name}B`, V(0.55, 0.2, 0.26) * s, cf * CFrame.new(0.04 * s, 0.68 * s, 0), VOLT, opts)
		k:part(
			`{name}C`,
			V(0.26, 0.75, 0.24) * s,
			cf * CFrame.new(0.12 * s, 1.0 * s, 0) * CFrame.Angles(0, 0, -0.35),
			VOLT,
			opts
		)
	end
	bolt("SpikeTop", V(0.05, 4.2, 0), 0, 1)
	bolt("SpikeTL", V(-1.35, 3.75, 0), 42, 0.95)
	bolt("SpikeTR", V(1.4, 3.7, 0), -42, 0.95)
	bolt("SpikeL", V(-1.95, 2.4, 0), 90, 0.95)
	bolt("SpikeR", V(1.95, 2.4, 0), -90, 0.95)
	bolt("LegL", V(-0.65, 1.1, 0), 184, 0.85)
	bolt("LegR", V(0.65, 1.1, 0), 176, 0.85)

	-- grumpy face
	k:eyes(2.85, 0.56, -1.42, 0.72)
	for side = -1, 1, 2 do
		k:box(
			`Brow{side}`,
			V(0.78, 0.2, 0.14),
			V(side * 0.56, 3.3, -1.52),
			"#2A2760",
			{ role = "detail" },
			V(0, 0, side * 20)
		)
		k:blob(`Cheek{side}`, V(0.5, 0.36, 0.2), V(side * 1.15, 2.3, -1.12), VOLT, nil, {
			material = Enum.Material.Neon,
			role = "glow",
		})
	end
	k:box("Mouth", V(0.95, 0.42, 0.1), V(0, 2.0, -1.42), "#1E1B45", { role = "detail" })
	for i = -1, 1 do
		k:box(
			`Tooth{i}`,
			V(0.2, 0.2, 0.08),
			V(i * 0.3, 2.12, -1.48),
			"#FFFFFF",
			{ role = "detail" },
			V(0, 0, 45)
		)
	end
	return k:finish({ hover = 1.1, idle = "float" })
end
