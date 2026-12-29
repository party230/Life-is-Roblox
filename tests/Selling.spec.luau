--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Config = require("../src/shared/Config")
local Selling = require("../src/shared/Logic/Selling")
local ShopStock = require("../src/shared/Logic/ShopStock")

local function owned(): { [string]: Selling.Sellable }
	return {
		common = { rarity = "Common", variant = "Normal" },
		gold = { rarity = "Rare", variant = "Gold" },
		runner = { rarity = "Epic", variant = "Normal", running = true },
	}
end

describe("Selling", function()
	it("pays half the full price, mutation included", function()
		expect(Selling.price("Common", "Normal")).to.equal(50)
		expect(Selling.price("Uncommon", "Normal")).to.equal(375)
		expect(Selling.price("Rare", "Gold")).to.equal(5_000)
		expect(Selling.price("Common", "Rainbow")).to.equal(200)
		expect(Selling.price("Common", "Dark")).to.equal(300)
	end)

	it("never pays more than the cheapest way to get one", function()
		for _, r in Config.Rarities.list do
			for _, v in Config.Variants.list do
				expect(Selling.price(r.id, v.id) < ShopStock.price(r.id, v.id, true)).to.equal(true)
			end
		end
	end)

	it("adds up a whole pile", function()
		local total, why = Selling.check(owned(), { "common", "gold" })
		expect(total).to.equal(5_050)
		expect(why).to.equal(nil)
	end)

	it("sells nothing if any of them can't be sold", function()
		local function refuses(ids: { string }, text: string)
			local total, why = Selling.check(owned(), ids)
			expect(total).to.equal(nil)
			expect(string.find(why or "", text, 1, true) ~= nil).to.equal(true)
		end
		refuses({}, "Pick a brainrot")
		refuses({ "common", "someone-elses" }, "nothing was sold")
		refuses({ "common", "common" }, "nothing was sold")
		refuses({ "common", "runner" }, "running away")
	end)

	it("always leaves you one", function()
		local two: { [string]: Selling.Sellable } = {
			a = { rarity = "Common", variant = "Normal" },
			b = { rarity = "Common", variant = "Normal" },
		}
		local _, why = Selling.check(two, { "a", "b" })
		expect(why).to.equal("You can't sell your last brainrot.")
		expect((Selling.check(two, { "a" }))).to.equal(50)
	end)

	it("warns about Epic or better, and about any mutation", function()
		expect(Selling.isSpecial("Common", "Normal")).to.equal(false)
		expect(Selling.isSpecial("Rare", "Normal")).to.equal(false)
		expect(Selling.isSpecial("Epic", "Normal")).to.equal(true)
		expect(Selling.isSpecial("Secret", "Normal")).to.equal(true)
		expect(Selling.isSpecial("Common", "Gold")).to.equal(true)
	end)
end)

return nil
