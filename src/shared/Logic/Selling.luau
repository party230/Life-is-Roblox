--!strict
-- Selling brainrots back for cash (D43): what you get, and what can't be sold. The server decides with these; the
-- client uses the same rules to show prices and to say no before asking.

local Config = require("../Config")
local ShopStock = require("./ShopStock")

-- The parts of a brainrot that matter here (a saved record or the client's view of one).
export type Sellable = { rarity: string, variant: string, running: boolean? }

local Selling = {}

-- A share of the full price, mutation included, whatever was paid for it.
function Selling.price(rarity: string, variant: string): number
	return math.floor(ShopStock.price(rarity, variant, false) * Config.Shop.SELL_MULT + 0.5)
end

-- What selling these would pay, or nil and why not. It's all or nothing.
function Selling.check(owned: { [string]: Sellable }, ids: { string }): (number?, string?)
	if #ids == 0 then
		return nil, "Pick a brainrot to sell first."
	end
	local total = 0
	local seen: { [string]: boolean } = {}
	for _, id in ids do
		local b = owned[id]
		if not b or seen[id] then
			return nil, "Something changed, so nothing was sold. Try again!"
		end
		if b.running then
			return nil, "You can't sell one while it's running away. Catch it first!"
		end
		seen[id] = true
		total += Selling.price(b.rarity, b.variant)
	end
	for id in owned do
		if not seen[id] then
			return total, nil
		end
	end
	return nil, "You can't sell your last brainrot."
end

-- Worth a red warning before it goes: Epic or better, or any mutation.
function Selling.isSpecial(rarity: string, variant: string): boolean
	local byId = Config.Rarities.byId
	return variant ~= "Normal" or byId[rarity].order >= byId[Config.Shop.SELL_WARN_RARITY].order
end

return Selling
