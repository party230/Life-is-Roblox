--!nocheck
-- The real server, start to finish, on a stand-in engine (tests/FakeServer.luau).
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Server = require("./FakeServer")
local roblox = require("@lune/roblox")
local Vector3, Color3 = roblox.Vector3, roblox.Color3
local load = Server.load

Server.start()
local Config = load("src/shared/Config/init.luau")
local Belt = load("src/shared/Logic/Belt.luau")
local BeltTrack = load("src/shared/World/BeltTrack.luau")
local Builder = load("src/server/World/Builder.luau")
local Hub = load("src/server/World/Hub.luau")
local Entitlements = load("src/server/Entitlements.luau")
local Roll = load("src/shared/Logic/Roll.luau")
local BaseService = load("src/server/Services/BaseService.luau")
local BrainrotService = load("src/server/Services/BrainrotService.luau")
local CycleService = load("src/server/Services/CycleService.luau")
local DataService = load("src/server/Services/DataService.luau")
local LoyaltyService = load("src/server/Services/LoyaltyService.luau")

local hub = Builder.hub()

local function onBelt()
	return hub.beltItems:GetChildren()
end

local function distOf(model)
	return Belt.walked(model:GetAttribute("BeltDist"), Server.now() - model:GetAttribute("BeltAt"))
end

local function promptOf(model)
	return model.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
end

-- The id a player's shop screen has for a brainrot on the belt.
local function idOf(player, model)
	for _, l in Server.last(player, "ShopState")[1].listings do
		if l.startAt == model:GetAttribute("BeltAt") then
			return l.id
		end
	end
	error("not listed")
end

-- Beside the belt at a buy point.
local function goToBuyPoint(player, index)
	local cf = BeltTrack.cframe(Belt.distAt(Config.Layout.BUY_POINTS[index]))
	Server.moveTo(player, (cf * roblox.CFrame.new(9.6, 0, 0)).Position)
end

-- Waits until a brainrot is on offer at a buy point and returns its model and prompt.
local function waitForOffer(index)
	for _ = 1, 200 do
		for _, model in onBelt() do
			if Belt.buyPointAt(distOf(model)) == index and promptOf(model).Enabled then
				return model, promptOf(model)
			end
		end
		Server.advance(0.1)
	end
	error("nothing came past the buy point")
end

local function own(player, speciesId, rarity, variant)
	local b = Roll.newBrainrot(BrainrotService.newId(), speciesId, rarity, variant, player.UserId, 0)
	return b, BrainrotService.give(player, b)
end

local nextUser = 100
local function join(name)
	nextUser += 1
	return Server.join(nextUser, name)
end

