--!strict
-- RNG for new brainrots: rarity, character and mutation are three separate rolls (any character can come at any
-- rarity). The RNG is injected for seeded tests.

local Config = require("../Config")
local Catalog = require("./Catalog")
local Income = require("./Income")
local Types = require("../Types")
local WeightedRandom = require("../Util/WeightedRandom")

export type Rng = WeightedRandom.Rng

local Roll = {}

local function weightsOf(list: { { id: string, weight: number } }): { [string]: number }
	local w: { [string]: number } = {}
	for _, def in list do
		w[def.id] = def.weight
	end
	return w
end

local RARITY_WEIGHTS = weightsOf(Config.Rarities.list :: any)
local VARIANT_WEIGHTS = weightsOf(Config.Variants.list :: any)

function Roll.rarity(rng: Rng): Types.RarityId
	return (WeightedRandom.pickKey(RARITY_WEIGHTS, rng) or "Common") :: Types.RarityId
end

function Roll.variant(rng: Rng): Types.VariantId
	return (WeightedRandom.pickKey(VARIANT_WEIGHTS, rng) or "Normal") :: Types.VariantId
end

-- Any spawnable character, equally likely. nil if nothing can spawn.
function Roll.species(rng: Rng): string?
	local list = Catalog.spawnable()
	if #list == 0 then
		return nil
	end
	return list[math.clamp(math.floor(rng() * #list) + 1, 1, #list)].id
end

-- Builds a fresh, unstolen brainrot record (the minimum runaway timer and starting loyalty).
function Roll.newBrainrot(
	id: string,
	speciesId: string,
	rarity: Types.RarityId,
	variant: Types.VariantId,
	ownerUserId: number,
	now: number
): Types.Brainrot
	return {
		id = id,
		speciesId = speciesId,
		rarity = rarity,
		variant = variant,
		incomePerSec = Income.perSec(rarity, variant),
		ownerUserId = ownerUserId,
		originalOwnerUserId = nil,
		loyalty = Config.Loyalty.START,
		oldLoyalty = nil,
		acquiredAt = now,
		lastInteractedAt = now,
		isStolen = false,
		lowLoyaltySince = nil,
		bondCollared = false,
		timerDays = Config.Loyalty.TIMER_MIN_DAYS,
		timerFullDays = Config.Loyalty.TIMER_MIN_DAYS,
		leaving = false,
		sinceFedDays = 0,
	}
end

return Roll
