--!nocheck
-- The real client (Fusion screens and controllers) talking to the real server, on tests/FakeEngine.luau.
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Client = require("./FakeClient")
local Server = require("./FakeServer")
local World = require("./ServerWorld")
local load = Server.load

if not Client.available() then
	print("- Client.spec.luau: skipped, Packages/ has no Fusion (run wally install)")
	return nil
end

Server.start()
local Config = load("src/shared/Config/init.luau")
local Belt = load("src/shared/Logic/Belt.luau")
local BeltTrack = load("src/shared/World/BeltTrack.luau")
local DataService = load("src/server/Services/DataService.luau")

local nextUser = 500
local function join(name)
	nextUser += 1
	return Server.join(nextUser, name, true)
end

describe("HUD", function()
	it("shows a new player their cash, income and the clock", function()
		local ann = join("Ann")
		expect(ann.client.sees("$100")).to.equal(true)
		expect(ann.client.sees("+$0/s")).to.equal(true)
		expect(ann.client.sees("DAY") or ann.client.sees("NIGHT")).to.equal(true)
		World.own(ann, "tralalero_tralala", "Epic", "Normal")
		Server.advance(1.5)
		expect(ann.client.sees("+$250/s")).to.equal(true)
		Server.leave(ann)
	end)

	it("says what isn't here yet, and shows BONK only at night", function()
		local ann = join("Ann")
		Server.send(ann, "DevSetPhase", "Day")
		Server.advance(1)
		expect(ann.client.sees("BONK")).to.equal(false)
		ann.client.press("Trade")
		expect(ann.client.sees("Trading is coming soon!")).to.equal(true)
		Server.send(ann, "DevSetPhase", "Night")
		Server.advance(1)
		expect(ann.client.sees("NIGHT")).to.equal(true)
		expect(ann.client.sees("BONK")).to.equal(true)
		Server.send(ann, "DevSetPhase", "Day")
		Server.leave(ann)
	end)

	it("has the test buttons in Studio only", function()
		local ann = join("Ann")
		expect(ann.client.sees("DEV")).to.equal(false)
		Server.leave(ann)
		Client.studio = true
		local bob = join("Bob")
		Client.studio = false
		bob.client.press("DEV: +$10M")
		expect(DataService.get(bob).cash).to.equal(10_000_100)
		bob.client.press("DEV: Rare spawn")
		local told = false
		Server.advance(8, function() -- toasts show one at a time
			told = told or bob.client.sees("First to buy it gets it.")
		end)
		expect(told).to.equal(true)
		Server.leave(bob)
	end)
end)

describe("Shop screen", function()
	it("shows five from the belt and builds nothing while closed", function()
		local ann = join("Ann")
		Server.advance(50)
		local _, cards = string.gsub(table.concat(ann.client.texts(), "|"), "+%$[%d%.,KM]+/s", "")
		expect(cards).to.equal(1) -- just the HUD
		ann.client.press("Shop")
		_, cards = string.gsub(table.concat(ann.client.texts(), "|"), "+%$[%d%.,KM]+/s", "")
		expect(cards).to.equal(6)
		expect(ann.client.sees("0 / 10 pedestals")).to.equal(true)
		ann.client.press("✕")
		expect(ann.client.sees("ON THE BELT")).to.equal(false)
		Server.leave(ann)
	end)

	it("counts down, then sells with the Buy button", function()
		local ann = join("Ann")
		DataService.get(ann).cash = 1e9
		Server.advance(1.2)
		ann.client.press("Shop")
		World.goToBuyPoint(ann, 1)
		local model = World.waitForOffer(1)
		-- the card for that one says Buy; another buy point may have one on offer too, so match the price
		local price =
			string.match(model.PrimaryPart:FindFirstChildOfClass("ProximityPrompt").ActionText, "%$.+$")
		Server.advance(0.3)
		expect(ann.client.sees(" in ")).to.equal(true)
		local id = World.idOf(ann, model)
		ann.client.press(`Buy {price}`)
		local bought = next(DataService.get(ann).brainrots) ~= nil
		if not bought then -- the other buy point had one at the same price: that button was too far away
			expect(ann.client.sees("Stand at a BUY HERE sign")).to.equal(true)
			Server.send(ann, "BuyListing", id)
		end
		Server.advance(0.2)
		expect(ann.client.sees("1 / 10 pedestals")).to.equal(true)
		Server.leave(ann)
	end)

	it("explains odds, and says when you can't afford one or have no room", function()
		local ann = join("Ann")
		DataService.get(ann).cash = 0
		Server.advance(1.2)
		ann.client.press("Shop")
		expect(ann.client.sees("Need $")).to.equal(true)
		ann.client.press("i")
		expect(
			ann.client.sees(
				"Common 55% · Uncommon 25% · Rare 12% · Epic 5% · Legendary 2.2% · Mythic 0.7% · Secret 0.1%"
			)
		).to.equal(true)
		expect(ann.client.sees("Gold 5% · Rainbow 1% · Dark 0.3%")).to.equal(true)
		for _ = 1, 10 + Config.Game.STORAGE_SLOTS do
			World.own(ann, "ballerina_cappuccina", "Common", "Normal")
		end
		Server.advance(0.2)
		expect(ann.client.sees("No room")).to.equal(true)
		expect(ann.client.sees(`10 / 10 pedestals · {Config.Game.STORAGE_SLOTS} in storage`)).to.equal(true)
		Server.leave(ann)
	end)
end)

