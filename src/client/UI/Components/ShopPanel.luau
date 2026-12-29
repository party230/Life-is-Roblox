--!strict
-- Conveyor shop panel (approved mockup 02): the five brainrots on the belt that reach a buy point next, with how long
-- until each can be bought, can't-afford / no-room states, and the odds behind the "i". Buying needs you to stand at
-- a BUY HERE sign (the server checks); the same purchase works from the prompt on the brainrot itself.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Belt = require(ReplicatedStorage.Shared.Logic.Belt)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local WeightedRandom = require(ReplicatedStorage.Shared.Util.WeightedRandom)

local Button = require(script.Parent.Button)
local Pill = require(script.Parent.Pill)
local Preview = require(script.Parent.Preview)
local RarityChip = require(script.Parent.RarityChip)
local Store = require(script.Parent.Parent.Store)
local Text = require(script.Parent.Text)
local Theme = require(script.Parent.Parent.Theme)

type Scope = Fusion.Scope<typeof(Fusion)>

local PANEL = Vector2.new(1060, 512)
local CARD = Vector2.new(182, 300)
local SHOWN = 5

local function oddsLine(defs: { any }): string
	local weights: { [string]: number } = {}
	for _, def in defs do
		weights[def.id] = def.weight
	end
	local odds = WeightedRandom.odds(weights)
	local parts: { string } = {}
	for _, def in defs do
		table.insert(parts, `{def.id} {string.format("%.3g", odds[def.id] * 100)}%`)
	end
	return table.concat(parts, " · ")
end

-- Seconds until this brainrot can be bought (0 = right now).
local function wait(listing: Types.PublicListing, now: number): number
	return Belt.secondsToOffer(Belt.walked(listing.startDist, now - listing.startAt))
end

-- The line under the income: what's special about it, else how fast it pays back.
local function noteFor(listing: Types.PublicListing): (string, Color3)
	if listing.escaped then
		return `ESCAPED! {math.floor((1 - Config.Shop.ESCAPED_PRICE_MULT) * 100 + 0.5)}% OFF`, Theme.orange
	end
	local variant = Config.Variants.byId[listing.variant]
	if variant and variant.displayName ~= "" then
		return `{variant.displayName}: x{variant.incomeMult} income`, Theme.purple
	end
	return Format.payback(listing.price, listing.incomePerSec), Theme.muted
end

local function Card(scope: Scope, store: Store.Store, listing: Types.PublicListing, shown: any): Instance
	local species = Config.Species.byId[listing.speciesId]
	local rc = Theme.rarity(listing.rarity)
	local note, noteColor = noteFor(listing)
	local full = scope:Computed(function(use)
		return use(store.placedCount) >= use(store.slotsUnlocked)
			and use(store.storageCount) >= Config.Game.STORAGE_SLOTS
	end)
	local short = scope:Computed(function(use)
		return math.max(0, listing.price - use(store.cash))
	end)
	local seconds = scope:Computed(function(use)
		return math.ceil(wait(listing, use(store.now)))
	end)
	local buttonText = scope:Computed(function(use)
		if use(full) then
			return "No room"
		elseif use(short) > 0 then
			return "Need " .. Format.price(use(short))
		elseif use(seconds) > 0 then
			return `{Format.price(listing.price)} in {use(seconds)}s`
		end
		return `Buy {Format.price(listing.price)}`
	end)
	local buyable = scope:Computed(function(use)
		return not use(full) and use(short) <= 0 and use(seconds) <= 0
	end)

	local children: { any } = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0, 20) }),
		scope:New("UIStroke")({
			Color = Theme.ink,
			Thickness = 4.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		-- stage
		scope:New("Frame")({
			BackgroundColor3 = Theme.lighten(
				if Theme.isRainbowRim(listing.rarity) then Theme.purple else rc,
				0.7
			),
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(162, 132),
			[Fusion.Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(0, 14) }),
				Preview(scope, listing.speciesId, listing.rarity, listing.variant, Vector2.new(162, 132)),
			},
		}),
		RarityChip(scope, listing.rarity, 13, UDim2.fromOffset(12, 14)),
		Text(scope, {
			text = species.displayName,
			size = 24,
			color = Theme.ink,
			outline = false,
			position = UDim2.fromOffset(91, 160),
			anchor = Vector2.new(0.5, 0.5),
		}),
		Text(scope, {
			text = Format.perSec(listing.incomePerSec),
			size = 21,
			color = Theme.moneyGreen,
			outline = false,
			position = UDim2.fromOffset(91, 186),
			anchor = Vector2.new(0.5, 0.5),
		}),
		Text(scope, {
			text = note,
			size = 15,
			body = true,
			color = noteColor,
			position = UDim2.fromOffset(91, 208),
			anchor = Vector2.new(0.5, 0.5),
		}),
		Button(scope, {
			size = Vector2.new(154, 62),
			position = UDim2.fromOffset(14, 228),
			color = Theme.green,
			enabled = buyable,
			text = buttonText,
			textSize = 19,
			onClick = function()
				Remotes.BuyListing:fire(listing.id)
			end,
		}),
	}
	return scope:New("Frame")({
		Name = "Card",
		BackgroundColor3 = Theme.white,
		Position = scope:Computed(function(use)
			local index = table.find(use(shown), listing) or 1
			return UDim2.fromOffset((index - 1) * 200, 0)
		end),
		Size = UDim2.fromOffset(CARD.X, CARD.Y),
		[Fusion.Children] = children,
	})
