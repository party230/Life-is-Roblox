--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Catalog = require("../src/shared/Logic/Catalog")
local Config = require("../src/shared/Config")
local Income = require("../src/shared/Logic/Income")
local Roll = require("../src/shared/Logic/Roll")
local ShopStock = require("../src/shared/Logic/ShopStock")
local Slots = require("../src/shared/Logic/Slots")
local Template = require("../src/shared/Data/Template")
local Types = require("../src/shared/Types")

local function lcg(seed: number): () -> number
	local state = seed
	return function()
		state = (state * 1103515245 + 12345) % 2147483648
		return state / 2147483648
	end
end

local function make(id: string, rarity: string, variant: string?): Types.Brainrot
	return Roll.newBrainrot(id, "tung_tung_tung_sahur", rarity :: any, (variant or "Normal") :: any, 1, 0)
end

describe("Income", function()
	it("matches the doc: a Gold Common earns $4/s, a Dark Mythic $60K/s", function()
		expect(Income.perSec("Common", "Normal")).to.equal(2)
		expect(Income.perSec("Common", "Gold")).to.equal(4)
		expect(Income.perSec("Mythic", "Dark")).to.equal(60_000)
		expect(Income.perSec("Rare", "Rainbow")).to.equal(180)
	end)

	it("only counts brainrots on pedestals", function()
		local data = Template.create()
		data.brainrots.a = make("a", "Rare")
		data.brainrots.b = make("b", "Mythic")
		data.pedestals["1"] = "a"
		expect(Income.basePerSec(data)).to.be.near(45)
	end)

	it("stops a runaway's income while it runs and restores it when caught", function()
		local data = Template.create()
		data.brainrots.a = make("a", "Rare")
		data.brainrots.b = make("b", "Epic")
		data.pedestals["1"] = "a"
		data.pedestals["2"] = "b"
		local both = Income.basePerSec(data)
		data.brainrots.b.running = true
		expect(Income.effective(data.brainrots.b)).to.equal(0)
		expect(Income.basePerSec(data)).to.be.near(Income.effective(data.brainrots.a))
		data.brainrots.b.running = nil -- caught
		expect(Income.basePerSec(data)).to.be.near(both)
	end)

	it("pays offline income at the reduced rate, capped", function()
		local perSec = 10
		local hour = 3600
		expect(Income.offline(perSec, hour, false)).to.equal(math.floor(10 * Config.Game.OFFLINE_RATE * hour))
		local cap = Config.Game.OFFLINE_CAP_HOURS * hour
		expect(Income.offline(perSec, cap * 10, false)).to.equal(
			math.floor(10 * Config.Game.OFFLINE_RATE * cap)
		)
		expect(Income.offline(perSec, cap * 10, true)).to.equal(
			math.floor(10 * Config.Game.OFFLINE_RATE * cap * 2)
		)
		expect(Income.offline(perSec, -5, false)).to.equal(0)
	end)

	it("refreshes cached income after balance changes", function()
		local data = Template.create()
		local a = make("a", "Rare")
		a.incomePerSec = 999
		data.brainrots.a = a
		expect(Income.refresh(data)).to.equal(true)
		expect(a.incomePerSec).to.equal(45)
		expect(Income.refresh(data)).to.equal(false)
	end)
end)

describe("Roll", function()
	it("follows the doc's odds over many spawns", function()
		math.randomseed(1) -- the little LCG above is too regular to test odds with
		local n = 200_000
		local rarities: { [string]: number }, variants: { [string]: number } = {}, {}
		for _ = 1, n do
			local r, v = Roll.rarity(math.random), Roll.variant(math.random)
			rarities[r] = (rarities[r] or 0) + 1
			variants[v] = (variants[v] or 0) + 1
		end
		for _, def in Config.Rarities.list do
			local got = (rarities[def.id] or 0) / n * 100
			expect(got).to.be.near(def.weight, math.max(0.08, def.weight * 0.1))
		end
		for _, def in Config.Variants.list do
			local got = (variants[def.id] or 0) / n * 100
			expect(got).to.be.near(def.weight, math.max(0.12, def.weight * 0.1))
		end
	end)

	it("can roll any character at any rarity", function()
		local rng = lcg(11)
		local seen: { [string]: boolean } = {}
		for _ = 1, 30_000 do
			seen[`{Roll.species(rng)}/{Roll.rarity(rng)}`] = true
		end
		for _, s in Catalog.spawnable() do
			for _, r in { "Common", "Uncommon", "Rare", "Epic" } do
				expect(seen[`{s.id}/{r}`]).to.equal(true)
			end
		end
	end)

	it("builds a fresh brainrot record", function()
		local b = Roll.newBrainrot("id1", "bombardiro_crocodilo", "Epic", "Rainbow", 42, 1000)
		expect(b.rarity).to.equal("Epic")
		expect(b.variant).to.equal("Rainbow")
		expect(b.ownerUserId).to.equal(42)
		expect(b.isStolen).to.equal(false)
		expect(b.incomePerSec).to.equal(1_000)
	end)
end)

