--!nocheck
-- DESIGN PROPOSAL (not game code): the v4 world. Same 12-base ring, meadow, spokes and studded blocks as the current
-- game; the hub is rebuilt round a colosseum with the conveyor looping it, and bases get a shutter, a steal pad and 16
-- pedestals (the nursery is gone). Built with the game's real Blocks and Decor helpers.
-- Usage (repo root): lune run tools/preview/design/v4map.luau [battle|boss|idle] > build/v4.json
-- then: node tools/preview/world.mjs build/v4.json assets/mockups/v4 tools/preview/design/v4-shots.json

local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Runtime = require("../runtime")
local V4 = require("./v4")
local Instance, Vector3, Color3, Enum = roblox.Instance, roblox.Vector3, roblox.Color3, roblox.Enum
local CFrame = Runtime.CFrame
local Blocks, Decor, Parts, world, rng = V4.Blocks, V4.Decor, V4.Parts, V4.world, V4.rng
local box, cyl, ball, neon, polar, facingHub =
	Blocks.box, Blocks.cyl, Blocks.ball, Blocks.neon, Blocks.polar, Blocks.facingHub
local L = Runtime.load("src/shared/Config/init.luau").Layout

local SCENE = process.args[1] or "battle"

-- Proposed numbers (would move to Config/Layout) --------------------------------------------------------------

local BASES = 12
local HUB_RADIUS = 112 -- plaza (was 84)
local HUB_TOP = L.HUB_TOP
local BELT = { radius = 56, width = 10, segments = 60 } -- one lap in 48 s at 7.3 studs/s = 12 brainrots, 4 s apart
local ARENA = { sand = 22, wall = 23.5, tiers = 5, tierWidth = 3, outer = 41.5, height = 15 }
local ENTRANCES = { 45, 135, 225, 315 }
local BUY_POINTS = { 120, 300 }
local FLOOR_TOP, WALL_H = L.FLOOR_TOP, L.WALL_HEIGHT
local STONE, STONE_DARK, STONE_LIGHT, SAND = "#C9BFA8", "#A79C84", "#DDD5C2", "#E9CF93"
local GOLD = "#FFC52E"
local PLOT_COLORS = {
	"#2F8CFF",
	"#FF4F7B",
	"#2CC764",
	"#FFB21E",
	"#8B5CF6",
	"#FF7A2E",
	"#1FC1C1",
	"#E84DDB",
	"#FF3B3B",
	"#7CD63A",
	"#4D6BFF",
	"#FFD23F",
}

local function spokeDeg(i)
	return L.PLOT_FIRST_ANGLE_DEG + (i - 1) * 360 / BASES
end

