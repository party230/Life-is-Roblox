--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Catalog = require("../src/shared/Logic/Catalog")
local Config = require("../src/shared/Config")
local Migrations = require("../src/shared/Data/Migrations")
local Template = require("../src/shared/Data/Template")

describe("Data template", function()
	it("starts at the current version with starting cash", function()
		local data = Template.create()
		expect(data.version).to.equal(Template.CURRENT_VERSION)
		expect(data.cash).to.equal(Config.Game.START_CASH)
		expect((next(data.brainrots))).to.equal(nil)
	end)

	it("returns independent tables", function()
		local a = Template.create()
		local b = Template.create()
		a.stats.steals = 5
		expect(b.stats.steals).to.equal(0)
	end)

	it("has a migration step for every version below current", function()
		for v = 1, Template.CURRENT_VERSION - 1 do
			expect(Migrations.steps[v]).to.be.ok()
		end
	end)
end)

describe("Migration 1 -> 2 (mutation -> variant)", function()
	it("renames mutation to variant and keeps old species ids", function()
		local data: { [string]: any } = {
			version = 1,
			brainrots = {
				a = { id = "a", speciesId = "mugpup", rarity = "Common", mutation = "Golden" },
				b = { id = "b", speciesId = "fridgehog", rarity = "Rare", mutation = "Mega" },
			},
		}
		expect((Migrations.run(data, 2))).to.equal(true)
		expect(data.brainrots.a.variant).to.equal("Gold")
		expect(data.brainrots.a.mutation).to.equal(nil)
		expect(data.brainrots.b.variant).to.equal("Normal")
		expect(data.brainrots.b.speciesId).to.equal("fridgehog")
	end)
end)

describe("Migration 2 -> 3 (variants: Gold/Diamond -> Normal, Dark -> Evil)", function()
	it("turns Gold and Diamond into Normal and renames Dark to Evil", function()
		local data: { [string]: any } = {
			version = 2,
			brainrots = {
				g = { id = "g", speciesId = "tralalero_tralala", rarity = "Mythic", variant = "Gold" },
				d = { id = "d", speciesId = "brr_brr_patapim", rarity = "Rare", variant = "Diamond" },
				k = { id = "k", speciesId = "tung_tung_tung_sahur", rarity = "Mythic", variant = "Dark" },
				r = { id = "r", speciesId = "ballerina_cappuccina", rarity = "Epic", variant = "Rainbow" },
				n = { id = "n", speciesId = "bombardiro_crocodilo", rarity = "Legendary", variant = "Normal" },
			},
		}
		expect((Migrations.run(data, 3))).to.equal(true)
		expect(data.version).to.equal(3)
		expect(data.brainrots.g.variant).to.equal("Normal")
		expect(data.brainrots.d.variant).to.equal("Normal")
		expect(data.brainrots.k.variant).to.equal("Evil")
		expect(data.brainrots.r.variant).to.equal("Rainbow")
		expect(data.brainrots.n.variant).to.equal("Normal")
		expect(data.brainrots.g.speciesId).to.equal("tralalero_tralala") -- the brainrot itself is kept
	end)

	it("takes a v1 save all the way to v3", function()
		local data: { [string]: any } = {
			version = 1,
			brainrots = { a = { id = "a", speciesId = "mugpup", rarity = "Common", mutation = "Golden" } },
		}
		expect((Migrations.run(data, 3))).to.equal(true)
		expect(data.brainrots.a.variant).to.equal("Normal")
		expect(data.brainrots.a.mutation).to.equal(nil)
	end)
end)

describe("Migration 3 -> 4 (timer, growth, nursery, food)", function()
	it("gives existing brainrots the 2-day timer, Adult growth and at least starting loyalty", function()
		local data: { [string]: any } = {
			version = 3,
			treats = 4,
			stats = { totalEarned = 10 },
			brainrots = {
				a = {
					id = "a",
					speciesId = "brr_brr_patapim",
					rarity = "Rare",
					variant = "Evil",
					loyalty = 0,
					loyaltyTimeToday = 3,
					loyaltyDay = 19000,
				},
				b = {
					id = "b",
					speciesId = "tralalero_tralala",
					rarity = "Mythic",
					variant = "Normal",
					loyalty = 90,
				},
			},
		}
		expect((Migrations.run(data, 4))).to.equal(true)
		expect(data.version).to.equal(4)
		local a = data.brainrots.a
		expect(a.timerDays).to.equal(2)
		expect(a.timerFullDays).to.equal(2)
		expect(a.leaving).to.equal(false)
		expect(a.growth).to.equal(140)
		expect(a.inNursery).to.equal(false)
		expect(a.loyalty).to.equal(50) -- old default 0 would now halve income
		expect(a.loyaltyTimeToday).to.equal(nil)
		expect(a.variant).to.equal("Evil") -- untouched
		expect(data.brainrots.b.loyalty).to.equal(90) -- kept when higher
		expect(data.food.slice).to.equal(4) -- treats became Pizza Slices
		expect(data.treats).to.equal(nil)
		expect(data.nurseryUnlocked).to.equal(false)
		expect(data.stats.peakIncome).to.equal(0)
		expect(data.stats.totalEarned).to.equal(10)
	end)
end)

