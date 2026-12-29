--!strict
-- The shared conveyor (D41). Every SPAWN_SECONDS a brainrot steps out of the portal and walks one lap of the belt round
-- the colosseum, day and night; unsold ones leave through the portal again. A brainrot can be bought while it passes
-- one of the two buy points (its prompt switches on there, and the Shop panel's button works there): first to pay
-- gets it. A runaway that reaches the belt joins it at 40% off, and whoever buys it gets that very brainrot.
--
-- Mythic, Secret and Dark spawns set off the alarm: a banner and flashing lamps at the portal, and a message to
-- everyone in the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Belt = require(ReplicatedStorage.Shared.Logic.Belt)
local BeltTrack = require(ReplicatedStorage.Shared.World.BeltTrack)
local Brainrot = require(ReplicatedStorage.Shared.World.Brainrot)
local Catalog = require(ReplicatedStorage.Shared.Logic.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Roll = require(ReplicatedStorage.Shared.Logic.Roll)
local ShopStock = require(ReplicatedStorage.Shared.Logic.ShopStock)
local Types = require(ReplicatedStorage.Shared.Types)

local Builder = require(script.Parent.Parent.World.Builder)
local Hub = require(script.Parent.Parent.World.Hub)
local BaseService = require(script.Parent.BaseService)
local BrainrotService = require(script.Parent.BrainrotService)
local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)

local ShopService = {}

local S = Config.Shop
local PROMPT_DISTANCE = 16 -- from the pads beside the belt to anywhere in the buy window
local LATE_SECONDS = 0.5 -- a purchase may reach the server this long after the brainrot left the buy window

type Item = {
	listing: ShopStock.Listing,
	model: Model,
	prompt: ProximityPrompt,
	startDist: number,
	startAt: number, -- server time
	record: Types.Brainrot?, -- set for runaways: the brainrot itself changes hands
}

local random = Random.new()
local function rng(): number
	return random:NextNumber()
end

local items: { [string]: Item } = {}
local serial = 0
local nextSpawnAt = 0
local stateDirty = false
local alarmUntil = 0

local function distOf(item: Item, now: number): number
	return Belt.walked(item.startDist, now - item.startAt)
end

local function distances(now: number): { number }
	local out: { number } = {}
	for _, item in items do
		table.insert(out, distOf(item, now))
	end
	return out
end

local function stateFor(): Remotes.ShopState
	local listings: { Types.PublicListing } = {}
	for _, item in items do
		local l = item.listing
		table.insert(listings, {
			id = l.id,
			speciesId = l.speciesId,
			variant = l.variant :: Types.VariantId,
			rarity = l.rarity :: Types.RarityId,
			price = l.price,
			incomePerSec = l.incomePerSec,
			escaped = l.escaped,
			startDist = item.startDist,
			startAt = item.startAt,
		})
	end
	return { listings = listings, nextSpawnAt = nextSpawnAt }
end

local function removeItem(id: string)
	local item = items[id]
	if item then
		items[id] = nil
		item.model:Destroy()
		stateDirty = true
	end
end

-- Rare spawn alarm ---------------------------------------------------------------------------------------------

local function setAlarm(on: boolean)
	for _, lamp in Builder.hub().alarms do
		lamp.Color = Color3.fromHex(if on then Hub.ALARM_ON else Hub.ALARM_IDLE)
		local light = lamp:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = on
		end
	end
end

local function alert(listing: ShopStock.Listing)
	local hub = Builder.hub()
	local rarity = Config.Rarities.byId[listing.rarity]
	local variant = Config.Variants.byId[listing.variant]
	local name = Catalog.fullName(listing.speciesId, listing.variant)
	-- headline the rarity if that's what is rare about it, else the mutation
	local byRarity = S.ALERT_RARITIES[listing.rarity] == true
	hub.announceLabels[1].Text =
		`{string.upper(if byRarity then listing.rarity else listing.variant)} SPAWNED!`
	hub.announceLabels[1].TextColor3 = Color3.fromHex(if byRarity then rarity.color else variant.nameColor)
	hub.announceLabels[2].Text = if byRarity
		then `{name} is on the belt`
		else `{listing.rarity} {name} is on the belt`
	hub.announceGui.Enabled = true
	Remotes.Notify:fireAll("drop", `{listing.rarity} {name} is on the belt! First to buy it gets it.`)

	local ringing = alarmUntil > os.clock()
	alarmUntil = os.clock() + S.ALERT_SECONDS
	if ringing then
		return -- the loop below is already running
	end
	task.spawn(function()
		while os.clock() < alarmUntil do
			setAlarm(true)
			hub.alarmSound:Play()
			task.wait(0.5)
			setAlarm(false)
			task.wait(0.5)
		end
		hub.announceGui.Enabled = false
	end)
end

-- Buying ---------------------------------------------------------------------------------------------------------

local function nearBuyPoint(player: Player, index: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local point = BeltTrack.cframe(Belt.distAt(Config.Layout.BUY_POINTS[index])).Position
	return (root.Position - point).Magnitude <= S.BUY_RADIUS
end

-- Hook for LoyaltyService: turns a bought runaway's record into the buyer's (fresh timer, loyalty...).
local acquireHook: (record: Types.Brainrot, buyer: Player, now: number) -> () = function(record, buyer, _now)
	record.ownerUserId = buyer.UserId
end
function ShopService.setAcquireHook(hook: (record: Types.Brainrot, buyer: Player, now: number) -> ())
	acquireHook = hook
end

function ShopService.buy(player: Player, listingId: string)
	local function refuse(why: string)
		Remotes.Notify:fireClient(player, "warn", why)
	end
	local item = items[listingId]
	if not item then
		return refuse("Too late, someone else got it!")
	end
	local dist = distOf(item, workspace:GetServerTimeNow())
	local point = Belt.buyPointAt(dist) or Belt.buyPointAt(dist - LATE_SECONDS * Belt.speed())
	if not point or not nearBuyPoint(player, point) then
		return refuse("Stand at a BUY HERE sign and buy it as it walks by!")
	end
	if not BaseService.plotOf(player) then
		return refuse("You need a base first!")
	end
	if not BrainrotService.hasRoom(player) then
		return refuse("Your pedestals and storage are full. Sell some from Storage!")
	end
	local listing = item.listing
	if not EconomyService.spend(player, listing.price) then
		return refuse("Not enough cash yet.")
	end
	-- Nothing above or below yields, so the first to pay has it: it's off the belt before anyone else can ask.
	removeItem(listingId)
	local now = os.time()
	local brainrot: Types.Brainrot
	if item.record then
		brainrot = item.record
		acquireHook(brainrot, player, now)
	else
		brainrot = Roll.newBrainrot(
			BrainrotService.newId(),
			listing.speciesId,
			listing.rarity :: Types.RarityId,
			listing.variant :: Types.VariantId,
			player.UserId,
			now
		)
	end
	local name = Catalog.fullName(listing.speciesId, listing.variant)
	local placed = BrainrotService.give(player, brainrot)
	if not placed then
		EconomyService.grant(player, listing.price) -- can't happen (hasRoom said yes), but never keep the money
		return
	end
	local replaced = placed.replaced
	if replaced then
		local other = Catalog.fullName(replaced.speciesId, replaced.variant)
		Remotes.Notify:fireClient(
			player,
			"good",
			`{name} is yours! It took a pedestal and {other} went to storage.`
		)
	elseif placed.where == "pedestal" then
		Remotes.Notify:fireClient(player, "good", `{name} is yours! It's waiting at your base.`)
	else
		Remotes.Notify:fireClient(
			player,
			"info",
			`{name} went to storage: everything on your pedestals earns more.`
		)
	end
	if ShopStock.isAlert(listing.rarity, listing.variant) then
		Remotes.Notify:fireAll("info", `{player.DisplayName} got the {listing.rarity} {name}!`)
	end
end

-- The belt -------------------------------------------------------------------------------------------------------

local function addItem(
	listing: ShopStock.Listing,
	startDist: number,
	startAt: number,
	record: Types.Brainrot?
)
	local model = Brainrot.create(
		listing.speciesId,
		listing.rarity,
		listing.variant,
		{ price = listing.price, escaped = listing.escaped }
	)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = `Buy {Format.price(listing.price)}`
	prompt.ObjectText = `{listing.rarity} {Catalog.fullName(listing.speciesId, listing.variant)}`
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false -- only on while it passes a buy point
	prompt.Parent = model.PrimaryPart
	prompt.Triggered:Connect(function(who)
		ShopService.buy(who, listing.id)
	end)
	-- clients walk it along the belt themselves from these two (WorldAnimator)
	model:SetAttribute("BeltDist", startDist)
	model:SetAttribute("BeltAt", startAt)
	model:SetAttribute("Walking", true)
	BeltTrack.place(model, startDist)
	model.Parent = Builder.hub().beltItems
	items[listing.id] = {
		listing = listing,
		model = model,
		prompt = prompt,
		startDist = startDist,
		startAt = startAt,
		record = record,
	}
	stateDirty = true
end

local function nextId(): string
	serial += 1
	return `b{serial}`
end

local function spawn(listing: ShopStock.Listing?, now: number)
	if not listing then
		return
	end
	addItem(listing, 0, now, nil)
	if ShopStock.isAlert(listing.rarity, listing.variant) then
		alert(listing)
	end
end

-- A runaway reached the belt near `dist`: anyone can buy it now, at a discount.
function ShopService.addEscaped(record: Types.Brainrot, dist: number)
	local now = workspace:GetServerTimeNow()
	local listing = ShopStock.listing(nextId(), record.speciesId, record.rarity, record.variant, true)
	addItem(listing, Belt.clearSpot(dist, distances(now)), now, record)
	local off = math.floor((1 - S.ESCAPED_PRICE_MULT) * 100 + 0.5)
	local name = Catalog.fullName(record.speciesId, record.variant)
	Remotes.Notify:fireAll("drop", `An escaped {record.rarity} {name} is on the belt at {off}% off!`)
end

local function step(now: number)
	local count = 0
	for id, item in items do
		if now - item.startAt >= Belt.staySeconds(item.startDist) then
			removeItem(id) -- back through the portal (a runaway nobody bought is gone for good)
		else
			count += 1
			local dist = distOf(item, now)
			BeltTrack.place(item.model, dist)
			item.prompt.Enabled = Belt.buyPointAt(dist) ~= nil
		end
	end
	if now >= nextSpawnAt then
		-- a steady beat, so brainrots walk evenly spaced (or start again after a long hitch)
		local beat = if now - nextSpawnAt < S.SPAWN_SECONDS then nextSpawnAt else now
		nextSpawnAt = beat + S.SPAWN_SECONDS
		stateDirty = true
		if count < S.BELT_MAX_ITEMS and Belt.isClear(0, distances(now)) then
			spawn(ShopStock.roll(rng, nextId()), beat)
		end
	end
end

function ShopService.init() end

function ShopService.start()
	nextSpawnAt = workspace:GetServerTimeNow() + 1
	setAlarm(false)
	DataService.sessionReady:connect(function(player)
		Remotes.ShopState:fireClient(player, stateFor())
	end)
	Remotes.BuyListing:connect(function(player, id)
		ShopService.buy(player, id)
	end)
	Remotes.DevAction:connect(function(_, action)
		if action == "RareSpawn" and RunService:IsStudio() then
			local rarity = if rng() < 0.5 then "Mythic" else "Secret"
			local variant = if rng() < 0.5 then "Normal" else "Dark"
			local speciesId = Roll.species(rng)
			if speciesId then
				spawn(
					ShopStock.listing(nextId(), speciesId, rarity, variant, false),
					workspace:GetServerTimeNow()
				)
			end
		end
	end)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 1 / S.SERVER_UPDATE_HZ then
			return
		end
		acc = 0
		step(workspace:GetServerTimeNow())
		if stateDirty then
			stateDirty = false
			local state = stateFor()
			for _, player in Players:GetPlayers() do
				if DataService.isSessionReady(player) then
					Remotes.ShopState:fireClient(player, state)
				end
			end
		end
	end)
end

return ShopService
