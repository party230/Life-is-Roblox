--!strict
-- Builds the map from Config.Layout (D38, D41): blue studded baseplate, a meadow ring with 12 spoke paths, decor and
-- landmarks, the central hub (World/Hub), and 12 bases in a ring with their gates facing the hub.
--
-- Each base Model ("Plot1".., attribute Index) contains: Floor, Walls (gate and side exits, each with a rolled-up
-- shutter), Pedestals/Slot1..Slot16 (attribute Slot, child Rim), Collector (+ "$" label), StealPad, ShutterButton,
-- the gate beam sign, and a Brainrots folder. The shutter and steal pad work from build step 3.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Parts = require(ReplicatedStorage.Shared.World.Parts)
local Plots = require(ReplicatedStorage.Shared.Logic.Plots)

local Blocks = require(script.Parent.Blocks)
local Decor = require(script.Parent.Decor)
local Hub = require(script.Parent.Hub)

local Builder = {}

local L = Config.Layout
local FLOOR_TOP = L.FLOOR_TOP
local box, cyl, neon = Blocks.box, Blocks.cyl, Blocks.neon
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

export type PlotRefs = {
	index: number,
	accent: string, -- the base's own colour (hex)
	model: Model,
	origin: CFrame, -- plot centre at ground level, LookVector toward the hub
	pedestals: { BasePart },
	lockLabels: { [number]: BillboardGui }, -- by slot, for the pedestals that start locked
	collector: BasePart,
	collectorLabel: TextLabel,
	brainrots: Folder,
	signLabel: TextLabel,
}

export type HubRefs = Hub.HubRefs

local hubRefs: HubRefs? = nil

function Builder.plotOrigin(index: number): CFrame
	local pose = Plots.pose(index)
	return CFrame.new(pose.x, 0, pose.z) * CFrame.Angles(0, pose.yaw, 0)
end

function Builder.at(origin: CFrame, x: number, y: number, z: number): CFrame
	return origin * CFrame.new(x, y, z)
end

-- Ground, spokes, decor -----------------------------------------------------------------------------------

local function spokeDeg(i: number): number
	return L.PLOT_FIRST_ANGLE_DEG + (i - 1) * 360 / Config.Game.PLOT_COUNT
end

-- True if a ground point is clear of the spoke paths (for scattering decor).
local function offSpokes(p: Vector3): boolean
	local deg = math.deg(math.atan2(p.Z, p.X))
	for i = 1, Config.Game.PLOT_COUNT do
		local d = math.abs(((deg - spokeDeg(i) + 180) % 360) - 180)
		if math.rad(d) * p.Magnitude < L.SPOKE_WIDTH / 2 + 7 then
			return false
		end
	end
	return true
end

local function buildGround(world: Folder)
	local mapSize = L.MAP_RADIUS * 2
	box(
		world,
		"Baseplate",
		Vector3.new(mapSize, 2, mapSize),
		CFrame.new(0, -1, 0),
		Blocks.FLOOR_BLUE,
		{ studs = true }
	)
	cyl(
		world,
		"Meadow",
		(L.RING_ROAD_RADIUS - 6) * 2,
		0.3,
		CFrame.new(0, 0.15, 0),
		Blocks.MEADOW,
		{ studs = true }
	)
	cyl(world, "RingRoad", (L.RING_ROAD_RADIUS + 6) * 2, 0.2, CFrame.new(0, 0.1, 0), Blocks.PATH_GREY, {
		studs = true,
	})
	local props = Parts.folder("Props", world)
	for i = 1, Config.Game.PLOT_COUNT do
		local deg = spokeDeg(i)
		local r0, r1 = L.HUB_RADIUS - 2, L.GATE_RADIUS
		box(
			world,
			`Spoke{i}`,
			Vector3.new(L.SPOKE_WIDTH, 0.5, r1 - r0),
			Blocks.facingHub((r0 + r1) / 2, deg, 0.25),
			Blocks.PATH_GREY,
			{ studs = true }
		)
		local k = 0
		for r = r0 + 14, r1 - 10, 26 do
			k += 1
			for _, side in { -1, 1 } do
				local pos = (Blocks.facingHub(r, deg, 0) * CFrame.new(side * (L.SPOKE_WIDTH / 2 + 1.5), 0, 0)).Position
				Decor.lamp(props, pos, k % 2 == 0)
			end
		end
		-- the meadow sector between this spoke and the previous one
		local mid = deg - 180 / Config.Game.PLOT_COUNT
		Decor.sector(props, i, mid, L.HUB_RADIUS, L.RING_ROAD_RADIUS, offSpokes)
		for _, side in { -1, 1 } do
			Decor.bench(
				props,
				Blocks.facingHub(L.HUB_RADIUS + 40, deg, 0)
					* CFrame.new(side * (L.SPOKE_WIDTH / 2 + 5), 0, 0)
					* CFrame.Angles(0, math.rad(-90 * side), 0)
			)
		end
	end
	Decor.treeLine(props, L.MAP_RADIUS)