local function light(part, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = Color3.fromHex(color)
	l.Range = range
	l.Brightness = brightness
	l.Parent = part
end

-- Text + bar rows painted on a part face.
local function surfaceRows(part, face, rows)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	local total = 0
	for _, r in rows do
		total += r.h
	end
	for i, r in rows do
		if r.bar then
			V4.barRow(gui, i, r.bar, r.color, "#14121C", r.h, total, r.w or 0.9)
		else
			local t = Instance.new("TextLabel")
			t.LayoutOrder = i
			t.BackgroundTransparency = 1
			t.Size = roblox.UDim2.fromScale(1, r.h / total)
			t.Text = r.text
			t.TextColor3 = Color3.fromHex(r.color)
			local s = Instance.new("UIStroke")
			s.Thickness = 3
			s.Color = Color3.new(0, 0, 0)
			s.Parent = t
			t.Parent = gui
		end
	end
	gui.Parent = part
end

-- Ground (as Builder.buildGround) --------------------------------------------------------------------------------

local size = L.MAP_RADIUS * 2
box(world, "Baseplate", Vector3.new(size, 2, size), CFrame.new(0, -1, 0), Blocks.FLOOR_BLUE, { studs = true })
cyl(
	world,
	"Meadow",
	(L.RING_ROAD_RADIUS - 6) * 2,
	0.3,
	CFrame.new(0, 0.15, 0),
	Blocks.MEADOW,
	{ studs = true }
)
cyl(
	world,
	"RingRoad",
	(L.RING_ROAD_RADIUS + 6) * 2,
	0.2,
	CFrame.new(0, 0.1, 0),
	Blocks.PATH_GREY,
	{ studs = true }
)
local props = Parts.folder("Props", world)
local function offSpokes(p)
	local deg = math.deg(math.atan2(p.Z, p.X))
	for i = 1, BASES do
		local d = math.abs(((deg - spokeDeg(i) + 180) % 360) - 180)
		if math.rad(d) * p.Magnitude < L.SPOKE_WIDTH / 2 + 7 then
			return false
		end
	end
	return true
end
for i = 1, BASES do
	local deg = spokeDeg(i)
	local r0, r1 = HUB_RADIUS - 2, L.GATE_RADIUS
	box(
		world,
		"Spoke",
		Vector3.new(L.SPOKE_WIDTH, 0.5, r1 - r0),
		facingHub((r0 + r1) / 2, deg, 0.25),
		Blocks.PATH_GREY,
		{ studs = true }
	)
	local k = 0
	for r = r0 + 10, r1 - 10, 24 do
		k += 1
		for _, side in { -1, 1 } do
			Decor.lamp(
				props,
				(facingHub(r, deg, 0) * CFrame.new(side * (L.SPOKE_WIDTH / 2 + 1.5), 0, 0)).Position,
				k % 2 == 0
			)
		end
	end
	Decor.sector(props, i, deg - 180 / BASES, HUB_RADIUS, L.RING_ROAD_RADIUS, offSpokes)
end
Decor.treeLine(props, L.MAP_RADIUS)

local LANE_COLORS = { "#FF4F7B", "#FFD23F", "#2CC764", "#8B5CF6", "#FF7A2E", "#1FC1C1" }
local laneR = L.PLOT_RING_RADIUS - L.LANE_INSET
local exitDeg = math.deg((L.PLOT_WIDTH / 2 + 2) / laneR)
for i = 1, BASES do
	local a0, a1 = spokeDeg(i) + exitDeg, spokeDeg(i) + 360 / BASES - exitDeg
	for k = 0, 8 do
		local a = a0 + (k + 0.5) * (a1 - a0) / 9
		box(
			world,
			"Lane",
			Vector3.new(7, 1, 5),
			facingHub(laneR + (if k % 2 == 0 then 1.5 else -1.5), a, FLOOR_TOP + 0.5 + (k % 3) * 1.2),
			LANE_COLORS[(k + i) % 6 + 1],
			{ studs = true }
		)
	end
end

-- Hub plaza + colosseum --------------------------------------------------------------------------------------------

local hub = Parts.folder("Hub", world)
cyl(hub, "HubEdge", HUB_RADIUS * 2 + 6, 0.5, CFrame.new(0, 0.25, 0), "#8E8E93", { studs = true })
cyl(hub, "Hub", HUB_RADIUS * 2, 0.6, CFrame.new(0, HUB_TOP / 2, 0), Blocks.PLAZA_GREY, { studs = true })

local function atEntrance(deg, r, half)
	for _, e in ENTRANCES do
		local d = math.abs(((deg - e + 180) % 360) - 180)
		if math.rad(d) * r < half then
			return true
		end
	end
	return false
end

-- Ring of boxes: `opening` = half width (studs) left clear at each entrance.
local function ring(name, radius, width, y0, height, segs, color, opening, opts)
	local len = 2 * (radius + width / 2) * math.tan(math.pi / segs) + 0.05
	for k = 0, segs - 1 do
		local deg = (k + 0.5) * 360 / segs
		if not (opening and atEntrance(deg, radius, opening)) then
			box(
				hub,
				name,
				Vector3.new(len, height, width),
				facingHub(radius, deg, y0 + height / 2),
				color,
				opts or { studs = true }
			)
		end
	end
end

cyl(hub, "Sand", ARENA.sand * 2 + 2, 0.3, CFrame.new(0, HUB_TOP + 0.15, 0), SAND, { studs = true })
for _, d in { 26, 7 } do
	cyl(hub, "Mark", d, 0.06, CFrame.new(0, HUB_TOP + 0.33, 0), "#FFFFFF")
	cyl(hub, "MarkIn", d - 1.4, 0.07, CFrame.new(0, HUB_TOP + 0.34, 0), SAND)
end
ring("ArenaWall", ARENA.wall, 1.4, HUB_TOP, 3.4, 48, STONE_DARK, 5)
ring("ArenaCap", ARENA.wall, 1.8, HUB_TOP + 3.4, 0.5, 48, GOLD, 5, {})
for t = 0, ARENA.tiers - 1 do
	local r = ARENA.wall + 0.9 + ARENA.tierWidth * (t + 0.5)
	ring("Stand", r, ARENA.tierWidth, HUB_TOP, 3 + t * 2, 48, if t % 2 == 0 then STONE else STONE_LIGHT, 6)
end
-- outer wall: stone, dark arches, gold neon line, battlements
local segs = 48
for k = 0, segs - 1 do
	local deg = (k + 0.5) * 360 / segs
	if atEntrance(deg, ARENA.outer, 6.5) then
		continue
	end
	local c = facingHub(ARENA.outer, deg, HUB_TOP)
	box(
		hub,
		"OuterWall",
		Vector3.new(5.7, ARENA.height, 2.4),
		c * CFrame.new(0, ARENA.height / 2, 0),
		STONE,
		{ studs = true }
	)
	box(hub, "Arch", Vector3.new(3, 5.5, 2.7), c * CFrame.new(0, 4.4, 0), "#4A4336")
	cyl(hub, "ArchTop", 3, 2.7, c * CFrame.new(0, 7.1, 0) * CFrame.Angles(math.rad(90), 0, 0), "#4A4336")
	neon(hub, "WallNeon", Vector3.new(5.8, 0.4, 2.7), c * CFrame.new(0, 10.6, 0), GOLD)
	box(
		hub,
		"WallCap",
		Vector3.new(5.9, 0.8, 3.2),
		c * CFrame.new(0, ARENA.height + 0.4, 0),
		STONE_DARK,
		{ studs = true }
	)
	if k % 2 == 0 then
		box(
			hub,
			"Battlement",
			Vector3.new(3, 2, 2.4),
			c * CFrame.new(0, ARENA.height + 1.8, 0),
			STONE,
			{ studs = true }
		)
	end
end
-- entrances: pillars, beam with the sign, torches
for _, deg in ENTRANCES do
	local c = facingHub(ARENA.outer, deg, HUB_TOP)
	for _, side in { -1, 1 } do
		box(
			hub,
			"GatePillar",
			Vector3.new(4, 20, 5),
			c * CFrame.new(side * 8.2, 10, 0),
			STONE_LIGHT,
			{ studs = true }
		)
		box(
			hub,
			"PillarCap",
			Vector3.new(5, 1, 6),
			c * CFrame.new(side * 8.2, 20.4, 0),
			STONE_DARK,
			{ studs = true }
		)
		local torch =
			neon(hub, "Torch", Vector3.new(1.4, 1.8, 1.4), c * CFrame.new(side * 8.2, 9, 3.4), "#FF9A2E")
		light(torch, "#FF9A2E", 18, 1.4)
		-- passage walls down to the sand
		box(
			hub,
			"Passage",
			Vector3.new(1, 5, ARENA.outer - ARENA.wall),
			facingHub((ARENA.outer + ARENA.wall) / 2, deg, HUB_TOP) * CFrame.new(side * 6, 2.5, 0),
			STONE_DARK,
			{ studs = true }
		)
	end
	box(
		hub,
		"GateBeam",
		Vector3.new(20.4, 5, 4),
		c * CFrame.new(0, 16.5, 0),
		Blocks.BUILDING_DARK,
		{ studs = true }
	)
	local signBoard =
		box(hub, "GateSign", Vector3.new(21, 5.4, 0.8), c * CFrame.new(0, 16.5, 3.2), Blocks.BUILDING_DARK)
	Blocks.surface(signBoard, Enum.NormalId.Back, { { text = "COLOSSEUM", color = "#FFD23F" } })
	neon(hub, "BeamNeon", Vector3.new(20.6, 0.4, 4.3), c * CFrame.new(0, 13.8, 0), "#E0262C")
end
-- hanging big screen: four pylons, two crossed trusses, a four-sided screen
for k = 0, 3 do
	local c = facingHub(ARENA.outer, k * 90, HUB_TOP)
	box(
		hub,
		"Pylon",
		Vector3.new(3, 42, 3),
		c * CFrame.new(0, 21, 2.5),
		Blocks.BUILDING_DARK,
		{ studs = true }
	)
	neon(hub, "PylonNeon", Vector3.new(0.5, 40, 0.5), c * CFrame.new(0, 21, 4.2), "#E0262C")
end
for _, yaw in { 0, 90 } do
	box(
		hub,
		"Truss",
		Vector3.new(ARENA.outer * 2 + 5, 1.6, 1.6),
		CFrame.new(0, HUB_TOP + 41, 0) * CFrame.Angles(0, math.rad(yaw), 0),
		"#8A8D93"
	)
end
for _, x in { -7, 7 } do
	box(hub, "Cable", Vector3.new(0.4, 7, 0.4), CFrame.new(x, HUB_TOP + 37.5, 0), "#2B2E35")
	box(hub, "Cable", Vector3.new(0.4, 7, 0.4), CFrame.new(0, HUB_TOP + 37.5, x), "#2B2E35")
end
local screenY = HUB_TOP + 28
box(
	hub,
	"ScreenFrame",
	Vector3.new(21, 12, 21),
	CFrame.new(0, screenY, 0),
	Blocks.BUILDING_DARK,
	{ studs = true }
)
for _, y in { -6.2, 6.2 } do
	neon(hub, "ScreenTrim", Vector3.new(21.6, 0.5, 21.6), CFrame.new(0, screenY + y, 0), "#E0262C")
end
local screenRows = if SCENE == "boss"
	then {
		{ text = "COLOSSEUM BOSS", color = "#FF5C5C", h = 1.2 },
		{ text = "GIANT DARK CAPPUCCINO ASSASSINO", color = "#FFFFFF", h = 0.9 },
		{ bar = 0.62, color = "#FF3B3B", h = 0.9 },
		{ text = "6:18 left   12 fighters", color = "#FFD23F", h = 0.8 },
	}
	else {
		{ text = "TURN 4", color = "#FFD23F", h = 0.8 },
		{ text = "Tralalero Tralala  Lv 18", color = "#FF9A5C", h = 0.8 },
		{ bar = 0.73, color = "#3DDC84", h = 0.75 },
		{ text = "Brr Brr Patapim  Lv 21", color = "#FFE23D", h = 0.8 },
		{ bar = 0.53, color = "#3DDC84", h = 0.75 },
		{ text = "GG  W  ♥  W  GG", color = "#FF8FE5", h = 0.7 },
	}
for k = 0, 3 do
	local s = box(
		hub,
		"Screen",
		Vector3.new(20, 11, 0.4),
		CFrame.new(0, screenY, 0) * CFrame.Angles(0, math.rad(k * 90), 0) * CFrame.new(0, 0, -10.6),
		"#101018"
	)
	surfaceRows(s, Enum.NormalId.Front, screenRows)
end

-- Conveyor: a full loop round the colosseum -----------------------------------------------------------------------

local beltTop = HUB_TOP + 1
local function beltCF(deg) -- walking direction = LookVector (toward increasing degrees)
	local p, q = polar(BELT.radius, deg, beltTop), polar(BELT.radius, deg + 1, beltTop)
	return CFrame.lookAt(p, q)
end
for k = 0, BELT.segments - 1 do
	local step = 360 / BELT.segments
	local len = 2 * (BELT.radius + BELT.width / 2) * math.tan(math.rad(step / 2)) + 0.05
	box(
		hub,
		"Carpet",
		Vector3.new(BELT.width, 0.4, len),
		beltCF((k + 0.5) * step) * CFrame.new(0, -0.2, 0),
		Blocks.CARPET_RED,
		{ studs = true }
	)
end
-- portal straddling the belt at 0 deg
local portal = facingHub(BELT.radius, 0, HUB_TOP) * CFrame.Angles(0, math.rad(90), 0) -- front face looks down the belt
box(
	hub,
	"PortalTop",
	Vector3.new(20, 3, 4),
	portal * CFrame.new(0, 17.5, 0),
	Blocks.BUILDING_DARK,
	{ studs = true }
)
for _, side in { -1, 1 } do
	box(
		hub,
		"PortalPillar",
		Vector3.new(3.4, 16, 4),
		portal * CFrame.new(side * 8, 8, 0),
		Blocks.BUILDING_DARK,
		{ studs = true }
	)
	neon(hub, "PortalNeon", Vector3.new(0.5, 15, 4.3), portal * CFrame.new(side * 6.2, 8, 0), "#B15CFF")
	local alarm = ball(
		hub,
		"Alarm",
		2,
		portal * CFrame.new(side * 8, 20, 0),
		"#FF2A2A",
		{ material = Enum.Material.Neon }
	)
	light(alarm, "#FF2A2A", 24, 2)
end
local disc = cyl(
	hub,
	"PortalDisc",
	13,
	0.5,
	portal * CFrame.new(0, 7.6, 0) * CFrame.Angles(math.rad(90), 0, 0),
	"#8A3CFF",
	{ material = Enum.Material.Neon }
)
light(disc, "#AA6EFF", 30, 3)
local sign = box(hub, "PortalSign", Vector3.new(20, 4.4, 0.6), portal * CFrame.new(0, 22, 0), Blocks.WINDOW)
for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
	Blocks.surface(sign, f, { { text = "NEW BRAINROT EVERY 4 SECONDS", color = "#FFFFFF" } })
end
V4.label(polar(BELT.radius, 0, 32), {
	{ text = "SECRET SPAWNED!", color = "#FFFFFF" },
	{ text = "Dark Cappuccino Assassino is on the belt", color = "#FF3B3B", weight = 0.7 },
}, 28, 3)
-- buy points: an arch over the belt and a pad on each side
for _, deg in BUY_POINTS do
	local c = beltCF(deg)
	for _, side in { -1, 1 } do
		box(
			hub,
			"BuyPost",
			Vector3.new(1.4, 11, 1.4),
			c * CFrame.new(side * 6.4, 4.8, 0),
			"#FFFFFF",
			{ studs = true }
		)
		neon(hub, "BuyPad", Vector3.new(7, 0.3, 11), c * CFrame.new(side * 9.6, -0.85, 0), "#3DDC84")
		box(hub, "BuyPadEdge", Vector3.new(8, 0.2, 12), c * CFrame.new(side * 9.6, -0.9, 0), "#FFFFFF")
	end
	local beam = box(
		hub,
		"BuyBeam",
		Vector3.new(15.6, 3.4, 1.8),
		c * CFrame.new(0, 11.4, 0),
		"#2BB673",
		{ studs = true }
	)
	Blocks.surface(beam, Enum.NormalId.Front, { { text = "BUY HERE", color = "#FFFFFF" } })
	Blocks.surface(beam, Enum.NormalId.Back, { { text = "BUY HERE", color = "#FFFFFF" } })
	for _, z in { -5.6, 5.6 } do
		neon(hub, "BuyLine", Vector3.new(BELT.width, 0.1, 0.8), c * CFrame.new(0, 0.05, z), "#FFD23F")
	end
end
for i, item in
	{
		{ "cappuccino_assassino", "Secret", "Dark" },
		{ "tung_tung_tung_sahur", "Common", "Normal" },
		{ "ballerina_cappuccina", "Uncommon", "Normal" },
		{ "brr_brr_patapim", "Common", "Gold" },
		{ "tralalero_tralala", "Rare", "Normal", "escaped" },
		{ "bombardiro_crocodilo", "Common", "Normal" },
		{ "tung_tung_tung_sahur", "Uncommon", "Normal" },
		{ "ballerina_cappuccina", "Common", "Normal" },
		{ "cappuccino_assassino", "Rare", "Normal" },
		{ "bombardiro_crocodilo", "Epic", "Rainbow" },
		{ "brr_brr_patapim", "Common", "Normal" },
		{ "tralalero_tralala", "Uncommon", "Normal" },
	}
do
	V4.brainrot(item[1], item[2], item[3], beltCF(12 + (i - 1) * 30), { price = item[4] or true })
end

-- Hub features (between the spokes) ---------------------------------------------------------------------------------

local WOOD = { material = Enum.Material.WoodPlanks }
local function stall(deg, name, color, awning, goods)
	local cf = facingHub(90, deg, HUB_TOP)
	local function p(n, s, o, c, opts)
		return box(hub, n, s, cf * o, c, opts)
	end
	p("Platform", Vector3.new(24, 1.6, 14), CFrame.new(0, 0.8, 1.5), "#9E9EA3", { studs = true })
	p("Step", Vector3.new(24, 0.8, 2), CFrame.new(0, 0.4, -6.5), "#B4B4B8", { studs = true })
	p("Counter", Vector3.new(18, 3, 2.4), CFrame.new(0, 3.1, -1), "#8A5A2E", WOOD)
	p("CounterTop", Vector3.new(18.6, 0.5, 3), CFrame.new(0, 4.85, -1), "#A9743F", WOOD)
	for _, x in { -8.8, 8.8 } do
		for _, z in { -2, 5 } do
			p("Post", Vector3.new(0.8, 9.5, 0.8), CFrame.new(x, 6.35, z), "#6B4423", WOOD)
		end
	end
	p("Roof", Vector3.new(19, 0.6, 8.4), CFrame.new(0, 11.3, 1.5), "#6B4423", WOOD)
	for i = 0, 8 do
		p(
			"Awning",
			Vector3.new(19.4 / 9, 0.5, 4.6),
			CFrame.new(-9.7 + 19.4 / 18 + i * 19.4 / 9, 10.5, -3.4) * CFrame.Angles(math.rad(-22), 0, 0),
			if i % 2 == 0 then awning else "#FFFFFF"
		)
	end
	goods(cf * CFrame.new(0, 5.1, -1.2))
	V4.person(cf * CFrame.new(0, 1.6, 2.2), deg)
	V4.label((cf * CFrame.new(0, 16, 0)).Position, { { text = name, color = color } }, 15, 3.4)
end
stall(30, "Food Shop", "#FF9A1F", "#E0262C", function(c)
	cyl(hub, "Pizza", 3, 0.3, c * CFrame.new(-6, 0.2, 0), "#FFC94A")
	cyl(hub, "Sauce", 2.4, 0.34, c * CFrame.new(-6, 0.22, 0), "#D9442B")
	cyl(hub, "Bowl", 2.4, 1.2, c * CFrame.new(-2, 0.6, 0), "#FFFFFF")
	cyl(hub, "Pasta", 2, 0.5, c * CFrame.new(-2, 1.3, 0), "#F2D06B")
	for k, col in { "#FFB3C7", "#B6F0B0", "#FFF1B5" } do
		ball(hub, "Gelato", 1.3, c * CFrame.new(2, 0.6 + (k - 1) * 1.1, 0), col)
	end
	cyl(hub, "GoldPlate", 3.4, 0.3, c * CFrame.new(6, 0.2, 0), GOLD)
	box(hub, "Roast", Vector3.new(2, 1.2, 1.4), c * CFrame.new(6, 0.9, 0), GOLD)
end)
stall(330, "Gadget Shop", "#7CE0FF", "#2C7BE5", function(c)
	-- loyalty scanner, shutter remote, padlock
	box(hub, "Scanner", Vector3.new(1.2, 2.4, 0.6), c * CFrame.new(-5.5, 1.2, 0), "#2B2E35")
	neon(hub, "ScannerScreen", Vector3.new(0.9, 1.1, 0.1), c * CFrame.new(-5.5, 1.6, -0.35), "#5CFF9B")
	box(hub, "Remote", Vector3.new(2, 0.6, 1.2), c * CFrame.new(-1, 0.3, 0), "#E6E9EE")
	neon(hub, "RemoteButton", Vector3.new(0.8, 0.3, 0.8), c * CFrame.new(-1, 0.7, 0), "#FF3B3B")
	box(hub, "Padlock", Vector3.new(2.2, 1.9, 0.9), c * CFrame.new(4.5, 0.95, 0), GOLD)
	box(hub, "Shackle", Vector3.new(1.4, 1.2, 0.4), c * CFrame.new(4.5, 2.4, 0), "#B4B4B8")
end)

-- boards at 90 deg: cash, steals, ranked ladder
do
	local cf = facingHub(92, 90, HUB_TOP)
	for k, board in
		{
			{ "TOP CASH", { "BlockyBen  $48M", "NovaKat  $31M", "PixelPia  $22M", "ToastFan  $9M" } },
			{ "RANKED WEEK", { "NovaKat  1,412", "BlockyBen  1,356", "Zed_77  1,290", "PixelPia  1,244" } },
			{ "MOST STEALS", { "Zed_77  214", "ToastFan  180", "NovaKat  133", "BlockyBen  98" } },
		}
	do
		local b = cf * CFrame.new((k - 2) * 12.5, 0, 0)
		for _, x in { -4.6, 4.6 } do
			box(hub, "BoardPost", Vector3.new(1, 13, 1), b * CFrame.new(x, 6.5, 0.6), Blocks.BUILDING_DARK)
		end
		local face = box(hub, "Board", Vector3.new(11, 12, 0.6), b * CFrame.new(0, 9, 0), "#1B1D24")
		neon(
			hub,
			"BoardTrim",
			Vector3.new(11.4, 0.4, 0.8),
			b * CFrame.new(0, 15.1, 0),
			if k == 2 then "#FF4F7B" else GOLD
		)
		local rows = { { text = board[1], color = GOLD, h = 1.5 } }
		for i, r in board[2] do
			table.insert(rows, { text = `{i}. {r}`, color = "#FFFFFF", h = 1 })
		end
		surfaceRows(face, Enum.NormalId.Front, rows)
	end
	V4.label((cf * CFrame.new(0, 19, 0)).Position, { { text = "Leaderboards", color = GOLD } }, 15, 3.4)
end

-- index board at 150 deg: one row per rarity, one tile per brainrot, dark until owned
do
	local cf = facingHub(92, 150, HUB_TOP)
	local face = box(hub, "IndexBoard", Vector3.new(26, 17, 0.8), cf * CFrame.new(0, 11, 0), "#1B1D24")
	for _, x in { -11, 11 } do
		box(hub, "IndexPost", Vector3.new(1.4, 12, 1.4), cf * CFrame.new(x, 6, 1), Blocks.BUILDING_DARK)
	end
	neon(hub, "IndexTrim", Vector3.new(26.4, 0.4, 1), cf * CFrame.new(0, 19.7, 0), "#7CFF9B")
	local order = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
	local lit = { material = Enum.Material.Neon } -- a SurfaceGui in game, so it ignores world light
	local function dim(hex, k)
		local c = Color3.fromHex(hex)
		return "#" .. Color3.new(c.R * k, c.G * k, c.B * k):ToHex()
	end
	local TILE = { "#FF8A3D", "#5FA83A", "#E8436A", "#E8362E", "#8FB4E3", "#6C6AD8" }
	for r, rarity in order do
		for c = 1, 6 do
			local owned = r <= 2 or (r == 3 and c ~= 4) or (r == 4 and c % 2 == 0) or (r == 5 and c == 1)
			local o = cf * CFrame.new((c - 3.5) * 3.9, 19 - r * 2.25, -0.5)
			box(hub, "Tile", Vector3.new(3.4, 1.9, 0.2), o, dim(V4.RARITY[rarity].color, 0.6), lit)
			box(
				hub,
				"TileIn",
				Vector3.new(3, 1.5, 0.3),
				o,
				if owned then dim(TILE[c], 0.6) else "#16181D",
				lit
			)
		end
	end
	V4.label((cf * CFrame.new(0, 23.5, 0)).Position, { { text = "Index", color = "#7CFF9B" } }, 10, 3.4)
end

-- trade zone at 210 deg (as now)
do
	local cf = facingHub(90, 210, HUB_TOP)
	cyl(hub, "TradeRing", 30, 0.3, cf * CFrame.new(0, 0.15, 0), GOLD, { studs = true })
	cyl(hub, "TradeFloor", 26, 0.35, cf * CFrame.new(0, 0.2, 0), "#2F8CFF", { studs = true })
	for k = -1, 1, 2 do
		local t = cf * CFrame.new(k * 6, 0, 0)
		box(hub, "TradeTable", Vector3.new(5, 0.6, 3), t * CFrame.new(0, 3, 0), "#FFFFFF")
		box(hub, "TradeLeg", Vector3.new(0.8, 2.8, 0.8), t * CFrame.new(0, 1.4, 0), "#B4B4B8")
	end
	V4.label((cf * CFrame.new(0, 11, 0)).Position, { { text = "Trade Zone", color = "#7CE0FF" } }, 13, 3.2)
end

-- rebirth fountain at 270 deg (the cup fountain, now glowing)
do
	local cf = facingHub(90, 270, HUB_TOP)
	Decor.cupFountain(hub, cf)
	local beam = cyl(
		hub,
		"RebirthBeam",
		5,
		26,
		cf * CFrame.new(0, 21, 0),
		"#C08BFF",
		{ material = Enum.Material.Neon, transparency = 0.55 }
	)
	cyl(
		hub,
		"RebirthCore",
		2,
		30,
		cf * CFrame.new(0, 23, 0),
		"#FFFFFF",
		{ material = Enum.Material.Neon, transparency = 0.4 }
	)
	light(beam, "#B98CFF", 30, 2.5)
	for k = 0, 5 do
		local a = k * 60
		neon(
			hub,
			"Rune",
			Vector3.new(2, 0.3, 2),
			cf * CFrame.Angles(0, math.rad(a), 0) * CFrame.new(0, 0.2, -13),
			"#C08BFF"
		)
	end
	V4.label(
		(cf * CFrame.new(0, 15, -6)).Position,
		{ { text = "Rebirth Fountain", color = "#D9B3FF" } },
		17,
		3.2
	)
end

-- weekly #1: a gold statue outside the colosseum at 180 deg
do
	local cf = facingHub(78, 180, HUB_TOP) * CFrame.Angles(0, math.rad(180), 0)
	box(hub, "Plinth", Vector3.new(12, 2, 12), cf * CFrame.new(0, 1, 0), STONE_DARK, { studs = true })
	local top =
		box(hub, "PlinthTop", Vector3.new(9, 5, 9), cf * CFrame.new(0, 4.5, 0), STONE_LIGHT, { studs = true })
	Blocks.surface(
		top,
		Enum.NormalId.Front,
		{ { text = "WEEKLY #1", color = GOLD }, { text = "NovaKat", color = "#FFFFFF" } }
	)
	local g = { material = Enum.Material.Foil }
	local s = 2.2
	local base = cf * CFrame.new(0, 7, 0)
	local function gb(size, x, y, z)
		box(hub, "Statue", size * s, base * CFrame.new(x * s, y * s, z * s), GOLD, g)
	end
	gb(Vector3.new(0.95, 2, 1), -0.5, 1, 0)
	gb(Vector3.new(0.95, 2, 1), 0.5, 1, 0)
	gb(Vector3.new(2, 2, 1), 0, 3, 0)
	gb(Vector3.new(0.95, 2, 0.95), -1.5, 3, 0)
	gb(Vector3.new(0.95, 2, 0.95), 1.5, 4.7, 0)
	gb(Vector3.new(1.25, 1.25, 1.25), 0, 4.65, 0)
	gb(Vector3.new(1.5, 0.35, 0.5), 1.5, 5.9, 0)
	gb(Vector3.new(1.2, 1.1, 0.9), 1.5, 6.6, 0)
end

-- benches and lamps on the plaza
for i = 1, BASES do
	local deg = spokeDeg(i)
	for _, side in { -1, 1 } do
		Decor.lamp(
			hub,
			(facingHub(HUB_RADIUS - 6, deg, HUB_TOP) * CFrame.new(side * 8, 0, 0)).Position,
			i % 2 == 0
		)
	end
end

-- Arena scene -----------------------------------------------------------------------------------------------------

local sandTop = HUB_TOP + 0.35
local function hpPlate(model, name, sub, hp, color, charge)
	V4.plate(model, {
		{ text = name, color = "#FFFFFF", h = 1.1 },
		{ text = sub, color = color, h = 0.8 },
		{
			bar = hp,
			color = if hp <= 0.25 then "#FF3B3B" elseif hp <= 0.5 then "#FFD23F" else "#3DDC84",
			back = "#14121C",
			h = 0.95,
		},
		{ text = charge, color = "#FFE23D", h = 0.7 },
	}, 1.2).Size =
		roblox.UDim2.fromScale(8.5, 4.4)
end
if SCENE ~= "boss" then
	-- Brr Brr Patapim's special: burning toast orbits Tralalero Tralala ("Burnt Orbit", hits twice)
	local a, b = polar(11, 200, sandTop), polar(11, 20, sandTop)
	local toast = V4.brainrot(
		"brr_brr_patapim",
		"Epic",
		"Normal",
		CFrame.lookAt(a, Vector3.new(b.X, a.Y, b.Z)),
		{ nameplate = false, scale = 1.5 }
	)
	hpPlate(toast, "Brr Brr Patapim", "Epic  Lv 21", 0.53, "#C98BFF", "SPECIAL!")
	local lamp = V4.brainrot(
		"tralalero_tralala",
		"Legendary",
		"Normal",
		CFrame.lookAt(b, Vector3.new(a.X, b.Y, a.Z)),
		{ nameplate = false, scale = 1.5 }
	)
	hpPlate(lamp, "Tralalero Tralala", "Legendary  Lv 18", 0.73, "#FFC04D", "special ready")
	for k = 0, if SCENE == "battle" then 9 else -1 do -- "idle" leaves the attack out (battle UI background)
		local ang = k * 36
		local r = 6.4
		local pos = b
			+ Vector3.new(
				math.cos(math.rad(ang)) * r,
				4.2 + math.sin(math.rad(ang)) * 2.4,
				math.sin(math.rad(ang)) * r
			)
		local o = CFrame.new(pos) * CFrame.Angles(math.rad(ang), math.rad(ang * 2), 0.4)
		box(world, "Toast", Vector3.new(1.5, 1.6, 0.4), o, "#6B3A17")
		neon(world, "ToastFire", Vector3.new(1.7, 0.5, 0.6), o * CFrame.new(0, 0.9, 0), "#FF8A1F")
		neon(
			world,
			"Trail",
			Vector3.new(0.5, 0.5, 2.2),
			CFrame.new(pos) * CFrame.Angles(0, math.rad(-ang), 0) * CFrame.new(0, 0, -1.8),
			"#FFC93A"
		)
	end
	V4.person(CFrame.lookAt(polar(18.5, 200, sandTop), Vector3.new(0, sandTop, 0)), 3, { arms = "up" })
	V4.person(CFrame.lookAt(polar(18.5, 20, sandTop), Vector3.new(0, sandTop, 0)), 7)
else
	local boss = V4.brainrot(
		"cappuccino_assassino",
		"Secret",
		"Dark",
		CFrame.lookAt(polar(3, 20, sandTop), polar(30, 205, sandTop)),
		{ nameplate = false, scale = 3.3 }
	)
	V4.plate(boss, {
		{ text = "GIANT DARK CAPPUCCINO ASSASSINO", color = "#FF5C5C", h = 1.6 },
		{ bar = 0.62, color = "#FF3B3B", back = "#14121C", h = 1.4 },
	}, 3).Size =
		roblox.UDim2.fromScale(26, 4.4)
	for i, id in
		{
			"brr_brr_patapim",
			"tung_tung_tung_sahur",
			"ballerina_cappuccina",
			"tralalero_tralala",
			"bombardiro_crocodilo",
			"brr_brr_patapim",
			"tung_tung_tung_sahur",
			"tralalero_tralala",
		}
	do
		local deg = 130 + i * 19
		local p = polar(16.5, deg, sandTop)
		V4.brainrot(
			id,
			"Rare",
			if i == 4 then "Gold" elseif i == 6 then "Rainbow" else "Normal",
			CFrame.lookAt(p, Vector3.new(0, sandTop, 0)),
			{ nameplate = false }
		)
		V4.person(
			CFrame.lookAt(polar(20.5, deg + 5, sandTop), Vector3.new(0, sandTop, 0)),
			i,
			{ arms = i % 3 == 0 and "up" or nil }
		)
	end
end
-- crowd in the stands
for t = 0, ARENA.tiers - 2 do
	for k = 0, 40 do
		local deg = k * 8.8 + t * 3
		local r = ARENA.wall + 0.9 + ARENA.tierWidth * (t + 0.5)
		if rng:NextNumber() < 0.34 and not atEntrance(deg, r, 8) then
			V4.person(
				facingHub(r + 0.3, deg, HUB_TOP + 3 + t * 2),
				k + t * 3,
				{ sit = rng:NextNumber() < 0.7, arms = rng:NextNumber() < 0.35 and "up" or nil }
			)
		end
	end
end
-- shoppers
for i, p in
	{
		{ 66, 116, true },
		{ 66, 124, false },
		{ 67, 303, false },
		{ 66, 296, true },
		{ 78, 34, false },
		{ 80, 326, false },
		{ 100, 15, false },
		{ 76, 152, false },
		{ 90, 206, false },
		{ 90, 214, false },
		{ 72, 268, false },
		{ 68, 60, false },
	}
do
	V4.person(facingHub(p[1], p[2], HUB_TOP), i, { arms = p[3] and "up" or nil })
end

-- Bases -------------------------------------------------------------------------------------------------------------

local function wall(origin, parent, accent, x0, z0, x1, z1, height)
	local h = height or WALL_H
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	local sx, sz = math.max(2, math.abs(x1 - x0)), math.max(2, math.abs(z1 - z0))
	box(
		parent,
		"Wall",
		Vector3.new(sx, h, sz),
		origin * CFrame.new(cx, FLOOR_TOP + h / 2, cz),
		Blocks.BUILDING,
		{ studs = true }
	)
	neon(
		parent,
		"Neon",
		Vector3.new(sx + 0.2, 0.5, sz + 0.2),
		origin * CFrame.new(cx, FLOOR_TOP + h - 0.6, cz),
		accent
	)
	box(
		parent,
		"Cap",
		Vector3.new(sx + 0.6, 0.8, sz + 0.6),
		origin * CFrame.new(cx, FLOOR_TOP + h + 0.4, cz),
		Blocks.BUILDING_DARK,
		{ studs = true }
	)
	local long, alongX = math.max(sx, sz), sx >= sz
	local n = math.floor(long / 9)
	for i = 1, n do
		local t = -long / 2 + (i - 0.5) * (long / n)
		box(
			parent,
			"Window",
			if alongX then Vector3.new(5, h * 0.42, sz + 0.25) else Vector3.new(sx + 0.25, h * 0.42, 5),
			origin
				* CFrame.new(
					if alongX then cx + t else cx,
					FLOOR_TOP + h * 0.55,
					if alongX then cz else cz + t
				),
			Blocks.WINDOW,
			{ material = Enum.Material.Glass }
		)
	end
end

-- Roll-down shutter across an opening. `closed` 0 (rolled up) .. 1 (down). `cf` = centre of the opening at floor level.
local function shutter(parent, cf, width, height, closed)
	local slat = 0.9
	box(parent, "ShutterDrum", Vector3.new(width, 1.8, 1.8), cf * CFrame.new(0, height - 0.4, 0), "#C9CDD6")
	local drop = (height - 1) * closed
	local n = math.floor(drop / slat)
	for i = 0, n - 1 do
		box(
			parent,
			"Slat",
			Vector3.new(width, slat, 0.7),
			cf * CFrame.new(0, height - 1 - (i + 0.5) * slat, 0),
			if i % 2 == 0 then "#DDE1E8" else "#BFC5D0"
		)
	end
	if n > 0 then
		neon(
			parent,
			"ShutterEdge",
			Vector3.new(width, 0.4, 0.9),
			cf * CFrame.new(0, height - 1 - n * slat, 0),
			"#FF3B3B"
		)
	end
end

local SLOTS = {}
for r, z in { -19, -4, 11, 26 } do
	for _, x in { -23, -11, 11, 23 } do
		-- 10 open at the start: rows 1 and 2, plus the inner pair of row 3
		table.insert(SLOTS, { x = x, z = z, open = r <= 2 or (r == 3 and math.abs(x) == 11) })
	end
end

local function base(index, opts)
	opts = opts or {}
	local deg = spokeDeg(index)
	local origin = facingHub(L.PLOT_RING_RADIUS, deg, 0)
	local accent = PLOT_COLORS[index]
	local model = Parts.folder(`Plot{index}`, world)
	local hw, hd, g = L.PLOT_WIDTH / 2, L.PLOT_DEPTH / 2, L.GATE.width / 2
	box(
		model,
		"Floor",
		Vector3.new(L.PLOT_WIDTH, 1, L.PLOT_DEPTH),
		origin * CFrame.new(0, FLOOR_TOP - 0.5, 0),
		"#5A5E66",
		{ studs = true }
	)
	wall(origin, model, accent, -hw, -hd, -g - 1.5, -hd)
	wall(origin, model, accent, g + 1.5, -hd, hw, -hd)
	wall(origin, model, accent, -hw, hd, hw, hd, WALL_H + 6)
	local exit = L.LANE_EXIT
	for _, side in { -1, 1 } do
		wall(origin, model, accent, side * hw, -hd, side * hw, exit.zMin)
		wall(origin, model, accent, side * hw, exit.zMax, side * hw, hd)
		shutter(
			model,
			origin
				* CFrame.new(side * hw, FLOOR_TOP, (exit.zMin + exit.zMax) / 2)
				* CFrame.Angles(0, math.rad(90), 0),
			9.6,
			10,
			opts.shutter or 0
		)
		box(
			model,
			"GatePillar",
			Vector3.new(3, WALL_H + 3, 3),
			origin * CFrame.new(side * (g + 1.5), FLOOR_TOP + (WALL_H + 3) / 2, -hd),
			Blocks.BUILDING_DARK,
			{ studs = true }
		)
		neon(
			model,
			"GateNeon",
			Vector3.new(0.4, WALL_H, 3.2),
			origin * CFrame.new(side * (g + 1.5) - side * 1.6, FLOOR_TOP + WALL_H / 2, -hd),
			accent
		)
	end
	local beam = box(
		model,
		"GateBeam",
		Vector3.new(L.GATE.width + 6, 3, 3),
		origin * CFrame.new(0, FLOOR_TOP + WALL_H + 1.5, -hd),
		Blocks.BUILDING_DARK,
		{ studs = true }
	)
	Blocks.surface(beam, Enum.NormalId.Front, { { text = opts.sign or "FREE BASE", color = "#FFFFFF" } })
	shutter(model, origin * CFrame.new(0, FLOOR_TOP, -hd), L.GATE.width, WALL_H, opts.shutter or 0)
	-- shutter button by the gate
	box(
		model,
		"ButtonPost",
		Vector3.new(1.2, 3, 1.2),
		origin * CFrame.new(10.5, FLOOR_TOP + 1.5, -38),
		Blocks.BUILDING_DARK
	)
	neon(
		model,
		"Button",
		Vector3.new(1.6, 0.6, 1.6),
		origin * CFrame.new(10.5, FLOOR_TOP + 3.3, -38),
		"#FF3B3B"
	)
	if opts.sign == "Your Base" then
		V4.label(
			(origin * CFrame.new(10.5, FLOOR_TOP + 6, -36)).Position,
			{ { text = "SHUTTER 60s", color = "#FF7A7A" } },
			6,
			1.1,
			120
		)
	end
	-- collector (left) and steal pad (right)
	local col = neon(
		model,
		"Collector",
		Vector3.new(8, 0.5, 5),
		origin * CFrame.new(-19, FLOOR_TOP + 0.25, -34),
		"#FFD23F"
	)
	local pad = origin * CFrame.new(21, FLOOR_TOP, -33)
	cyl(model, "StealPadRing", 10, 0.3, pad * CFrame.new(0, 0.15, 0), "#FFFFFF")
	cyl(model, "StealPad", 9, 0.4, pad * CFrame.new(0, 0.2, 0), "#FF4FD8", { material = Enum.Material.Neon })
	if opts.sign then
		Blocks.floating(col, {
			{ text = opts.cash or "$0", color = "#7CFF9B" },
			{ text = "COLLECT", color = "#FFFFFF", weight = 0.7 },
		}, 7, 1.4, 3.6, 120)
		V4.label(
			(pad * CFrame.new(0, 4, 0)).Position,
			{ { text = "STEAL PAD", color = "#FF8FE5" } },
			7,
			1.4,
			120
		)
	end
	for s, slot in SLOTS do
		local item = opts.brainrots and opts.brainrots[s]
		local rim = if item then V4.RARITY[item[2]].color elseif slot.open then accent else "#4A4D55"
		local c = origin * CFrame.new(slot.x, FLOOR_TOP, slot.z)
		cyl(
			model,
			"Pedestal",
			5,
			1.6,
			c * CFrame.new(0, 0.8, 0),
			if slot.open then "#D8D8DC" else "#6E717A",
			{ transparency = if slot.open then 0 else 0.5 }
		)
		cyl(
			model,
			"Rim",
			5.4,
			0.3,
			c * CFrame.new(0, 0.2, 0),
			rim,
			{ material = Enum.Material.Neon, transparency = if slot.open then 0.2 else 0.6 }
		)
		if not slot.open and opts.sign == "Your Base" then
			V4.label((c * CFrame.new(0, 4, 0)).Position, {
				{ text = "🔒 Rebirth", color = "#D9B3FF" },
				{ text = "or +4 pass", color = "#FFFFFF", weight = 0.8 },
			}, 6, 0.95, 120)
		end
		if item then
			V4.brainrot(
				item[1],
				item[2],
				item[3],
				c * CFrame.new(0, 1.6, 0),
				{ loyalty = item[4], parent = model }
			)
		end
	end
	return origin
end

local yours = base(1, {
	sign = "Your Base",
	cash = "$84.2K",
	brainrots = {
		{ "brr_brr_patapim", "Epic", "Normal", 0.92 },
		{ "tung_tung_tung_sahur", "Common", "Gold", 0.7 },
		{ "ballerina_cappuccina", "Rare", "Normal", 0.21 },
		{ "tralalero_tralala", "Legendary", "Normal", 0.55 },
		{ "bombardiro_crocodilo", "Uncommon", "Normal", 0.08 },
		{ "cappuccino_assassino", "Mythic", "Dark", 0.83 },
		{ "tung_tung_tung_sahur", "Uncommon", "Normal", 0.4 },
		{ "brr_brr_patapim", "Rare", "Rainbow", 1 },
		false,
		{ "ballerina_cappuccina", "Common", "Normal", 0.62 },
		{ "cappuccino_assassino", "Rare", "Normal", 0.34 },
	},
})
local raided = base(2, {
	sign = "BlockyBen's Base",
	cash = "$12.9K",
	shutter = 0.3,
	brainrots = {
		{ "tung_tung_tung_sahur", "Rare", "Normal" },
		{ "bombardiro_crocodilo", "Uncommon", "Normal" },
		false,
		{ "ballerina_cappuccina", "Epic", "Normal" },
		{ "brr_brr_patapim", "Common", "Normal" },
		{ "cappuccino_assassino", "Uncommon", "Normal" },
	},
})
local locked = base(3, {
	sign = "NovaKat's Base",
	cash = "$402K",
	shutter = 1,
	brainrots = {
		{ "tralalero_tralala", "Mythic", "Gold" },
		{ "brr_brr_patapim", "Legendary", "Normal" },
		{ "cappuccino_assassino", "Epic", "Normal" },
		{ "tung_tung_tung_sahur", "Rare", "Rainbow" },
	},
})
V4.label(
	(locked * CFrame.new(0, 21, -42)).Position,
	{ { text = "LOCKED 0:47", color = "#FF5C5C" } },
	14,
	3,
	300
)
for i = 4, BASES do
	base(i, { sign = if i % 4 == 0 then "FREE BASE" else nil })
end

-- the steal: a thief runs out of BlockyBen's gate carrying a Tralalero Tralala, the owner swings the bat behind them
do
	local thief = raided * CFrame.new(3, 0.5, -54)
	V4.person(thief * CFrame.Angles(0, 0, 0), 5, { arms = "up" })
	local carried = V4.brainrot(
		"tralalero_tralala",
		"Legendary",
		"Normal",
		thief * CFrame.new(0, 6, 0) * CFrame.Angles(0, 0, math.rad(8)),
		{ nameplate = false, scale = 0.9 }
	)
	V4.plate(carried, {
		{ text = "STOLEN!  0:32", color = "#FF5C5C", h = 1.2 },
		{ text = "Tralalero Tralala", color = "#FFFFFF", h = 0.9 },
		{ text = "Legendary", color = "#FFB21E", h = 0.8 },
	}, 0.8).Size =
		roblox.UDim2.fromScale(8, 3.4)
	local owner = raided * CFrame.new(-2.5, FLOOR_TOP, -44.5)
	V4.person(owner, 0, { arms = "up" })
	local bat = owner * CFrame.new(1.5, 5.6, -0.3) * CFrame.Angles(math.rad(-35), 0, math.rad(-12))
	cyl(world, "BatHandle", 0.35, 2.2, bat * CFrame.new(0, 1, 0), "#7A4E26")
	cyl(world, "BatBarrel", 0.8, 3, bat * CFrame.new(0, 3.4, 0), "#B07A45")
end

-- the owner feeding at their own base
V4.person(yours * CFrame.new(-17, FLOOR_TOP, -12) * CFrame.Angles(0, math.rad(130), 0), 8)

-- Night ghosts: drawn only for night shots (the NightOnly attribute; world.js skips them by day)
local ghosts = Parts.folder("Ghosts", world)
for i = 1, 16 do
	local deg = i * 47
	local r = 66 + (i * 37) % 90
	local c = facingHub(r, deg, 7 + (i % 4) * 2.5) * CFrame.Angles(0, i, 0)
	local o = { transparency = 0.35 }
	box(ghosts, "GhostBody", Vector3.new(3, 3.4, 2.4), c, "#DDE6FF", o)
	box(ghosts, "GhostHead", Vector3.new(2.6, 1.2, 2.1), c * CFrame.new(0, 2.2, 0), "#DDE6FF", o)
	for x = -1, 1 do
		box(
			ghosts,
			"GhostTail",
			Vector3.new(0.8, 1.2 + (x + 1) * 0.3, 2),
			c * CFrame.new(x, -2.2, 0),
			"#DDE6FF",
			o
		)
	end
	for _, side in { -1, 1 } do
		box(ghosts, "GhostEye", Vector3.new(0.5, 0.8, 0.1), c * CFrame.new(side * 0.6, 0.7, -1.3), "#1A1030")
	end
end

for _, part in ghosts:GetChildren() do
	part:SetAttribute("NightOnly", true)
end

print(Runtime.dump({
	plotOrigin = Runtime.comps(yours),
	raidedBase = Runtime.comps(raided),
	lockedBase = Runtime.comps(locked),
	mapLabels = {
		{ text = "Colosseum", color = "#FFD23F", pos = { 0, 0, 0 } },
		{ text = "Food Shop", color = "#FF9A1F", pos = { polar(90, 30).X, 0, polar(90, 30).Z + 14 } },
		{ text = "Leaderboards", color = "#FFD23F", pos = { 0, 0, 100 } },
		{ text = "Index", color = "#7CFF9B", pos = { polar(92, 150).X, 0, polar(92, 150).Z + 12 } },
		{ text = "Weekly #1", color = "#FFC52E", pos = { -84, 0, 10 } },
		{ text = "Trade Zone", color = "#7CE0FF", pos = { polar(90, 210).X, 0, polar(90, 210).Z - 12 } },
		{ text = "Rebirth", color = "#D9B3FF", pos = { 0, 0, -101 } },
		{ text = "Gadget Shop", color = "#7CE0FF", pos = { polar(90, 330).X, 0, polar(90, 330).Z - 12 } },
	},
}))
