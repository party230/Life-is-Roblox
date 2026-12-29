--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Catalog = require("../src/shared/Logic/Catalog")
local Config = require("../src/shared/Config")

describe("Catalog", function()
	it("resolves enabled characters to themselves", function()
		local def = Catalog.resolve("lampion")
		expect(def.id).to.equal("lampion")
		expect(Catalog.isPlaceholder(def)).to.equal(false)
	end)

	it("resolves unknown (removed) ids to the placeholder", function()
		expect(Catalog.isPlaceholder(Catalog.resolve("mugpup"))).to.equal(true)
	end)

	it("never spawns disabled or unbuilt characters", function()
		local def = table.clone(Config.Species.byId.pickelbo) :: any
		expect(Catalog.isSpawnable(def)).to.equal(true)
		def.disabled = true
		expect(Catalog.isSpawnable(def)).to.equal(false)
		def.disabled = false
		def.model = nil
		expect(Catalog.isSpawnable(def)).to.equal(false)
	end)

	it("spawns all six characters", function()
		expect(#Catalog.spawnable()).to.equal(6)
	end)

	it("names a brainrot with its mutation", function()
		expect(Catalog.fullName("thunderpuff", "Dark")).to.equal("Dark Thunderpuff")
		expect(Catalog.fullName("thunderpuff", "Normal")).to.equal("Thunderpuff")
	end)
end)

return nil
