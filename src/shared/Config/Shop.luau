--!strict
-- The shared conveyor (design doc §4): a red belt looping the colosseum, day and night. A new brainrot steps out of the
-- portal every SPAWN_SECONDS, walks one lap and leaves through the portal again. It can be bought at the two buy
-- points: first to pay gets it. Prices and odds are in Config/Rarities and Config/Variants; belt geometry is in
-- Config/Layout; the walking speed follows from both (Logic/Belt).

local Shop = {
	SPAWN_SECONDS = 4,
	BELT_MAX_ITEMS = 12, -- one lap takes SPAWN_SECONDS x BELT_MAX_ITEMS = 48 s
	BELT_GAP = 9, -- studs brainrots keep between them (two escaped ones fit between each pair of new ones)
	-- Buying: a brainrot is on offer while it's on the BUY_WINDOW studs of belt in front of a buy point (~3.3 s), to
	-- anyone within BUY_RADIUS studs of that point. So there's one on offer at a time, unless an escaped one walks
	-- close behind.
	BUY_WINDOW = 24,
	BUY_RADIUS = 22,
	ESCAPED_PRICE_MULT = 0.6, -- escaped brainrots come back on the belt at 60% of their normal price
	-- Selling one back pays this share of its full price. Keep it under ESCAPED_PRICE_MULT, or escaped ones could be
	-- bought and sold for a profit. SELL_WARN_RARITY and up (or any mutation) gets a red warning first.
	SELL_MULT = 0.5,
	SELL_WARN_RARITY = "Epic",
	-- Rare spawn alert: a server-wide banner and an alarm at the portal
	ALERT_RARITIES = table.freeze({ Mythic = true, Secret = true }) :: { [string]: boolean },
	ALERT_VARIANTS = table.freeze({ Dark = true }) :: { [string]: boolean },
	ALERT_SECONDS = 8,
	SERVER_UPDATE_HZ = 10, -- server positions; each client moves the brainrots smoothly itself
}

return table.freeze(Shop)
