--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Catalog = require("../src/shared/Logic/Catalog")
local Config = require("../src/shared/Config")
local Validate = require("../src/shared/Config/Validate")

-- Deep copy without freezing so tests can break values.
local function thaw(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value do
		copy[k] = thaw(v)
	end
	return copy
end

describe("Config", function()
	it("passes validation with no errors", function()
		local result = Validate.run(Config)
		if #result.errors > 0 then
			error(table.concat(result.errors, "\n"))
		end
	end)

	it("matches the design doc's starting values", function()
		local g = Config.Game
		expect(g.DAY_LENGTH).to.equal(600)
		expect(g.NIGHT_LENGTH).to.equal(240)
		expect(g.START_CASH).to.equal(100)
		expect(g.START_SLOTS).to.equal(10)
		expect(g.MAX_SLOTS).to.equal(16)
		expect(g.PLOT_COUNT).to.equal(12)
		expect(Config.Shop.SPAWN_SECONDS).to.equal(4)
		expect(Config.Shop.BELT_MAX_ITEMS).to.equal(12)
		expect(Config.Shop.ESCAPED_PRICE_MULT).to.equal(0.6)
		expect(#Config.Layout.BUY_POINTS).to.equal(2)
	end)

	it("is frozen", function()
		expect(function()
			(Config.Game :: any).START_CASH = 1e9
		end).to.throw()
	end)

	it("has the doc's rarity odds, prices and income", function()
		local expected: { { any } } = {
			{ "Common", 55, 100, 2 },
			{ "Uncommon", 25, 750, 10 },
			{ "Rare", 12, 5_000, 45 },
			{ "Epic", 5, 40_000, 250 },
			{ "Legendary", 2.2, 350_000, 1_600 },
			{ "Mythic", 0.7, 3_000_000, 10_000 },
			{ "Secret", 0.1, 25_000_000, 70_000 },
		}
		expect(#Config.Rarities.list).to.equal(#expected)
		local total = 0
		for i, row in expected do
			local r = Config.Rarities.list[i]
			expect(r.id).to.equal(row[1])
			expect(r.weight).to.equal(row[2])
			expect(r.price).to.equal(row[3])
			expect(r.income).to.equal(row[4])
			total += r.weight
		end
		expect(total).to.be.near(100)
	end)

	it("has the doc's mutations: odds and one multiplier for income and price", function()
		local expected: { [string]: { number } } =
			{ Normal = { 93.7, 1 }, Gold = { 5, 2 }, Rainbow = { 1, 4 }, Dark = { 0.3, 6 } }
		expect(#Config.Variants.list).to.equal(4)
		local total = 0
		for id, row in expected do
			local v = Config.Variants.byId[id]
			expect(v.weight).to.equal(row[1])
			expect(v.incomeMult).to.equal(row[2])
			expect(v.priceMult).to.equal(row[2])
			total += v.weight
		end
		expect(total).to.be.near(100)
	end)

	it("has the owner's 50 brainrots, and only the six with a model can spawn", function()
		expect(#Config.Species.list).to.equal(50)
		local built: { [string]: string } = {
			tralalero_tralala = "Tralalero Tralala",
			tung_tung_tung_sahur = "Tung Tung Tung Sahur",
			bombardiro_crocodilo = "Bombardiro Crocodilo",
			ballerina_cappuccina = "Ballerina Cappuccina",
			brr_brr_patapim = "Brr Brr Patapim",
			cappuccino_assassino = "Cappuccino Assassino",
		}
		local spawnable = 0
		for _, s in Config.Species.list do
			expect(Catalog.isSpawnable(s)).to.equal(built[s.id] ~= nil)
			if built[s.id] then
				spawnable += 1
				expect(s.displayName).to.equal(built[s.id])
				expect(s.model).to.equal(s.id)
			end
		end
		expect(spawnable).to.equal(6)
	end)

	it("sells one +4 Pedestals pass and nothing for the removed nursery", function()
		local P = Config.Products
		expect(P.passByKey.ExtraPedestals.robux).to.equal(249)
		expect(P.EXTRA_PEDESTALS).to.equal(4)
		for _, key in { "ExtraSlots1", "ExtraIncubator1" } do
			expect(P.passByKey[key]).to.equal(nil)
		end
		for _, key in { "NurseryUnlock", "InstantHatch", "GrowSkip" } do
			expect(P.productByKey[key]).to.equal(nil)
		end
		expect(P.productByKey.Food_gelato_5.robux).to.equal(9)
		expect(P.productByKey.Food_nonna_1.robux).to.equal(2_985)
	end)

	it("warns about placeholder product ids", function()
		local result = Validate.run(Config)
		expect(#result.warnings > 0).to.equal(true)
	end)

	describe("Validate catches", function()
		local function breaks(change: (any) -> ())
			local broken = thaw(Config)
			change(broken)
			expect(#Validate.run(broken).errors > 0).to.equal(true)
		end

		it("a rarity that costs less than the one below it", function()
			breaks(function(c)
				c.Rarities.list[3].price = 1
			end)
		end)

		it("a non-snake_case species id", function()
			breaks(function(c)
				c.Species.list[1].id = "Bad Id"
			end)
		end)

		it("a buy window that would put two brainrots on offer at once", function()
			breaks(function(c)
				c.Shop.BUY_WINDOW = 40
			end)
		end)

		it("selling for more than an escaped one costs", function()
			breaks(function(c)
				c.Shop.SELL_MULT = 0.6
			end)
		end)

		it("too few pedestals for the pass", function()
			breaks(function(c)
				c.Game.START_SLOTS = 14
			end)
		end)

		it("duplicate real product ids", function()
			local broken = thaw(Config)
			broken.Products.gamePasses[1].id = 123
			broken.Products.devProducts[1].id = 123
			expect(#Validate.run(broken).errors > 0).to.equal(true)
		end)
	end)
end)

return nil
