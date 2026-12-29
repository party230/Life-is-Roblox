--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Catalog = require("../src/shared/Logic/Catalog")
local Config = require("../src/shared/Config")
local Roll = require("../src/shared/Logic/Roll")

describe("Catalog", function()
	it("resolves enabled characters to themselves", function()
		local def = Catalog.resolve("tralalero_tralala")
		expect(def.id).to.equal("tralalero_tralala")
		expect(Catalog.isPlaceholder(def)).to.equal(false)
	end)

	it("resolves unknown (removed) ids to the placeholder", function()
		expect(Catalog.isPlaceholder(Catalog.resolve("mugpup"))).to.equal(true)
	end)

	it("never spawns disabled or unbuilt characters", function()
		local def = table.clone(Config.Species.byId.tung_tung_tung_sahur) :: any
		expect(Catalog.isSpawnable(def)).to.equal(true)
		def.disabled = true
		expect(Catalog.isSpawnable(def)).to.equal(false)
		def.disabled = false
		def.model = nil
		expect(Catalog.isSpawnable(def)).to.equal(false)
	end)

	it("rolls every character on the list, each equally often", function()
		local count = #Config.Species.list
		expect(#Catalog.spawnable()).to.equal(count)
		local seen: { [string]: number } = {}
		for i = 1, count do
			local id = Roll.species(function()
				return (i - 0.5) / count
			end) :: string
			seen[id] = (seen[id] or 0) + 1
		end
		for _, def in Config.Species.list do
			expect(seen[def.id]).to.equal(1)
		end
	end)

	it("names a brainrot with its mutation", function()
		expect(Catalog.fullName("cappuccino_assassino", "Dark")).to.equal("Dark Cappuccino Assassino")
		expect(Catalog.fullName("cappuccino_assassino", "Normal")).to.equal("Cappuccino Assassino")
	end)
end)

return nil
