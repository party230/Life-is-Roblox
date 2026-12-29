--!strict
-- The colosseum at the centre of the hub (D41): sand floor, low wall, five tiers of stands, a stone outer wall with
-- four entrances, and a big four-sided screen hanging over the sand. Battles and spectating arrive in build step 4;
-- until then you can walk in and sit in the stands.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Blocks = require(script.Parent.Blocks)

local Colosseum = {}

local L = Config.Layout
local ARENA = L.ARENA
local TOP = L.HUB_TOP
local box, cyl, neon, facingHub = Blocks.box, Blocks.cyl, Blocks.neon, Blocks.facingHub

local STONE, STONE_DARK, STONE_LIGHT = Blocks.STONE, Blocks.STONE_DARK, Blocks.STONE_LIGHT
local SAND = "#E9CF93"
local ARCH = "#4A4336"
local RED = "#E0262C"
local SEGMENTS = 48

-- Is this angle within `half` studs of an entrance's middle, at this radius?
local function atEntrance(deg: number, radius: number, half: number): boolean
	for _, e in L.ENTRANCES do
		local d = math.abs(((deg - e + 180) % 360) - 180)
		if math.rad(d) * radius < half then
			return true
		end
	end
	return false
end

-- A ring of boxes with a gap of 2 x `opening` studs at every entrance.
local function ring(
	parent: Instance,
	name: string,
	radius: number,
	width: number,
	y: number,
	height: number,
	color: string,
	opening: number,
	studs: boolean
)
	local len = 2 * (radius + width / 2) * math.tan(math.pi / SEGMENTS) + 0.05
	for k = 0, SEGMENTS - 1 do
		local deg = (k + 0.5) * 360 / SEGMENTS
		if not atEntrance(deg, radius, opening) then
			box(
				parent,
				name,
				Vector3.new(len, height, width),
				facingHub(radius, deg, y + height / 2),
				color,
				{ studs = studs }
			)
		end
	end
end

local function floorAndStands(m: Folder)
	cyl(m, "Sand", ARENA.sand * 2 + 2, 0.3, CFrame.new(0, TOP + 0.15, 0), SAND, { studs = true })
	-- white rings drawn on the sand
	for _, d in { 26, 7 } do
		cyl(m, "Mark", d, 0.06, CFrame.new(0, TOP + 0.33, 0), "#FFFFFF", { canCollide = false })
		cyl(m, "MarkIn", d - 1.4, 0.07, CFrame.new(0, TOP + 0.34, 0), SAND, { canCollide = false })
	end
	ring(m, "ArenaWall", ARENA.wall, 1.4, TOP, 3.4, STONE_DARK, 5, true)
	ring(m, "ArenaCap", ARENA.wall, 1.8, TOP + 3.4, 0.5, Blocks.GOLD, 5, false)
	for t = 0, ARENA.tiers - 1 do
		local r = ARENA.wall + 0.9 + ARENA.tierWidth * (t + 0.5)
		ring(
			m,
			"Stand",
			r,
			ARENA.tierWidth,
			TOP,
			3 + t * 2,
			if t % 2 == 0 then STONE else STONE_LIGHT,
			6,
			true
		)
	end
end

local function outerWall(m: Folder)
	for k = 0, SEGMENTS - 1 do
		local deg = (k + 0.5) * 360 / SEGMENTS
		if atEntrance(deg, ARENA.outer, 6.5) then
			continue
		end
		local c = facingHub(ARENA.outer, deg, TOP)
		local h = ARENA.height
		box(m, "OuterWall", Vector3.new(5.7, h, 2.4), c * CFrame.new(0, h / 2, 0), STONE, { studs = true })
		box(m, "Arch", Vector3.new(3, 5.5, 2.7), c * CFrame.new(0, 4.4, 0), ARCH)
		cyl(m, "ArchTop", 3, 2.7, c * CFrame.new(0, 7.1, 0) * CFrame.Angles(math.rad(90), 0, 0), ARCH)
		neon(m, "WallNeon", Vector3.new(5.8, 0.4, 2.7), c * CFrame.new(0, 10.6, 0), Blocks.GOLD)
		box(
			m,
			"WallCap",
			Vector3.new(5.9, 0.8, 3.2),
			c * CFrame.new(0, h + 0.4, 0),
			STONE_DARK,
			{ studs = true }
		)
		if k % 2 == 0 then
			box(
				m,
				"Battlement",
				Vector3.new(3, 2, 2.4),
				c * CFrame.new(0, h + 1.8, 0),
				STONE,
				{ studs = true }
			)
		end
	end
