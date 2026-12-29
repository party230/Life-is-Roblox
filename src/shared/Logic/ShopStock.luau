--!strict
-- What steps out of the portal onto the conveyor, what it costs, and which spawns set off the alarm.

local Config = require("../Config")
local Income = require("./Income")
local Roll = require("./Roll")

export type Listing = {
	id: string,
	speciesId: string,
	variant: string, -- Types.VariantId
	rarity: string, -- Types.RarityId
	price: number,
	incomePerSec: number,
	escaped: boolean, -- came back from someone's base, at a discount
}

local ShopStock = {}

-- Rarity price x mutation; escaped ones come back at ESCAPED_PRICE_MULT of that.
function ShopStock.price(rarity: string, variant: string, escaped: boolean): number
	local r = Config.Rarities.byId[rarity] or Config.Rarities.byId.Common
	local v = Config.Variants.byId[variant] or Config.Variants.byId.Normal
	local full = r.price * v.priceMult
	return math.floor((if escaped then full * Config.Shop.ESCAPED_PRICE_MULT else full) + 0.5)
end

function ShopStock.listing(
	id: string,
	speciesId: string,
	rarity: string,
	variant: string,
	escaped: boolean
): Listing
	return {
		id = id,
		speciesId = speciesId,
		variant = variant,
		rarity = rarity,
		price = ShopStock.price(rarity, variant, escaped),
		incomePerSec = Income.perSec(rarity, variant),
		escaped = escaped,
	}
end

-- The next brainrot out of the portal.
function ShopStock.roll(rng: Roll.Rng, id: string): Listing?
	local speciesId = Roll.species(rng)
	if not speciesId then
		return nil
	end
	return ShopStock.listing(id, speciesId, Roll.rarity(rng), Roll.variant(rng), false)
end

-- Mythic, Secret or any Dark: server-wide banner and an alarm at the portal.
function ShopStock.isAlert(rarity: string, variant: string): boolean
	return Config.Shop.ALERT_RARITIES[rarity] == true or Config.Shop.ALERT_VARIANTS[variant] == true
end

return ShopStock