describe("Feeding", function()
	it("buys food at the shop, opens a brainrot's card from its pedestal and feeds it", function()
		local ann = join("Ann")
		DataService.get(ann).cash = 1e6
		local b = World.own(ann, "bombardiro_crocodilo", "Rare", "Gold")
		Server.moveTo(ann, World.hub.foodCounter.CFrame.Position)
		local prompt = World.hub.foodCounter:FindFirstChildOfClass("ProximityPrompt")
		Server.advance(1.2)
		ann.client.openPrompt(prompt)
		Server.advance(0.1)
		expect(ann.client.sees("FOOD SHOP")).to.equal(true)
		local food = Config.Food.list[1]
		ann.client.press(load("src/shared/Util/Format.luau").price(food.cash))
		Server.advance(0.2)
		expect(DataService.get(ann).food[food.id]).to.equal(1)
		expect(ann.client.sees(`{food.displayName} x1`)).to.equal(true)
		ann.client.press("✕")
		-- the pedestal's Feed prompt sets this
		ann.client.showCard(b.id)
		Server.advance(0.1)
		expect(ann.client.sees("Gold · Rare · +$")).to.equal(true)
		expect(ann.client.sees("You have 1")).to.equal(true)
		local loyalty = b.loyalty
		ann.client.press("FEED x1")
		Server.advance(0.2)
		expect(b.loyalty > loyalty).to.equal(true)
		expect(ann.client.sees("No food yet")).to.equal(true)
		Server.leave(ann)
	end)
end)