describe("Migration 4 -> 5 (the v4 game: fresh start)", function()
	local function old(): { [string]: any }
		return {
			version = 4,
			cash = 999_999,
			uncollectedCash = 500,
			brainrots = {
				a = { id = "a", speciesId = "brr_brr_patapim", rarity = "Rare", variant = "Evil", growth = 3 },
			},
			pedestals = { ["1"] = "a" },
			eggs = { { id = "e", eggId = "basic", startedAt = 1, hatchSeconds = 30 } },
			nurseryUnlocked = true,
			food = { slice = 4 },
			dailyStreak = { count = 3, lastClaimDay = 19000 },
			settings = { music = false },
			stats = { totalEarned = 1e6, peakIncome = 400 },
			activeBoosts = { luck = 1 },
			receipts = { r1 = 123 },
			lastOnlineAt = 1000,
			baseName = "Toast HQ",
		}
	end

	it("clears brainrots, cash, eggs and food", function()
		local data = old()
		expect((Migrations.run(data, 5))).to.equal(true)
		expect(data.version).to.equal(5)
		expect(data.cash).to.equal(100)
		expect(data.uncollectedCash).to.equal(0)
		for _, key in { "brainrots", "pedestals", "food", "activeBoosts" } do
			expect((next(data[key]))).to.equal(nil)
		end
		expect(data.eggs).to.equal(nil)
		expect(data.nurseryUnlocked).to.equal(nil)
		expect(data.lastOnlineAt).to.equal(0) -- no offline income for the old base
		expect(data.stats.totalEarned).to.equal(0)
	end)

	it("keeps settings, purchases, the base name and the daily streak", function()
		local data = old()
		Migrations.run(data, 5)
		expect(data.settings.music).to.equal(false)
		expect(data.receipts.r1).to.equal(123)
		expect(data.baseName).to.equal("Toast HQ")
		expect(data.dailyStreak.count).to.equal(3)
	end)

	it("takes a v1 save all the way to today's version", function()
		local data: { [string]: any } = {
			version = 1,
			cash = 5,
			stats = {},
			brainrots = { a = { id = "a", speciesId = "mugpup", rarity = "Common", mutation = "Golden" } },
		}
		expect((Migrations.run(data, Template.CURRENT_VERSION))).to.equal(true)
		expect((next(data.brainrots))).to.equal(nil)
	end)
end)

describe("Migration 5 -> 6 (the original characters are back)", function()
	it("turns each stand-in into an original and keeps everything else about it", function()
		local data: { [string]: any } = {
			version = 5,
			cash = 7,
			brainrots = {
				a = { id = "a", speciesId = "lampion", rarity = "Secret", variant = "Dark", loyalty = 61 },
				b = { id = "b", speciesId = "tralalero_tralala", rarity = "Rare", variant = "Gold" },
			},
			pedestals = { ["1"] = "a" },
		}
		expect((Migrations.run(data, 6))).to.equal(true)
		expect(data.brainrots.a.speciesId).to.equal("tralalero_tralala")
		expect(data.brainrots.a.rarity).to.equal("Secret")
		expect(data.brainrots.a.variant).to.equal("Dark")
		expect(data.brainrots.a.loyalty).to.equal(61)
		expect(data.brainrots.b.speciesId).to.equal("tralalero_tralala")
		expect(data.pedestals["1"]).to.equal("a")
		expect(data.cash).to.equal(7)
	end)

	it("only maps to characters that have a model", function()
		for _, id in { "toastronaut", "pickelbo", "mushmallow", "lampion", "teapotamus", "thunderpuff" } do
			local data: { [string]: any } = { version = 5, brainrots = { a = { speciesId = id } } }
			Migrations.run(data, 6)
			expect(Catalog.isSpawnable(Config.Species.byId[data.brainrots.a.speciesId])).to.equal(true)
		end
	end)
end)

describe("Migrations.run", function()
	local steps = {
		function(data: { [string]: any })
			data.gold = data.coins
			data.coins = nil
		end,
		function(data: { [string]: any })
			data.gold *= 2
		end,
	}

	it("applies steps in order from the save's version", function()
		local data: { [string]: any } = { version = 1, coins = 10 }
		local ok = Migrations.run(data, 3, steps)
		expect(ok).to.equal(true)
		expect(data.version).to.equal(3)
		expect(data.gold).to.equal(20)
		expect(data.coins).to.equal(nil)
	end)

	it("is a no-op at the target version", function()
		local data: { [string]: any } = { version = 3, gold = 1 }
		expect((Migrations.run(data, 3, steps))).to.equal(true)
		expect(data.gold).to.equal(1)
	end)

	it("refuses saves from a newer build", function()
		local data: { [string]: any } = { version = 4 }
		local ok, reason = Migrations.run(data, 3, steps)
		expect(ok).to.equal(false)
		expect(reason).to.be.ok()
	end)

	it("reports a missing step", function()
		local data: { [string]: any } = { version = 1, coins = 1 }
		local ok = Migrations.run(data, 4, steps)
		expect(ok).to.equal(false)
	end)
end)

return nil
