--!strict
-- The central hub (D41): a plaza with the colosseum in the middle, the conveyor looping it (portal, two buy points),
-- and the shops, boards, trade zone, rebirth fountain and champion statue round the edge. Returns the refs services
-- need. Places whose feature arrives in a later build step are labelled "coming soon".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Belt = require(ReplicatedStorage.Shared.Logic.Belt)
local BeltTrack = require(ReplicatedStorage.Shared.World.BeltTrack)
local Config = require(ReplicatedStorage.Shared.Config)
local Parts = require(ReplicatedStorage.Shared.World.Parts)

local Blocks = require(script.Parent.Blocks)
local Colosseum = require(script.Parent.Colosseum)
local Decor = require(script.Parent.Decor)

local Hub = {}

export type HubRefs = {
	model: Folder,
	beltItems: Folder, -- brainrots on the conveyor live here
	announceGui: BillboardGui, -- server-wide rare spawn banner over the portal (disabled when idle)
	announceLabels: { TextLabel },
	alarms: { BasePart }, -- red alarm lamps on the portal (dark when idle)
	alarmSound: Sound,
	foodCounter: BasePart,
}

local L = Config.Layout
local TOP = L.HUB_TOP
local BELT = L.BELT
local box, cyl, ball, neon, facingHub = Blocks.box, Blocks.cyl, Blocks.ball, Blocks.neon, Blocks.facingHub
local GOLD = Blocks.GOLD
local WOOD: Blocks.Opts = { material = Enum.Material.WoodPlanks }
local NEON: Blocks.Opts = { material = Enum.Material.Neon, canCollide = false }
local SOON: Blocks.Line = { text = "coming soon", color = "#FFFFFF", weight = 0.55 }

Hub.ALARM_IDLE = "#5A1212"
Hub.ALARM_ON = "#FF2A2A"

-- Conveyor ---------------------------------------------------------------------------------------------------

local function belt(folder: Folder)
	local step = Belt.length() / BELT.segments
	local len = 2 * (BELT.radius + BELT.width / 2) * math.tan(math.pi / BELT.segments) + 0.05
	for k = 0, BELT.segments - 1 do
		box(
			folder,
			"Belt",
			Vector3.new(BELT.width, 1, len),
			BeltTrack.cframe((k + 0.5) * step) * CFrame.new(0, -0.5, 0),
			Blocks.CARPET_RED,
			{ studs = true }
		)
	end
end

-- The portal straddles the belt: new brainrots step out of it, and unsold ones walk back in after a lap.
local function portal(folder: Folder): (BillboardGui, { TextLabel }, { BasePart }, Sound)
	local cf = BeltTrack.cframe(0) * CFrame.new(0, TOP - BeltTrack.TOP, 0)
	box(folder, "PortalTop", Vector3.new(20, 3, 4), cf * CFrame.new(0, 17.5, 0), Blocks.BUILDING_DARK, {
		studs = true,
	})
	local alarms: { BasePart } = {}
	for _, side in { -1, 1 } do
		box(
			folder,
			"PortalPillar",
			Vector3.new(3.4, 16, 4),
			cf * CFrame.new(side * 8, 8, 0),
			Blocks.BUILDING_DARK,
			{ studs = true }
		)
		neon(folder, "PortalNeon", Vector3.new(0.5, 15, 4.3), cf * CFrame.new(side * 6.2, 8, 0), "#B15CFF")
		local alarm = ball(folder, "Alarm", 2, cf * CFrame.new(side * 8, 20, 0), Hub.ALARM_IDLE, {
			canCollide = false,
		})
		local lamp = Blocks.light(alarm, Hub.ALARM_ON, 40, 4)
		lamp.Enabled = false
		table.insert(alarms, alarm)
	end
	local disc = cyl(
		folder,
		"PortalDisc",
		13,
		0.5,
		cf * CFrame.new(0, 7.6, 0) * CFrame.Angles(math.rad(90), 0, 0),
		"#8A3CFF",
		NEON
	)
	local swirl = Instance.new("ParticleEmitter")
	swirl.Color = ColorSequence.new(Color3.fromRGB(200, 150, 255))
	swirl.LightEmission = 1
	swirl.Rate = 30
	swirl.Lifetime = NumberRange.new(0.6, 1.2)
	swirl.Speed = NumberRange.new(1, 3)
	swirl.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
	swirl.Parent = disc
	Blocks.light(disc, "#AA6EFF", 30, 3)
	local sign =
		box(folder, "PortalSign", Vector3.new(20, 4.4, 0.6), cf * CFrame.new(0, 22, 0), Blocks.WINDOW)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Blocks.surface(
			sign,
			face,
			{ { text = `NEW BRAINROT EVERY {Config.Shop.SPAWN_SECONDS} SECONDS`, color = "#FFFFFF" } }
		)
	end
	local gui, labels = Blocks.sign(folder, (cf * CFrame.new(0, 32, 0)).Position, {
		{ text = "SECRET SPAWNED!", color = "#FFFFFF" },
		{ text = "", color = "#FFFFFF", weight = 0.7 },
	}, 28, 3, 600)
	gui.Name = "Announcement"
	gui.Enabled = false
	local sound = Instance.new("Sound")
	sound.Name = "Alarm"
	sound.SoundId = "rbxasset://sounds/electronicpingshort.wav" -- ships with Roblox
	sound.Volume = 0.8
	sound.RollOffMaxDistance = 400
	sound.Parent = disc
	return gui, labels, alarms, sound