end

-- Bases -----------------------------------------------------------------------------------------------------

-- Dark blocky wall segment with a neon strip along the top and black windows on the long side.
local function wall(
	origin: CFrame,
	parent: Instance,
	accent: string,
	x0: number,
	z0: number,
	x1: number,
	z1: number,
	height: number?
)
	local h = height or L.WALL_HEIGHT
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	local sx, sz = math.max(2, math.abs(x1 - x0)), math.max(2, math.abs(z1 - z0))
	box(
		parent,
		"Wall",
		Vector3.new(sx, h, sz),
		origin * CFrame.new(cx, FLOOR_TOP + h / 2, cz),
		Blocks.BUILDING,
		{
			studs = true,
		}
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
		{
			studs = true,
		}
	)
	local long = math.max(sx, sz)
	local alongX = sx >= sz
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
			{ material = Enum.Material.Glass, canCollide = false }
		)
	end
end

-- The drum of a rolled-up shutter across an opening. `cf` = middle of the opening at floor level.
local function shutterDrum(parent: Instance, cf: CFrame, width: number, height: number)
	box(parent, "ShutterDrum", Vector3.new(width, 1.8, 1.8), cf * CFrame.new(0, height - 0.4, 0), "#C9CDD6", {
		canCollide = false,
	})
end