end

local function ShopPanel(scope: Scope, store: Store.Store): Instance
	-- the next ones to reach a buy point (nothing is built while the panel is closed)
	local shown = scope:Computed(function(use): { Types.PublicListing }
		if not use(store.shopVisible) then
			return {}
		end
		local now = use(store.now)
		local list = table.clone(use(store.listings))
		table.sort(list, function(a, b)
			return wait(a, now) < wait(b, now)
		end)
		return table.move(list, 1, SHOWN, 1, {})
	end)
	local showOdds = scope:Value(false)
	local close = function()
		store.shopVisible:set(false)
	end

	return scope:New("Frame")({
		Name = "ShopPanel",
		BackgroundColor3 = Color3.fromHex("#0B0A1E"),
		BackgroundTransparency = 0.45,
		Size = UDim2.fromScale(1, 1),
		Visible = store.shopVisible,
		ZIndex = 10,
		[Fusion.Children] = {
			scope:New("TextButton")({ -- tap outside to close
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				[Fusion.OnEvent("Activated")] = close,
			}),
			Pill(scope, {
				size = UDim2.fromOffset(PANEL.X, PANEL.Y),
				anchor = Vector2.new(0.5, 0.5),
				position = UDim2.new(0.5, 0, 0.5, 40),
				radius = 28,
				strokeThickness = 5,
				color = Theme.panel,
				children = {
					-- header ribbon
					Pill(scope, {
						size = UDim2.fromOffset(460, 70),
						anchor = Vector2.new(0.5, 0.5),
						position = UDim2.new(0.5, 0, 0, 0),
						radius = 24,
						strokeThickness = 5,
						color = Theme.pink,
						children = {
							Text(scope, {
								text = "ON THE BELT",
								size = 38,
								position = UDim2.fromScale(0.5, 0.5),
								anchor = Vector2.new(0.5, 0.5),
							}),
						},
					}),
					-- close
					Button(scope, {
						size = Vector2.new(68, 68),
						anchor = Vector2.new(0.5, 0.5),
						position = UDim2.new(1, -10, 0, 4),
						color = Theme.red,
						text = "✕",
						textSize = 34,
						onClick = close,
					}),
					-- top row
					Text(scope, {
						text = scope:Computed(function(use)
							local seconds = math.max(0, math.ceil(use(store.nextSpawnAt) - use(store.now)))
							return `Buy at a BUY HERE sign as it walks by · next one in {seconds}s`
						end),
						size = 22,
						body = true,
						color = Theme.ink,
						position = UDim2.fromOffset(34, 64),
						anchor = Vector2.new(0, 0.5),
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							local stored = use(store.storageCount)
							local line = `{use(store.placedCount)} / {use(store.slotsUnlocked)} pedestals`
							return if stored > 0 then `{line} · {stored} in storage` else line
						end),
						size = 22,
						body = true,
						color = Theme.ink,
						position = UDim2.new(1, -34, 0, 64),
						anchor = Vector2.new(1, 0.5),
					}),
					-- belt
					scope:New("Frame")({
						BackgroundColor3 = Theme.belt,
						Position = UDim2.fromOffset(20, 104 + 18),
						Size = UDim2.new(1, -40, 0, 300),
						[Fusion.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0, 18) }),
							scope:New("UIStroke")({ Color = Theme.ink, Thickness = 4.5 }),
						},
					}),
					scope:New("Frame")({
						BackgroundColor3 = Theme.beltDark,
						Position = UDim2.fromOffset(20, 104 + 322),
						Size = UDim2.new(1, -40, 0, 36),
						[Fusion.Children] = {
							scope:New("UICorner")({ CornerRadius = UDim.new(0, 12) }),
							scope:New("UIStroke")({ Color = Theme.ink, Thickness = 4 }),
						},
					}),
					scope:New("Frame")({
						Name = "Cards",
						BackgroundTransparency = 1,
						Position = UDim2.fromOffset(40, 104),
						Size = UDim2.new(1, -80, 0, CARD.Y),
						[Fusion.Children] = scope:ForValues(
							shown,
							function(_, inner, listing: Types.PublicListing)
								return Card(inner, store, listing, shown)
							end
						),
					}),
					-- odds footer
					Button(scope, {
						size = Vector2.new(44, 44),
						position = UDim2.new(0, 32, 1, -49),
						color = Theme.blue,
						text = "i",
						textSize = 24,
						onClick = function()
							showOdds:set(not Fusion.peek(showOdds))
						end,
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							return if use(showOdds)
								then oddsLine(Config.Rarities.list) .. "\n" .. oddsLine(Config.Variants.list)
								else "Odds"
						end),
						size = 14, -- two lines have to fit under the belt
						body = true,
						color = Theme.ink,
						align = Enum.TextXAlignment.Left,
						position = UDim2.new(0, 86, 1, -26),
						anchor = Vector2.new(0, 0.5),
					}),
				},
			}),
		},
	})
end

return ShopPanel