end

-- Pillars, torches, passage walls down to the sand, and the COLOSSEUM sign facing out.
local function entrance(m: Folder, deg: number)
	local c = facingHub(ARENA.outer, deg, TOP)
	for _, side in { -1, 1 } do
		local p = c * CFrame.new(side * 8.2, 0, 0)
		box(m, "GatePillar", Vector3.new(4, 20, 5), p * CFrame.new(0, 10, 0), STONE_LIGHT, { studs = true })
		box(m, "PillarCap", Vector3.new(5, 1, 6), p * CFrame.new(0, 20.4, 0), STONE_DARK, { studs = true })
		local torch = neon(m, "Torch", Vector3.new(1.4, 1.8, 1.4), p * CFrame.new(0, 9, 3.4), "#FF9A2E")
		Blocks.light(torch, "#FF9A2E", 18, 1.4)
		box(
			m,
			"Passage",
			Vector3.new(1, 5, ARENA.outer - ARENA.wall),
			facingHub((ARENA.outer + ARENA.wall) / 2, deg, TOP) * CFrame.new(side * 6, 2.5, 0),
			STONE_DARK,
			{ studs = true }
		)
	end
	box(m, "GateBeam", Vector3.new(20.4, 5, 4), c * CFrame.new(0, 16.5, 0), Blocks.BUILDING_DARK, {
		studs = true,
	})
	local sign =
		box(m, "GateSign", Vector3.new(21, 5.4, 0.8), c * CFrame.new(0, 16.5, 3.2), Blocks.BUILDING_DARK)
	Blocks.surface(sign, Enum.NormalId.Back, { { text = "COLOSSEUM", color = "#FFD23F" } })
	neon(m, "BeamNeon", Vector3.new(20.6, 0.4, 4.3), c * CFrame.new(0, 13.8, 0), RED)
end

-- Four pylons and two crossed trusses holding a four-sided screen over the sand.
local function bigScreen(m: Folder)
	for k = 0, 3 do
		local c = facingHub(ARENA.outer, k * 90, TOP)
		box(
			m,
			"Pylon",
			Vector3.new(3, 42, 3),
			c * CFrame.new(0, 21, 2.5),
			Blocks.BUILDING_DARK,
			{ studs = true }
		)
		neon(m, "PylonNeon", Vector3.new(0.5, 40, 0.5), c * CFrame.new(0, 21, 4.2), RED)
	end
	for _, yaw in { 0, 90 } do
		box(
			m,
			"Truss",
			Vector3.new(ARENA.outer * 2 + 5, 1.6, 1.6),
			CFrame.new(0, TOP + 41, 0) * CFrame.Angles(0, math.rad(yaw), 0),
			"#8A8D93"
		)
	end
	for _, x in { -7, 7 } do
		box(m, "Cable", Vector3.new(0.4, 7, 0.4), CFrame.new(x, TOP + 37.5, 0), Blocks.BUILDING_DARK)
		box(m, "Cable", Vector3.new(0.4, 7, 0.4), CFrame.new(0, TOP + 37.5, x), Blocks.BUILDING_DARK)
	end
	local centre = CFrame.new(0, TOP + ARENA.screenY, 0)
	box(m, "ScreenFrame", Vector3.new(21, 12, 21), centre, Blocks.BUILDING_DARK, { studs = true })
	for _, y in { -6.2, 6.2 } do
		neon(m, "ScreenTrim", Vector3.new(21.6, 0.5, 21.6), centre * CFrame.new(0, y, 0), RED)
	end
	for k = 0, 3 do
		local face = box(
			m,
			"Screen",
			Vector3.new(20, 11, 0.4),
			centre * CFrame.Angles(0, math.rad(k * 90), 0) * CFrame.new(0, 0, -10.6),
			"#101018"
		)
		Blocks.surface(face, Enum.NormalId.Front, {
			{ text = "COLOSSEUM", color = "#FFD23F", weight = 1.4 },
			{ text = "BATTLES COMING SOON", color = "#FFFFFF" },
		})
	end
end

function Colosseum.build(hub: Folder)
	local m = Instance.new("Folder")
	m.Name = "Colosseum"
	floorAndStands(m)
	outerWall(m)
	for _, deg in L.ENTRANCES do
		entrance(m, deg)
	end
	bigScreen(m)
	m.Parent = hub
end

return Colosseum