local function buildPlot(index: number, world: Folder): PlotRefs
	local origin = Builder.plotOrigin(index)
	local accent = PLOT_COLORS[(index - 1) % #PLOT_COLORS + 1]
	local model = Instance.new("Model")
	model.Name = `Plot{index}`
	model:SetAttribute("Index", index)
	local hw, hd = L.PLOT_WIDTH / 2, L.PLOT_DEPTH / 2

	box(
		model,
		"Floor",
		Vector3.new(L.PLOT_WIDTH, 1, L.PLOT_DEPTH),
		origin * CFrame.new(0, FLOOR_TOP - 0.5, 0),
		"#5A5E66",
		{
			studs = true,
		}
	)
	local walls = Parts.folder("Walls", model)
	local g = L.GATE.width / 2
	wall(origin, walls, accent, -hw, -hd, -g - 1.5, -hd)
	wall(origin, walls, accent, g + 1.5, -hd, hw, -hd)
	wall(origin, walls, accent, -hw, hd, hw, hd, L.WALL_HEIGHT + 6)
	local exit = L.LANE_EXIT
	for _, side in { -1, 1 } do
		wall(origin, walls, accent, side * hw, -hd, side * hw, exit.zMin)
		wall(origin, walls, accent, side * hw, exit.zMax, side * hw, hd)
		shutterDrum(
			walls,
			origin
				* CFrame.new(side * hw, FLOOR_TOP, (exit.zMin + exit.zMax) / 2)
				* CFrame.Angles(0, math.rad(90), 0),
			exit.zMax - exit.zMin - 0.4,
			10
		)
		for _, z in { exit.zMin, exit.zMax } do
			neon(
				walls,
				"ExitFrame",
				Vector3.new(0.6, 9, 0.6),
				origin * CFrame.new(side * hw, FLOOR_TOP + 4.5, z),
				"#FF7A2E"
			)
		end
		box(
			walls,
			"GatePillar",
			Vector3.new(3, L.WALL_HEIGHT + 3, 3),
			origin * CFrame.new(side * (g + 1.5), FLOOR_TOP + (L.WALL_HEIGHT + 3) / 2, -hd),
			Blocks.BUILDING_DARK,
			{
				studs = true,
			}
		)
		neon(
			walls,
			"GateNeon",
			Vector3.new(0.4, L.WALL_HEIGHT, 3.2),
			origin * CFrame.new(side * (g + 1.5) - side * 1.6, FLOOR_TOP + L.WALL_HEIGHT / 2, -hd),
			accent
		)
	end
	local beam = box(
		walls,
		"GateBeam",
		Vector3.new(L.GATE.width + 6, 3, 3),
		origin * CFrame.new(0, FLOOR_TOP + L.WALL_HEIGHT + 1.5, -hd),
		Blocks.BUILDING_DARK,
		{
			studs = true,
		}
	)
	local signLabel =
		Blocks.surface(beam, Enum.NormalId.Front, { { text = "FREE BASE", color = "#FFFFFF" } })[1]

	shutterDrum(walls, origin * CFrame.new(0, FLOOR_TOP, -hd), L.GATE.width, L.WALL_HEIGHT)

	-- shutter button by the gate, steal pad on the right
	local sb = L.SHUTTER_BUTTON
	box(
		model,
		"ButtonPost",
		Vector3.new(1.2, 3, 1.2),
		origin * CFrame.new(sb.x, FLOOR_TOP + 1.5, sb.z),
		Blocks.BUILDING_DARK
	)
	neon(
		model,
		"ShutterButton",
		Vector3.new(1.6, 0.6, 1.6),
		origin * CFrame.new(sb.x, FLOOR_TOP + 3.3, sb.z),
		"#FF3B3B"
	)
	local sp = L.STEAL_PAD
	local pad = origin * CFrame.new(sp.x, FLOOR_TOP, sp.z)
	cyl(model, "StealPadRing", sp.diameter + 1, 0.3, pad * CFrame.new(0, 0.15, 0), "#FFFFFF")
	local stealPad = cyl(model, "StealPad", sp.diameter, 0.4, pad * CFrame.new(0, 0.2, 0), "#FF4FD8", {
		material = Enum.Material.Neon,
	})
	Blocks.floating(stealPad, {
		{ text = "STEAL PAD", color = "#FF8FE5" },
		{ text = "coming soon", color = "#FFFFFF", weight = 0.55 },
	}, 7, 1.3, 4, 70)

	-- pedestals: round, with a neon rim in the occupant's rarity colour
	local pedFolder = Parts.folder("Pedestals", model)
	local pedestals: { BasePart } = {}
	local lockLabels: { [number]: BillboardGui } = {}
	for slot, def in L.SLOTS do
		local p = cyl(
			pedFolder,
			`Slot{slot}`,
			L.PEDESTAL_SIZE,
			L.PEDESTAL_HEIGHT,
			origin * CFrame.new(def.x, FLOOR_TOP + L.PEDESTAL_HEIGHT / 2, def.z),
			"#D8D8DC"
		)
		p:SetAttribute("Slot", slot)
		cyl(
			p,
			"Rim",
			L.PEDESTAL_SIZE + 0.4,
			0.3,
			origin * CFrame.new(def.x, FLOOR_TOP + 0.2, def.z),
			accent,
			{ material = Enum.Material.Neon, canCollide = false }
		)
		if slot > Config.Game.START_SLOTS then
			-- short range: you read these inside a base, not across the map
			lockLabels[slot] = Blocks.floating(p, {
				{ text = "🔒 Rebirth", color = "#D9B3FF" },
				{ text = `or +{Config.Products.EXTRA_PEDESTALS} pass`, color = "#FFFFFF", weight = 0.8 },
			}, 6, 0.95, 3.2, 45)
		end
		pedestals[slot] = p
	end

	local cc = L.COLLECTOR
	local collector = neon(
		model,
		"Collector",
		Vector3.new(cc.width, 0.5, cc.depth),
		origin * CFrame.new(cc.x, FLOOR_TOP + 0.25, cc.z),
		"#FFD23F"
	)
	collector.CanCollide = true
	local _, collectorLabels = Blocks.floating(collector, {
		{ text = "$0", color = "#7CFF9B" },
		{ text = "COLLECT", color = "#FFFFFF", weight = 0.7 },
	}, 7, 1.4, 3.6, 120)

	local brainrots = Parts.folder("Brainrots", model)
	model.PrimaryPart = model:FindFirstChild("Floor") :: BasePart
	model.Parent = world

	local refs: PlotRefs = {
		index = index,
		accent = accent,
		model = model,
		origin = origin,
		pedestals = pedestals,
		lockLabels = lockLabels,
		collector = collector,
		collectorLabel = collectorLabels[1],
		brainrots = brainrots,
		signLabel = signLabel,
	}
	Builder.showPedestals(refs, Config.Game.START_SLOTS)
	return refs
end

-- Escape lanes: obby tiles + a jump pad in an arc between each pair of neighbouring bases' side exits.
local LANE_COLORS = { "#FF4F7B", "#FFD23F", "#2CC764", "#8B5CF6", "#FF7A2E", "#1FC1C1" }
local function buildLanes(world: Folder)
	local lanes = Parts.folder("EscapeLanes", world)
	local laneRadius = L.PLOT_RING_RADIUS - L.LANE_INSET
	local exitDeg = math.deg((L.PLOT_WIDTH / 2 + 2) / laneRadius)
	for i = 1, Config.Game.PLOT_COUNT do
		local a0, a1 = spokeDeg(i) + exitDeg, spokeDeg(i) + 360 / Config.Game.PLOT_COUNT - exitDeg
		local n = 9
		for k = 0, n - 1 do
			local a = a0 + (k + 0.5) * (a1 - a0) / n
			local cf = Blocks.facingHub(
				laneRadius + (if k % 2 == 0 then 1.5 else -1.5),
				a,
				FLOOR_TOP + 0.5 + (k % 3) * 1.2
			)
			box(
				lanes,
				`LaneBlock{i}_{k}`,
				Vector3.new(7, 1, 5),
				cf,
				LANE_COLORS[(k + i) % #LANE_COLORS + 1],
				{
					studs = true,
				}
			)
		end
		local mid = Blocks.facingHub(laneRadius, (a0 + a1) / 2, FLOOR_TOP + 2.6)
		neon(lanes, `JumpPad{i}`, Vector3.new(4, 0.3, 4), mid * CFrame.new(0, 0.7, 0), "#7CFF9B")
	end
end

-- Builds everything once. Returns refs by plot index.
function Builder.build(): { [number]: PlotRefs }
	local existing = workspace:FindFirstChild("World")
	if existing then
		existing:Destroy()
	end
	local world = Parts.folder("World", workspace)
	buildGround(world)
	hubRefs = Hub.build(world)
	buildLanes(world)
	local plots: { [number]: PlotRefs } = {}
	for i = 1, Config.Game.PLOT_COUNT do
		plots[i] = buildPlot(i, world)
	end
	return plots
end

function Builder.hub(): HubRefs
	return hubRefs :: HubRefs
end

-- Top centre of a pedestal; brainrots face the plot front (gate).
function Builder.pedestalTop(refs: PlotRefs, slot: number): CFrame
	local def = L.SLOTS[slot]
	return Builder.at(refs.origin, def.x, FLOOR_TOP + L.PEDESTAL_HEIGHT, def.z)
end

function Builder.spawnCFrame(refs: PlotRefs): CFrame
	return Builder.at(refs.origin, L.SPAWN.x, FLOOR_TOP + 3, L.SPAWN.z)
end

-- Just outside the gate, facing the hub (runaways leave this way).
function Builder.gateCFrame(refs: PlotRefs): CFrame
	return Builder.at(refs.origin, 0, FLOOR_TOP, L.GATE.z - 4)
end

-- Shows the first `unlocked` pedestals as open (white, rim in `rimColor` or the base's colour) and the rest as locked.
-- `rimColor(slot)` = hex of what stands there, nil when empty.
function Builder.showPedestals(refs: PlotRefs, unlocked: number, rimColor: ((slot: number) -> string?)?)
	for slot, p in refs.pedestals do
		local open = slot <= unlocked
		p.Color = Color3.fromHex(if open then "#D8D8DC" else "#6E717A")
		p.Transparency = if open then 0 else 0.5
		local rim = p:FindFirstChild("Rim") :: BasePart
		local occupant = if rimColor then rimColor(slot) else nil
		rim.Color = Color3.fromHex(if open then occupant or refs.accent else "#4A4D55")
		rim.Transparency = if open then 0.2 else 0.6
		local label = refs.lockLabels[slot]
		if label then
			label.Enabled = not open
		end
	end
end

return Builder