end

-- An arch over the belt and a green pad on each side.
local function buyPoint(folder: Folder, deg: number)
	local cf = BeltTrack.cframe(Belt.distAt(deg))
	for _, side in { -1, 1 } do
		box(
			folder,
			"BuyPost",
			Vector3.new(1.4, 11, 1.4),
			cf * CFrame.new(side * 6.4, 4.5, 0),
			"#FFFFFF",
			{ studs = true }
		)
		local pad = cf * CFrame.new(side * 9.6, TOP - BeltTrack.TOP, 0)
		box(folder, "BuyPadEdge", Vector3.new(8, 0.2, 12), pad * CFrame.new(0, 0.1, 0), "#FFFFFF")
		neon(folder, "BuyPad", Vector3.new(7, 0.3, 11), pad * CFrame.new(0, 0.15, 0), "#3DDC84")
	end
	local beam = box(folder, "BuyBeam", Vector3.new(15.6, 3.4, 1.8), cf * CFrame.new(0, 11.4, 0), "#2BB673", {
		studs = true,
	})
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Blocks.surface(beam, face, { { text = "BUY HERE", color = "#FFFFFF" } })
	end
	for _, z in { -5.6, 5.6 } do
		neon(folder, "BuyLine", Vector3.new(BELT.width, 0.1, 0.8), cf * CFrame.new(0, 0.05, z), "#FFD23F")
	end
end

-- Shops ------------------------------------------------------------------------------------------------------

-- Stall with a striped awning, goods on the counter and a merchant. Returns the counter (prompt host).
local function stall(
	folder: Folder,
	name: string,
	place: { deg: number, radius: number },
	lines: { Blocks.Line },
	awning: string,
	hat: string,
	goods: (parent: Instance, top: CFrame) -> ()
): BasePart
	local m = Instance.new("Model")
	m.Name = name
	local cf = facingHub(place.radius, place.deg, TOP)
	local function p(n: string, size: Vector3, offset: CFrame, color: string, opts: Blocks.Opts?): Part
		return box(m, n, size, cf * offset, color, opts)
	end
	p("Platform", Vector3.new(24, 1.6, 14), CFrame.new(0, 0.8, 1.5), "#9E9EA3", { studs = true })
	p("Step", Vector3.new(24, 0.8, 2), CFrame.new(0, 0.4, -6.5), "#B4B4B8", { studs = true })
	local counter = p("Counter", Vector3.new(18, 3, 2.4), CFrame.new(0, 3.1, -1), "#8A5A2E", WOOD)
	p("CounterTop", Vector3.new(18.6, 0.5, 3), CFrame.new(0, 4.85, -1), "#A9743F", WOOD)
	for _, x in { -8.8, 8.8 } do
		for _, z in { -2, 5 } do
			p("Post", Vector3.new(0.8, 9.5, 0.8), CFrame.new(x, 6.35, z), "#6B4423", WOOD)
		end
	end
	p("Roof", Vector3.new(19, 0.6, 8.4), CFrame.new(0, 11.3, 1.5), "#6B4423", WOOD)
	for i = 0, 8 do
		p(
			`Awning{i}`,
			Vector3.new(19.4 / 9, 0.5, 4.6),
			CFrame.new(-9.7 + 19.4 / 18 + i * 19.4 / 9, 10.5, -3.4) * CFrame.Angles(math.rad(-22), 0, 0),
			if i % 2 == 0 then awning else "#FFFFFF"
		)
	end
	goods(m, cf * CFrame.new(0, 5.1, -1.2))
	-- merchant
	local npc = Instance.new("Model")
	npc.Name = "Merchant"
	local torso = box(npc, "Torso", Vector3.new(2, 2, 1), cf * CFrame.new(0, 6, 2), "#C98A55")
	for _, x in { -1.5, 1.5 } do
		box(npc, "Arm", Vector3.new(1, 2, 1), cf * CFrame.new(x, 6, 2), "#D9A066")
	end
	box(npc, "Legs", Vector3.new(2, 3.4, 1), cf * CFrame.new(0, 3.3, 2), "#2B3A67")
	local head = box(npc, "Head", Vector3.new(2, 1.2, 1.2), cf * CFrame.new(0, 7.6, 2), "#D9A066")
	box(npc, "Hat", Vector3.new(2.3, 0.9, 1.5), cf * CFrame.new(0, 8.6, 2), hat)
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = head
	local humanoid = Instance.new("Humanoid")
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = npc
	npc.PrimaryPart = torso
	npc.Parent = m
	Blocks.sign(m, (cf * CFrame.new(0, 16, 0)).Position, lines, 15, 3.4)
	m.Parent = folder
	return counter
