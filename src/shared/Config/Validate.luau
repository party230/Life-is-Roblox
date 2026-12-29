--!strict
-- Sanity checks for Config. Returns (errors, warnings). Run by the unit tests and at server boot.
-- Takes the config as a parameter so tests can feed it broken copies.

export type Result = { errors: { string }, warnings: { string } }

local Validate = {}

local function sumWeights(weights: { [string]: number }): number
	local total = 0
	for _, w in weights do
		total += w
	end
	return total
end

function Validate.run(config: any): Result
	local errors: { string } = {}
	local warnings: { string } = {}
	local function err(msg: string)
		table.insert(errors, msg)
	end

	local g = config.Game
	if g.DAY_LENGTH <= 0 or g.NIGHT_LENGTH <= 0 then
		err("cycle phase lengths must be positive")
	end
	if g.START_SLOTS + config.Products.EXTRA_PEDESTALS > g.MAX_SLOTS then
		err("MAX_SLOTS leaves no room for the +4 Pedestals pass")
	end
	if #config.Layout.SLOTS ~= g.MAX_SLOTS then
		err(`Layout.SLOTS has {#config.Layout.SLOTS} pedestals but MAX_SLOTS is {g.MAX_SLOTS}`)
	end
	if g.OFFLINE_RATE < 0 or g.OFFLINE_RATE > 1 then
		err("OFFLINE_RATE must be in [0, 1]")
	end
	-- Loyalty / timer (D39)
	local lc = config.Loyalty
	if lc.TIMER_MIN_DAYS <= 0 or lc.TIMER_MIN_DAYS > lc.MAX_TIMER_DAYS then
		err("Loyalty: TIMER_MIN_DAYS must be in (0, MAX_TIMER_DAYS]")
	end
	if not (lc.TIMER_RED < lc.TIMER_YELLOW and lc.TIMER_YELLOW < 1) then
		err("Loyalty: timer bar thresholds must satisfy RED < YELLOW < 1")
	end
	local lastX, lastY = -1, 0
	for _, point in lc.INCOME_CURVE do
		if point[1] <= lastX or point[2] < lastY then
			err("Loyalty.INCOME_CURVE must increase")
		end
		lastX, lastY = point[1], point[2]
	end
	if lc.START > lc.MAX or lc.STOLEN_START > lc.MAX or lc.RETURN_HOME_THRESHOLD > lc.MAX then
		err("Loyalty: START / STOLEN_START / RETURN_HOME_THRESHOLD must be <= MAX")
	end

	-- Food: every food is sold somehow; Premium is Robux only
	for _, food in config.Food.list do
		if food.cash == nil and food.robux == nil then
			err(`food {food.id} has neither a cash nor a Robux price`)
		end
		if food.tab == "Premium" and food.cash ~= nil then
			err(`premium food {food.id} must be Robux only`)
		end
	end

	-- Rarities: a dearer tier earns more
	local rarityIds: { [string]: boolean } = {}
	local rarityWeights: { [string]: number } = {}
	local last: any = nil
	for _, r in config.Rarities.list do
		rarityIds[r.id] = true
		rarityWeights[r.id] = r.weight
		if r.weight < 0 or r.income <= 0 or r.price <= 0 then
			err(`rarity {r.id} has invalid numbers`)
		end
		if last and (r.order <= last.order or r.price <= last.price or r.income <= last.income) then
			err(`rarity {r.id} must come after {last.id} and cost and earn more`)
		end
		last = r
	end
	if sumWeights(rarityWeights) <= 0 then
		err("rarity weights sum to zero")
	end

	-- Mutations
	local variantIds: { [string]: boolean } = {}
	local variantWeights: { [string]: number } = {}
	for _, v in config.Variants.list do
		variantIds[v.id] = true
		variantWeights[v.id] = v.weight
		if v.incomeMult <= 0 or v.priceMult <= 0 or v.weight < 0 then
			err(`variant {v.id} has invalid numbers`)
		end
	end
	if not variantIds.Normal then
		err("variants must include Normal")
	end
	if sumWeights(variantWeights) <= 0 then
		err("variant weights sum to zero")
	end

	-- Species
	local seenIds: { [string]: boolean } = {}
	local spawnable = 0
	for _, s in config.Species.list do
		if seenIds[s.id] then
			err(`duplicate species id {s.id}`)
		end
		seenIds[s.id] = true
		if not string.match(s.id, "^[a-z0-9_]+$") then
			err(`species id {s.id} must be lowercase snake_case`)
		end
		if s.model and not s.disabled then
			spawnable += 1
		end
	end
	if spawnable < 1 then
		err("no species can spawn")
	end

	-- Conveyor
	local shop, layout = config.Shop, config.Layout
	local spacing = 2 * math.pi * layout.BELT.radius / shop.BELT_MAX_ITEMS
	if shop.BUY_WINDOW >= spacing then
		err(`Shop.BUY_WINDOW must be shorter than the gap between brainrots ({math.floor(spacing)} studs)`)
	end
	if shop.ESCAPED_PRICE_MULT <= 0 or shop.ESCAPED_PRICE_MULT > 1 then
		err("Shop.ESCAPED_PRICE_MULT must be in (0, 1]")
	end
	if shop.SELL_MULT <= 0 or shop.SELL_MULT >= shop.ESCAPED_PRICE_MULT then
		err("Shop.SELL_MULT must be in (0, ESCAPED_PRICE_MULT), or escaped brainrots sell for a profit")
	end
	if not rarityIds[shop.SELL_WARN_RARITY] then
		err(`Shop.SELL_WARN_RARITY: unknown rarity {shop.SELL_WARN_RARITY}`)
	end
	for id in shop.ALERT_RARITIES do
		if not rarityIds[id] then
			err(`Shop.ALERT_RARITIES: unknown rarity {id}`)
		end
	end
	for id in shop.ALERT_VARIANTS do
		if not variantIds[id] then
			err(`Shop.ALERT_VARIANTS: unknown variant {id}`)
		end
	end
	if layout.BELT.radius - layout.BELT.width / 2 <= layout.ARENA.outer then
		err("Layout.BELT must run outside the colosseum")
	end
	if #layout.BUY_POINTS < 1 then
		err("Layout.BUY_POINTS is empty")
	end

	-- Products
	local seenProductIds: { [number]: string } = {}
	local placeholders = 0
	local function checkProduct(kind: string, def: { key: string, id: number, robux: number })
		if def.robux <= 0 then
			err(`{kind} {def.key} has no price`)
		end
		if def.id == 0 then
			placeholders += 1
		elseif seenProductIds[def.id] then
			err(`{kind} {def.key} reuses id {def.id} from {seenProductIds[def.id]}`)
		else
			seenProductIds[def.id] = def.key
		end
	end
	for _, def in config.Products.gamePasses do
		checkProduct("game pass", def)
	end
	for _, def in config.Products.devProducts do
		checkProduct("dev product", def)
	end
	if placeholders > 0 then
		table.insert(warnings, `{placeholders} product(s) still use placeholder id 0`)
	end

	return { errors = errors, warnings = warnings }
end

return Validate
