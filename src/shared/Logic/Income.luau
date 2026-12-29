--!strict
-- Income maths: rarity income x mutation multiplier (cached as brainrot.incomePerSec), then x loyalty multiplier
-- (until build step 2 makes income independent of loyalty). Only brainrots standing on a pedestal earn, and never
-- while running away.

local Config = require("../Config")
local Types = require("../Types")
local Loyalty = require("./Loyalty")

local Income = {}

function Income.perSec(rarity: string, variant: string): number
	local r = Config.Rarities.byId[rarity] or Config.Rarities.byId.Common
	local v = Config.Variants.byId[variant] or Config.Variants.byId.Normal
	return r.income * v.incomeMult
end

-- Recomputes the cached incomePerSec on every brainrot (after balance changes). Returns true if any changed.
function Income.refresh(data: Types.PlayerData): boolean
	local changed = false
	for _, b in data.brainrots do
		local value = Income.perSec(b.rarity, b.variant)
		if b.incomePerSec ~= value then
			b.incomePerSec = value
			changed = true
		end
	end
	return changed
end

-- What one brainrot earns per second on a pedestal (loyalty included). A runaway earns nothing from the moment it
-- starts running; it earns again only if it's caught.
function Income.effective(b: Types.Brainrot): number
	if b.running then
		return 0
	end
	return b.incomePerSec * Loyalty.incomeMult(b.loyalty)
end

-- Base income per second from brainrots on pedestals, before pass multipliers.
function Income.basePerSec(data: Types.PlayerData): number
	local total = 0
	for _, id in data.pedestals do
		local b = data.brainrots[id]
		if b then
			total += Income.effective(b)
		end
	end
	return total
end

-- Offline earnings: OFFLINE_RATE of base income for up to OFFLINE_CAP_HOURS (doubled by Auto-Collect).
function Income.offline(perSec: number, secondsAway: number, hasAutoCollect: boolean): number
	if perSec <= 0 or secondsAway <= 0 then
		return 0
	end
	local capHours = Config.Game.OFFLINE_CAP_HOURS
	if hasAutoCollect then
		capHours *= Config.Products.AUTO_COLLECT_OFFLINE_CAP_MULT
	end
	local seconds = math.min(secondsAway, capHours * 3600)
	return math.floor(perSec * Config.Game.OFFLINE_RATE * seconds)
end

return Income