end

local function foodGoods(m: Instance, c: CFrame)
	cyl(m, "Pizza", 3, 0.3, c * CFrame.new(-6, 0.2, 0), "#FFC94A")
	cyl(m, "Sauce", 2.4, 0.34, c * CFrame.new(-6, 0.22, 0), "#D9442B")
	cyl(m, "Bowl", 2.4, 1.2, c * CFrame.new(-2, 0.6, 0), "#FFFFFF")
	cyl(m, "Pasta", 2, 0.5, c * CFrame.new(-2, 1.3, 0), "#F2D06B")
	for k, color in { "#FFB3C7", "#B6F0B0", "#FFF1B5" } do
		ball(m, "Gelato", 1.3, c * CFrame.new(2, 0.6 + (k - 1) * 1.1, 0), color)
	end
	cyl(m, "GoldPlate", 3.4, 0.3, c * CFrame.new(6, 0.2, 0), GOLD)
	box(m, "Roast", Vector3.new(2, 1.2, 1.4), c * CFrame.new(6, 0.9, 0), GOLD)
end

-- Loyalty scanner, shutter remote, padlock (sold from build step 3).
local function gadgetGoods(m: Instance, c: CFrame)
	box(m, "Scanner", Vector3.new(1.2, 2.4, 0.6), c * CFrame.new(-5.5, 1.2, 0), "#2B2E35")
	neon(m, "ScannerScreen", Vector3.new(0.9, 1.1, 0.1), c * CFrame.new(-5.5, 1.6, -0.35), "#5CFF9B")
	box(m, "Remote", Vector3.new(2, 0.6, 1.2), c * CFrame.new(-1, 0.3, 0), "#E6E9EE")
	neon(m, "RemoteButton", Vector3.new(0.8, 0.3, 0.8), c * CFrame.new(-1, 0.7, 0), "#FF3B3B")
	box(m, "Padlock", Vector3.new(2.2, 1.9, 0.9), c * CFrame.new(4.5, 0.95, 0), GOLD)
	box(m, "Shackle", Vector3.new(1.4, 1.2, 0.4), c * CFrame.new(4.5, 2.4, 0), "#B4B4B8")
end

-- Boards and landmarks ------------------------------------------------------------------------------------------

local function leaderboards(folder: Folder)
	local cf = facingHub(L.LEADERBOARDS.radius, L.LEADERBOARDS.deg, TOP)
	for k, title in { "TOP CASH", "RANKED WEEK", "MOST STEALS" } do
		local b = cf * CFrame.new((k - 2) * 12.5, 0, 0)
		for _, x in { -4.6, 4.6 } do
			box(folder, "BoardPost", Vector3.new(1, 13, 1), b * CFrame.new(x, 6.5, 0.6), Blocks.BUILDING_DARK)
		end
		local board = box(folder, "Leaderboard", Vector3.new(11, 12, 0.6), b * CFrame.new(0, 9, 0), "#1B1D24")
		board:SetAttribute("Board", title)
		neon(
			folder,
			"BoardTrim",
			Vector3.new(11.4, 0.4, 0.8),
			b * CFrame.new(0, 15.1, 0),
			if k == 2 then "#FF4F7B" else GOLD
		)
		local lines: { Blocks.Line } = { { text = title, color = GOLD, weight = 1.5 } }
		for i = 1, 4 do
			table.insert(lines, { text = `{i}. ---`, color = "#FFFFFF" })
		end
		Blocks.surface(board, Enum.NormalId.Front, lines)
	end
	Blocks.sign(
		folder,
		(cf * CFrame.new(0, 19.5, 0)).Position,
		{ { text = "Leaderboards", color = GOLD }, SOON },
		15,
		3
	)
