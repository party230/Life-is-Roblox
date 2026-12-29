--!strict
-- Single entry point for all tunables. Usage: `local Config = require(ReplicatedStorage.Shared.Config)`.

local Food = require("@self/Food")

export type FoodDef = Food.FoodDef

return table.freeze({
	Game = require("@self/Game"),
	Rarities = require("@self/Rarities"),
	Variants = require("@self/Variants"),
	Species = require("@self/Species"),
	Shop = require("@self/Shop"),
	Food = Food,
	Loyalty = require("@self/Loyalty"),

	Products = require("@self/Products"),
	Network = require("@self/Network"),
	Layout = require("@self/Layout"),
})
