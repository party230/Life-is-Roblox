--!strict
-- Rarity tiers (design doc §3). Any character can roll any rarity: the rarity sets its price and income.
-- `weight` is the conveyor odds in percent. `price` and `income` ($ per second) are for a Normal one; mutations
-- multiply both (Config/Variants).

export type RarityId = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary" | "Mythic" | "Secret"

export type RarityDef = {
	id: RarityId,
	order: number,
	weight: number,
	price: number,
	income: number,
	color: string, -- hex; UI converts with Color3.fromHex
	style: "solid" | "rainbowRim", -- Secret: rainbow text, and a black chip with a rainbow rim
}

local list: { RarityDef } = {
	{
		id = "Common",
		order = 1,
		weight = 55,
		price = 100,
		income = 2,
		color = "#B8C0CC",
		style = "solid",
	},
	{
		id = "Uncommon",
		order = 2,
		weight = 25,
		price = 750,
		income = 10,
		color = "#4CD964",
		style = "solid",
	},
	{
		id = "Rare",
		order = 3,
		weight = 12,
		price = 5_000,
		income = 45,
		color = "#4DA3FF",
		style = "solid",
	},
	{
		id = "Epic",
		order = 4,
		weight = 5,
		price = 40_000,
		income = 250,
		color = "#B15CFF",
		style = "solid",
	},
	{
		id = "Legendary",
		order = 5,
		weight = 2.2,
		price = 350_000,
		income = 1_600,
		color = "#FFB21E",
		style = "solid",
	},
	{
		id = "Mythic",
		order = 6,
		weight = 0.7,
		price = 3_000_000,
		income = 10_000,
		color = "#FF466E",
		style = "solid",
	},
	{
		id = "Secret",
		order = 7,
		weight = 0.1,
		price = 25_000_000,
		income = 70_000,
		color = "#FFFFFF",
		style = "rainbowRim",
	},
}

local byId: { [string]: RarityDef } = {}
for _, def in list do
	byId[def.id] = table.freeze(def)
end

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
})