describe("ShopStock", function()
	it("prices by rarity x mutation (Gold Common $200)", function()
		expect(ShopStock.price("Common", "Normal", false)).to.equal(100)
		expect(ShopStock.price("Common", "Gold", false)).to.equal(200)
		expect(ShopStock.price("Mythic", "Dark", false)).to.equal(18_000_000)
	end)

	it("brings escaped ones back at 60% with their mutation", function()
		local l = ShopStock.listing("e1", "tralalero_tralala", "Rare", "Gold", true)
		expect(l.price).to.equal(6_000)
		expect(l.variant).to.equal("Gold")
		expect(l.incomePerSec).to.equal(90) -- it still earns in full
		expect(l.escaped).to.equal(true)
	end)

	it("rolls spawnable, correctly priced brainrots", function()
		local rng = lcg(9)
		for i = 1, 100 do
			local l = ShopStock.roll(rng, `c{i}`) :: any
			expect(l).to.be.ok()
			expect(Catalog.isSpawnable(Config.Species.byId[l.speciesId])).to.equal(true)
			expect(l.price).to.equal(ShopStock.price(l.rarity, l.variant, false))
			expect(l.escaped).to.equal(false)
		end
	end)

	it("sounds the alarm for Mythic, Secret and any Dark only", function()
		expect(ShopStock.isAlert("Mythic", "Normal")).to.equal(true)
		expect(ShopStock.isAlert("Secret", "Gold")).to.equal(true)
		expect(ShopStock.isAlert("Common", "Dark")).to.equal(true)
		expect(ShopStock.isAlert("Legendary", "Rainbow")).to.equal(false)
	end)
end)

describe("Slots", function()
	it("opens 10 pedestals at the start, 14 with the pass, 16 at most", function()
		expect(Slots.unlocked(0)).to.equal(10)
		expect(Slots.unlocked(Config.Products.EXTRA_PEDESTALS)).to.equal(14)
		expect(Slots.unlocked(9)).to.equal(16)
	end)

	it("fills pedestals first, then swaps out the weakest, then uses storage", function()
		local data = Template.create()
		for i = 1, 10 do
			local placed = Slots.add(data, make(`p{i}`, if i == 4 then "Common" else "Rare"), 10) :: any
			expect(placed.where).to.equal("pedestal")
			expect(placed.replaced).to.equal(nil)
		end
		-- better than the Common on pedestal 4: takes its place, the Common goes to storage
		local better = Slots.add(data, make("epic", "Epic"), 10) :: any
		expect(better.where).to.equal("pedestal")
		expect(better.replaced.id).to.equal("p4")
		expect(data.pedestals["4"]).to.equal("epic")
		expect(data.brainrots.p4).to.be.ok()
		expect(Slots.storageCount(data)).to.equal(1)
		-- no better than the weakest there: straight to storage
		local same = Slots.add(data, make("rare", "Rare"), 10) :: any
		expect(same.where).to.equal("storage")
		expect(Slots.placedCount(data)).to.equal(10)
	end)

	it("never swaps out a brainrot that's out running", function()
		local data = Template.create()
		Slots.add(data, make("a", "Common"), 2)
		Slots.add(data, make("b", "Uncommon"), 2)
		data.brainrots.a.running = true
		local placed = Slots.add(data, make("c", "Epic"), 2) :: any
		expect(placed.replaced.id).to.equal("b")
	end)

	it("refuses when pedestals and storage are both full", function()
		local data = Template.create()
		for i = 1, 10 + Config.Game.STORAGE_SLOTS do
			expect(Slots.add(data, make(`b{i}`, "Common"), 10)).to.be.ok()
		end
		expect(Slots.hasRoom(data, 10)).to.equal(false)
		expect(Slots.add(data, make("x", "Secret"), 10)).to.equal(nil)
		expect(data.brainrots.x).to.equal(nil)
	end)

	it("moves the best stored brainrots up when pedestals free up", function()
		local data = Template.create()
		for i, rarity in { "Common", "Epic", "Rare" } do
			data.brainrots[`s{i}`] = make(`s{i}`, rarity)
		end
		expect(Slots.fill(data, 2)).to.equal(true)
		expect(data.pedestals["1"]).to.equal("s2")
		expect(data.pedestals["2"]).to.equal("s3")
		expect(Slots.storageCount(data)).to.equal(1)
		expect(Slots.fill(data, 2)).to.equal(false)
	end)

	it("sanitize moves brainrots off locked or dangling pedestals", function()
		local data = Template.create()
		data.brainrots.a = make("a", "Rare")
		data.pedestals["12"] = "a" -- needs the pass
		data.pedestals["2"] = "ghost"
		expect(Slots.sanitize(data, 10)).to.equal(true)
		expect((next(data.pedestals))).to.equal(nil)
		expect(data.brainrots.a).to.be.ok()
		expect(Slots.storageCount(data)).to.equal(1)
	end)
end)

return nil
