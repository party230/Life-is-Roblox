--!strict
-- What a player owns that changes gameplay numbers. Defaults until MonetizationService fills these in,
-- so economy code never has to know about game passes directly.

local Entitlements = {}

type Provider = {
	bonusPedestals: (Player) -> number,
	incomeMultiplier: (Player) -> number,
	hasAutoCollect: (Player) -> boolean,
	hasBondCollar: (Player) -> boolean,
}

local provider: Provider = {
	bonusPedestals = function(_)
		return 0
	end,
	incomeMultiplier = function(_)
		return 1
	end,
	hasAutoCollect = function(_)
		return false
	end,
	hasBondCollar = function(_)
		return false
	end,
}

function Entitlements.setProvider(p: Provider)
	provider = p
end

-- Pedestals beyond the ones everybody has (Config.Game.START_SLOTS).
function Entitlements.bonusPedestals(player: Player): number
	return provider.bonusPedestals(player)
end

function Entitlements.incomeMultiplier(player: Player): number
	return provider.incomeMultiplier(player)
end

function Entitlements.hasAutoCollect(player: Player): boolean
	return provider.hasAutoCollect(player)
end

function Entitlements.hasBondCollar(player: Player): boolean
	return provider.hasBondCollar(player)
end

return Entitlements