end

-- One row per rarity, one tile per brainrot. Everything is dark until collecting works (build step 5).
local function indexBoard(folder: Folder)
	local cf = facingHub(L.INDEX_BOARD.radius, L.INDEX_BOARD.deg, TOP)
	for _, x in { -11, 11 } do
		box(folder, "IndexPost", Vector3.new(1.4, 12, 1.4), cf * CFrame.new(x, 6, 1), Blocks.BUILDING_DARK)
	end
	box(folder, "IndexBoard", Vector3.new(26, 17, 0.8), cf * CFrame.new(0, 11, 0), "#1B1D24")
	neon(folder, "IndexTrim", Vector3.new(26.4, 0.4, 1), cf * CFrame.new(0, 19.7, 0), "#7CFF9B")
	local columns = #Config.Species.list
	for r, rarity in Config.Rarities.list do
		local rim = Color3.fromHex(rarity.color)
		local dimmed = "#" .. Color3.new(rim.R * 0.6, rim.G * 0.6, rim.B * 0.6):ToHex()
		for c = 1, columns do
			local tile = cf * CFrame.new((c - (columns + 1) / 2) * 3.9, 19 - r * 2.25, -0.5)
			neon(folder, "Tile", Vector3.new(3.4, 1.9, 0.2), tile, dimmed)
			neon(folder, "TileIn", Vector3.new(3, 1.5, 0.3), tile, "#16181D")
		end
	end
	Blocks.sign(
		folder,
		(cf * CFrame.new(0, 24, 0)).Position,
		{ { text = "Index", color = "#7CFF9B" }, SOON },
		11,
		3
	)
end

local function tradeZone(folder: Folder)
	local cf = facingHub(L.TRADE_ZONE.radius, L.TRADE_ZONE.deg, TOP)
	cyl(folder, "TradeRing", 30, 0.3, cf * CFrame.new(0, 0.15, 0), GOLD, { studs = true })
	cyl(folder, "TradeFloor", 26, 0.35, cf * CFrame.new(0, 0.2, 0), "#2F8CFF", { studs = true })
	for k = -1, 1, 2 do
		local t = cf * CFrame.new(k * 6, 0, 0)
		box(folder, "TradeTable", Vector3.new(5, 0.6, 3), t * CFrame.new(0, 3, 0), "#FFFFFF")
		box(folder, "TradeLeg", Vector3.new(0.8, 2.8, 0.8), t * CFrame.new(0, 1.4, 0), "#B4B4B8")
	end
	Blocks.sign(
		folder,
		(cf * CFrame.new(0, 11, 0)).Position,
		{ { text = "Trade Zone", color = "#7CE0FF" }, SOON },
		13,
		3
	)
end

local function rebirthFountain(folder: Folder)
	local cf = facingHub(L.REBIRTH_FOUNTAIN.radius, L.REBIRTH_FOUNTAIN.deg, TOP)
	Decor.cupFountain(folder, cf)
	local beam = cyl(folder, "RebirthBeam", 5, 26, cf * CFrame.new(0, 21, 0), "#C08BFF", {
		material = Enum.Material.Neon,
		transparency = 0.55,
		canCollide = false,
	})
	cyl(folder, "RebirthCore", 2, 30, cf * CFrame.new(0, 23, 0), "#FFFFFF", {
		material = Enum.Material.Neon,
		transparency = 0.4,
		canCollide = false,
	})
	Blocks.light(beam, "#B98CFF", 30, 2.5)
	for k = 0, 5 do
		neon(
			folder,
			"Rune",
			Vector3.new(2, 0.3, 2),
			cf * CFrame.Angles(0, math.rad(k * 60), 0) * CFrame.new(0, 0.2, -13),
			"#C08BFF"
		)
	end
	Blocks.sign(
		folder,
		(cf * CFrame.new(0, 15, -6)).Position,
		{ { text = "Rebirth Fountain", color = "#D9B3FF" }, SOON },
		17,
		3
	)