describe("Selling", function()
	it("sells one from its card, after asking", function()
		local ann = join("Ann")
		local b = World.own(ann, "bombardiro_crocodilo", "Rare", "Gold")
		World.own(ann, "brr_brr_patapim", "Common", "Normal")
		Server.advance(0.2)
		ann.client.showCard(b.id)
		Server.advance(0.1)
		ann.client.press("SELL $5,000")
		expect(ann.client.sees("SELL THIS BRAINROT?")).to.equal(true)
		expect(ann.client.sees("Includes a Gold Bombardiro Crocodilo!")).to.equal(true)
		ann.client.press("Keep it")
		expect(ann.client.sees("SELL THIS BRAINROT?")).to.equal(false)
		expect(DataService.get(ann).brainrots[b.id]).to.be.ok()
		ann.client.press("SELL $5,000")
		ann.client.press("SELL")
		Server.advance(0.2)
		expect(DataService.get(ann).brainrots[b.id]).to.equal(nil)
		expect(DataService.get(ann).cash >= 5_100).to.equal(true)
		expect(ann.client.sees("Loyalty")).to.equal(false) -- its card closed with it
		Server.leave(ann)
	end)

	it("won't let you sell your last one", function()
		local ann = join("Ann")
		local b = World.own(ann, "bombardiro_crocodilo", "Rare", "Normal")
		Server.advance(0.2)
		ann.client.showCard(b.id)
		Server.advance(0.1)
		ann.client.press("SELL $2,500")
		expect(ann.client.sees("You can't sell your last brainrot.")).to.equal(true)
		expect(ann.client.sees("SELL THIS BRAINROT?")).to.equal(false)
		Server.leave(ann)
	end)

	it("sells a pile from storage: plain Commons, taps, clear, and the pedestals tab", function()
		local ann = join("Ann")
		for _ = 1, 10 do
			World.own(ann, "tralalero_tralala", "Epic", "Normal")
		end
		for _ = 1, 3 do
			World.own(ann, "ballerina_cappuccina", "Common", "Normal")
		end
		World.own(ann, "brr_brr_patapim", "Common", "Rainbow")
		World.own(ann, "tung_tung_tung_sahur", "Uncommon", "Normal")
		Server.advance(0.2)
		expect(ann.client.sees("MY BRAINROTS")).to.equal(false)
		ann.client.press("Storage")
		expect(ann.client.sees("Storage 5/50")).to.equal(true)
		expect(ann.client.sees("Pedestals 10/10")).to.equal(true)
		ann.client.press("+ Plain Commons")
		expect(ann.client.sees("SELL 3 for $150")).to.equal(true)
		ann.client.press("Tung Tung Tung Sahur")
		expect(ann.client.sees("SELL 4 for $525")).to.equal(true)
		ann.client.press("Tung Tung Tung Sahur")
		expect(ann.client.sees("SELL 3 for $150")).to.equal(true)
		ann.client.press("Clear")
		expect(ann.client.sees("SELL 3")).to.equal(false)
		ann.client.press("+ Plain Commons")
		ann.client.press("Brr Brr Patapim")
		ann.client.press("SELL 4 for $350")
		expect(ann.client.sees("SELL 4 BRAINROTS?")).to.equal(true)
		expect(ann.client.sees("Includes a Rainbow Brr Brr Patapim!")).to.equal(true)
		ann.client.press("SELL")
		Server.advance(0.2)
		expect(ann.client.sees("Storage 1/50")).to.equal(true)
		expect(ann.client.sees("Brr Brr Patapim")).to.equal(false)
		-- pedestals: picks don't carry over, and the freed ones are filled from storage
		ann.client.press("Pedestals 10/10")
		ann.client.press("Tralalero Tralala")
		ann.client.press("SELL 1 for $20K")
		expect(ann.client.sees("Includes an Epic Tralalero Tralala!")).to.equal(true)
		ann.client.press("SELL")
		Server.advance(0.2)
		expect(ann.client.sees("Storage 0/50")).to.equal(true)
		expect(ann.client.sees("Pedestals 10/10")).to.equal(true)
		expect(ann.client.sees("Tung Tung Tung Sahur")).to.equal(true)
		ann.client.press("✕")
		expect(ann.client.sees("MY BRAINROTS")).to.equal(false)
		Server.leave(ann)
	end)

	it("closes the question by itself if one of them runs off", function()
		local ann = join("Ann")
		World.own(ann, "brr_brr_patapim", "Common", "Normal")
		local b = World.own(ann, "cappuccino_assassino", "Rare", "Normal")
		b.timerDays, b.leaving = 0, true
		Server.advance(0.2)
		ann.client.showCard(b.id)
		Server.advance(0.1)
		ann.client.press("SELL $2,500")
		expect(ann.client.sees("SELL THIS BRAINROT?")).to.equal(true)
		load("src/server/Services/LoyaltyService.luau").midnight()
		Server.advance(0.2)
		expect(ann.client.sees("SELL THIS BRAINROT?")).to.equal(false)
		Server.leave(ann)
	end)
end)

describe("World on the client", function()
	it("walks the belt smoothly, and floats the ghosts without them drifting off", function()
		local ann = join("Ann")
		Server.advance(5)
		ann.client.animateWorld = true
		local belt = World.onBelt()
		local model = belt[#belt] -- the newest, so it stays on for the whole test
		local last
		Server.advance(0.5, function()
			local pos = model.PrimaryPart.CFrame.Position
			if last then
				-- every frame moves it by one frame's worth
				expect((pos - last).Magnitude).to.be.near(Belt.speed() * 0.05, 0.35)
			end
			last = pos
		end)
		local d = Belt.walked(model:GetAttribute("BeltDist"), Server.now() - model:GetAttribute("BeltAt"))
		expect((BeltTrack.cframe(d).Position - last).Magnitude < 6).to.equal(true)

		ann.client.animateWorld = false
		Server.send(ann, "DevSetPhase", "Night")
		Server.advance(1)
		local ghosts = Server.workspace:FindFirstChild("Ghosts"):GetChildren()
		local homes = {}
		for i, g in ghosts do
			homes[i] = g.PrimaryPart.CFrame.Position
		end
		ann.client.animateWorld = true
		Server.advance(3)
		local moved = 0
		for i, g in ghosts do
			local off = (g.PrimaryPart.CFrame.Position - homes[i]).Magnitude
			expect(off < 12).to.equal(true)
			moved += if off > 0.5 then 1 else 0
		end
		expect(moved > 12).to.equal(true)
		ann.client.animateWorld = false
		Server.send(ann, "DevSetPhase", "Day")
		Server.advance(1)
		Server.leave(ann)
	end)
end)

return nil