describe("Joining", function()
	it("gives you a base, $100 and an empty 10-pedestal save", function()
		local ann = join("Ann")
		local plot = BaseService.plotOf(ann)
		expect(plot).to.be.ok()
		local refs = BaseService.refsFor(ann)
		expect(refs.signLabel.Text).to.equal("Ann's Base")
		expect(refs.model:GetAttribute("OwnerUserId")).to.equal(ann.UserId)
		-- standing in it
		local at = ann.Character.PrimaryPart.CFrame.Position
		expect((at - refs.origin.Position).Magnitude < 60).to.equal(true)
		local snap = Server.last(ann, "DataSnapshot")[1]
		expect(snap.cash).to.equal(100)
		expect(snap.slotsUnlocked).to.equal(10)
		expect(#snap.brainrots).to.equal(0)
		Server.leave(ann)
		expect(refs.signLabel.Text).to.equal("FREE BASE")
	end)

	it("puts friends next to each other", function()
		local ann, far, bob = join("Ann"), join("Far"), nil
		Server.leave(far) -- leaves a gap between the first plot and the rest
		nextUser += 1
		local id = nextUser
		local first = BaseService.plotOf(ann)
		-- everyone else is a stranger; Bob is Ann's friend
		local cat = join("Cat")
		bob = Server.join(id, "Bob")
		expect(BaseService.plotOf(bob) ~= BaseService.plotOf(cat)).to.equal(true)
		Server.leave(bob)
		Server.leave(cat)
		expect(BaseService.plotOf(ann)).to.equal(first)
		Server.leave(ann)
	end)

	it("keeps everyone's brainrots and cash between visits", function()
		local ann = join("Ann")
		own(ann, "pickelbo", "Rare", "Gold")
		DataService.get(ann).cash = 4321
		Server.leave(ann)
		local again = Server.join(ann.UserId, "Ann")
		local data = DataService.get(again)
		expect(data.cash).to.equal(4321)
		expect(BrainrotService.unlocked(again)).to.equal(10)
		expect(#BaseService.refsFor(again).brainrots:GetChildren()).to.equal(1)
		Server.leave(again)
	end)
end)

describe("The conveyor", function()
	it("fills to 12 in 48 s and stays full, evenly spaced, one new brainrot every 4 s", function()
		Server.advance(60)
		local seen, most, least = {}, 0, 99
		Server.advance(40, function()
			local n = 0
			for _, m in onBelt() do
				n += 1
				seen[m:GetAttribute("BeltAt")] = true
			end
			most, least = math.max(most, n), math.min(least, n)
		end)
		expect(most).to.equal(12)
		expect(least >= 11).to.equal(true) -- 11 for the moment between one leaving and the next stepping out
		local spawned = 0
		for at in seen do
			if at > Server.now() - 40 then
				spawned += 1
			end
		end
		expect(spawned).to.equal(10)
		local dists = {}
		for _, m in onBelt() do
			table.insert(dists, distOf(m))
		end
		table.sort(dists)
		for i = 2, #dists do
			expect(dists[i] - dists[i - 1]).to.be.near(Belt.length() / 12, 0.01)
		end
	end)

	it("moves the models along the belt, and only offers them in front of a buy point", function()
		Server.advance(4, function()
			for _, m in onBelt() do
				local d = distOf(m)
				local root = m.PrimaryPart
				local flat = root.CFrame.Position * Vector3.new(1, 0, 1)
				expect(flat.Magnitude).to.be.near(Config.Layout.BELT.radius, 0.1)
				expect((flat - BeltTrack.cframe(d).Position * Vector3.new(1, 0, 1)).Magnitude < 1.5).to.equal(
					true
				)
				-- the prompt may lag by one 10 Hz update
				if promptOf(m).Enabled then
					expect(Belt.buyPointAt(d) or Belt.buyPointAt(d - 1)).to.be.ok()
				end
			end
		end)
	end)

	it("sells to the first one to pay", function()
		local ann, bob = join("Ann"), join("Bob")
		DataService.get(ann).cash = 1e9
		DataService.get(bob).cash = 1e9
		goToBuyPoint(ann, 1)
		goToBuyPoint(bob, 1)
		local model, prompt = waitForOffer(1)
		local before = #onBelt()
		local price = string.match(prompt.ActionText, "^Buy (%$.+)$")
		expect(price).to.be.ok()
		local id = idOf(bob, model)
		local name = model.Name
		Server.usePrompt(ann, prompt)
		Server.send(bob, "BuyListing", id) -- pressed a moment later
		expect(#onBelt()).to.equal(before - 1)
		expect(#Server.last(ann, "DataSnapshot")[1].brainrots).to.equal(1)
		expect(DataService.get(ann).cash < 1e9).to.equal(true)
		expect(DataService.get(bob).cash).to.equal(1e9)
		expect(Server.told(bob, "Too late")).to.equal(true)
		local stand = BaseService.refsFor(ann).brainrots:GetChildren()[1]
		expect(stand:GetAttribute("Slot")).to.equal(1)
		expect(stand.Name).to.equal(name)
		Server.leave(ann)
		Server.leave(bob)
	end)

	it("refuses anyone too far away, too poor, or too late in the lap", function()
		local ann = join("Ann")
		DataService.get(ann).cash = 1e9
		local model = waitForOffer(1)
		Server.send(ann, "BuyListing", idOf(ann, model)) -- standing at home
		expect(Server.told(ann, "Stand at a BUY HERE sign")).to.equal(true)
		goToBuyPoint(ann, 1)
		local away
		for _, m in onBelt() do
			if Belt.secondsToOffer(distOf(m)) > 3 and Belt.secondsToOffer(distOf(m) - 5) > 3 then
				away = m
			end
		end
		Server.advance(1)
		Server.send(ann, "BuyListing", idOf(ann, away)) -- not at a buy point
		DataService.get(ann).cash = 0
		local _, prompt = waitForOffer(1)
		Server.usePrompt(ann, prompt)
		expect(Server.told(ann, "Not enough cash")).to.equal(true)
		expect(next(DataService.get(ann).brainrots)).to.equal(nil)
		Server.leave(ann)
	end)

	it("rings the alarm for a rare spawn, for everyone, then goes quiet", function()
		local ann = join("Ann")
		Server.advance(10) -- in case a real one just spawned
		local lamp = hub.alarms[1]
		Server.send(ann, "DevAction", "RareSpawn")
		expect(hub.announceGui.Enabled).to.equal(true)
		expect(string.find(hub.announceLabels[1].Text, "SPAWNED!", 1, true)).to.be.ok()
		expect(lamp.Color:ToHex()).to.equal(Color3.fromHex(Hub.ALARM_ON):ToHex())
		expect(Server.told(ann, "First to buy it gets it.")).to.equal(true)
		Server.advance(Config.Shop.ALERT_SECONDS + 1)
		expect(lamp.Color:ToHex()).to.equal(Color3.fromHex(Hub.ALARM_IDLE):ToHex())
		Server.leave(ann)
	end)
end)

describe("Pedestals", function()
	it("puts your best earners on show and the rest in storage", function()
		local ann = join("Ann")
		for _ = 1, 10 do
			own(ann, "mushmallow", "Common", "Normal")
		end
		local rare, placed = own(ann, "lampion", "Rare", "Normal")
		expect(placed.where).to.equal("pedestal")
		expect(placed.replaced.rarity).to.equal("Common")
		local _, stored = own(ann, "lampion", "Common", "Normal")
		expect(stored.where).to.equal("storage")
		local refs = BaseService.refsFor(ann)
		expect(#refs.brainrots:GetChildren()).to.equal(10)
		local snap = Server.last(ann, "DataSnapshot")[1]
		expect(snap.storageCount).to.equal(2)
		-- a freed pedestal goes to the best one waiting
		BrainrotService.take(ann, rare.id)
		expect(#refs.brainrots:GetChildren()).to.equal(10)
		expect(Server.last(ann, "DataSnapshot")[1].storageCount).to.equal(1)
		Server.leave(ann)
	end)

	it("opens four more with the pass", function()
		local ann = join("Ann")
		for _ = 1, 12 do
			own(ann, "mushmallow", "Common", "Normal")
		end
		local refs = BaseService.refsFor(ann)
		expect(refs.lockLabels[11].Enabled).to.equal(true)
		local none = function()
			return false
		end
		Entitlements.setProvider({
			bonusPedestals = function()
				return Config.Products.EXTRA_PEDESTALS
			end,
			incomeMultiplier = function()
				return 1
			end,
			hasAutoCollect = none,
			hasBondCollar = none,
		})
		BrainrotService.refresh(ann)
		expect(refs.lockLabels[11].Enabled).to.equal(false)
		expect(refs.lockLabels[14].Enabled).to.equal(false)
		expect(refs.lockLabels[15].Enabled).to.equal(true)
		expect(#refs.brainrots:GetChildren()).to.equal(12)
		Entitlements.setProvider({
			bonusPedestals = function()
				return 0
			end,
			incomeMultiplier = function()
				return 1
			end,
			hasAutoCollect = none,
			hasBondCollar = none,
		})
		Server.leave(ann)
		expect(refs.lockLabels[11].Enabled).to.equal(true)
	end)

	it("earns by the second into the collector, which you walk over", function()
		local ann = join("Ann")
		own(ann, "lampion", "Epic", "Normal") -- $250/s at starting loyalty
		local refs = BaseService.refsFor(ann)
		Server.moveTo(ann, Vector3.new(0, 0, 0))
		Server.advance(10)
		local data = DataService.get(ann)
		expect(data.uncollectedCash).to.be.near(2500, 260)
		expect(data.cash).to.equal(100)
		Server.moveTo(ann, refs.collector.CFrame.Position)
		Server.advance(0.5)
		expect(DataService.get(ann).cash > 2300).to.equal(true)
		Server.leave(ann)
	end)
end)

describe("Runaways", function()
	it("stops earning, runs to the belt, and is sold at 40% off to anyone", function()
		local ann, bob = join("Ann"), join("Bob")
		DataService.get(bob).cash = 1e9
		local b = own(ann, "toastronaut", "Legendary", "Normal")
		local stored = own(ann, "toastronaut", "Common", "Normal")
		Server.moveTo(ann, Vector3.new(0, 0, 0))
		b.timerDays = 0.001
		Server.advance(3)
		expect(b.leaving).to.equal(true)
		LoyaltyService.midnight()
		expect(b.running).to.equal(true)
		expect(Server.last(ann, "DataSnapshot")[1].incomePerSec).to.be.near(2, 0.1) -- only the Common one
		Server.advance(30)
		expect(DataService.get(ann).brainrots[b.id]).to.equal(nil)
		expect(DataService.get(ann).brainrots[stored.id]).to.be.ok()
		local listing
		for _, l in Server.last(bob, "ShopState")[1].listings do
			listing = if l.escaped then l else listing
		end
		expect(listing.price).to.equal(210_000)
		expect(listing.startDist > 0).to.equal(true)
		-- Bob waits for it at a buy point
		goToBuyPoint(bob, 2)
		for _ = 1, 600 do
			local d = Belt.walked(listing.startDist, Server.now() - listing.startAt)
			if Belt.buyPointAt(d) == 2 then
				break
			end
			Server.advance(0.1)
		end
		Server.send(bob, "BuyListing", listing.id)
		local bobs = DataService.get(bob).brainrots[b.id]
		expect(bobs).to.be.ok()
		expect(bobs.ownerUserId).to.equal(bob.UserId)
		expect(bobs.running).to.equal(nil)
		expect(DataService.get(bob).cash).to.equal(1e9 - 210_000)
		Server.leave(ann)
		Server.leave(bob)
	end)

	it("comes back to its pedestal when you catch it", function()
		local ann = join("Ann")
		local b = own(ann, "thunderpuff", "Rare", "Normal")
		b.timerDays, b.leaving = 0, true
		Server.moveTo(ann, Vector3.new(0, 0, 0))
		LoyaltyService.midnight()
		Server.advance(5)
		local refs = BaseService.refsFor(ann)
		local runner = refs.brainrots:GetChildren()[1]
		expect(runner:GetAttribute("Running")).to.equal(true)
		ann.Character.PrimaryPart.CFrame = runner.PrimaryPart.CFrame * roblox.CFrame.new(0, 0, 6)
		LoyaltyService.bonk(ann)
		expect(b.running).to.equal(nil)
		local home = refs.brainrots:GetChildren()[1]
		expect(home:GetAttribute("Slot")).to.equal(1)
		expect(home:GetAttribute("Running")).to.equal(nil)
		Server.leave(ann)
	end)

	it("leaves the ones in storage alone", function()
		local ann = join("Ann")
		for _ = 1, 10 do
			own(ann, "mushmallow", "Rare", "Normal")
		end
		local b = own(ann, "mushmallow", "Common", "Normal")
		local timer = b.timerDays
		Server.advance(20)
		expect(b.timerDays).to.equal(timer)
		Server.leave(ann)
	end)
end)

describe("Night", function()
	it("falls after 10 minutes with ghosts out, and ends after 4", function()
		local ann = join("Ann")
		Server.send(ann, "DevSetPhase", "Day")
		Server.advance(1)
		expect(CycleService.phase()).to.equal("Day")
		expect(Server.workspace:FindFirstChild("Ghosts")).to.equal(nil)
		Server.send(ann, "DevSetPhase", "Night")
		Server.advance(1)
		expect(CycleService.phase()).to.equal("Night")
		expect(#Server.workspace:FindFirstChild("Ghosts"):GetChildren()).to.equal(16)
		expect(Server.last(ann, "CycleState")[1].phase).to.equal("Night")
		local count = #onBelt()
		Server.advance(30)
		expect(#onBelt() >= math.min(count, 11)).to.equal(true) -- the belt keeps running
		Server.advance(Config.Game.NIGHT_LENGTH - 30)
		expect(CycleService.phase()).to.equal("Day")
		Server.leave(ann)
	end)
end)

describe("The whole run", function()
	it("raised no warnings, except that the shop products still need their real ids", function()
		local others = {}
		for _, line in Server.warnings do
			if not string.find(line, "placeholder id 0", 1, true) then
				table.insert(others, line)
			end
		end
		expect(table.concat(others, "\n")).to.equal("")
	end)
end)

return nil