end

-- The weekly #1's golden statue (the ranked ladder arrives in build step 5).
local function championStatue(folder: Folder)
	local cf = facingHub(L.CHAMPION_STATUE.radius, L.CHAMPION_STATUE.deg, TOP)
	box(folder, "Plinth", Vector3.new(12, 2, 12), cf * CFrame.new(0, 1, 0), Blocks.STONE_DARK, {
		studs = true,
	})
	local top =
		box(folder, "PlinthTop", Vector3.new(9, 5, 9), cf * CFrame.new(0, 4.5, 0), Blocks.STONE_LIGHT, {
			studs = true,
		})
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		Blocks.surface(top, face, {
			{ text = "WEEKLY #1", color = GOLD },
			{ text = "could be you", color = "#FFFFFF" },
		})
	end
	local S = 2.2
	local base = cf * CFrame.new(0, 7, 0)
	local function gold(size: Vector3, x: number, y: number)
		box(folder, "Statue", size * S, base * CFrame.new(x * S, y * S, 0), GOLD, {
			material = Enum.Material.Foil,
		})
	end
	gold(Vector3.new(0.95, 2, 1), -0.5, 1) -- legs
	gold(Vector3.new(0.95, 2, 1), 0.5, 1)
	gold(Vector3.new(2, 2, 1), 0, 3) -- torso
	gold(Vector3.new(0.95, 2, 0.95), -1.5, 3) -- arms, one raised with a cup
	gold(Vector3.new(0.95, 2, 0.95), 1.5, 4.7)
	gold(Vector3.new(1.25, 1.25, 1.25), 0, 4.65) -- head
	gold(Vector3.new(1.5, 0.35, 0.5), 1.5, 5.9)
	gold(Vector3.new(1.2, 1.1, 0.9), 1.5, 6.6)
end

function Hub.build(world: Folder): HubRefs
	local folder = Parts.folder("Hub", world)
	local R = L.HUB_RADIUS
	cyl(folder, "HubEdge", R * 2 + 6, 0.5, CFrame.new(0, 0.25, 0), "#8E8E93", { studs = true })
	cyl(folder, "Hub", R * 2, 0.6, CFrame.new(0, TOP / 2, 0), Blocks.PLAZA_GREY, { studs = true })
	Colosseum.build(folder)

	local conveyor = Parts.folder("Conveyor", folder)
	belt(conveyor)
	local announceGui, announceLabels, alarms, alarmSound = portal(conveyor)
	for _, deg in L.BUY_POINTS do
		buyPoint(conveyor, deg)
	end

	local foodCounter = stall(
		folder,
		"FoodShop",
		L.FOOD_SHOP,
		{ { text = "Food Shop", color = "#FF9A1F" } },
		"#E0262C",
		"#FFFFFF",
		foodGoods
	)
	Blocks.prompt(foodCounter, "Buy food", "Food Merchant", "Food")
	stall(
		folder,
		"GadgetShop",
		L.GADGET_SHOP,
		{ { text = "Gadget Shop", color = "#7CE0FF" }, SOON },
		"#2C7BE5",
		"#2C7BE5",
		gadgetGoods
	)
	leaderboards(folder)
	indexBoard(folder)
	tradeZone(folder)
	rebirthFountain(folder)
	championStatue(folder)
	for i = 1, L.BASE_COUNT do
		local deg = L.PLOT_FIRST_ANGLE_DEG + (i - 1) * 360 / L.BASE_COUNT
		for _, side in { -1, 1 } do
			local cf = facingHub(R - 6, deg, TOP) * CFrame.new(side * 8, 0, 0)
			Decor.lamp(folder, cf.Position, i % 2 == 0)
		end
	end

	-- invisible; only used if a character ever spawns without a base
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "HubSpawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = facingHub(L.HUB_SPAWN.radius, L.HUB_SPAWN.deg, TOP + 0.1)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Duration = 0
	spawn.Parent = folder

	return {
		model = folder,
		beltItems = Parts.folder("BeltItems", conveyor),
		announceGui = announceGui,
		announceLabels = announceLabels,
		alarms = alarms,
		alarmSound = alarmSound,
		foodCounter = foodCounter,
	}
end

return Hub
