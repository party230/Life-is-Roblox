--!strict
-- "Are you sure?" before every sale (approved mockup ui-sell-confirm), from the brainrot card or from storage. It shuts
-- by itself if one of them can't be sold any more (Store).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Logic.Catalog)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Selling = require(ReplicatedStorage.Shared.Logic.Selling)
local Types = require(ReplicatedStorage.Shared.Types)

local Button = require(script.Parent.Button)
local Pill = require(script.Parent.Pill)
local Portrait = require(script.Parent.Portrait)
local Store = require(script.Parent.Parent.Store)
local Text = require(script.Parent.Text)
local Theme = require(script.Parent.Parent.Theme)

type Scope = Fusion.Scope<typeof(Fusion)>
type Offer = { list: { Types.PublicBrainrot }, total: number } -- weakest first

local PANEL = Vector2.new(660, 396)
local FACE = 92
local PITCH = 116
local TILES = 5 -- more than this shows the best ones and "+N"

-- "Includes an Epic Gold Brr Brr Patapim!", naming the most valuable one worth a warning.
local function warningFor(list: { Types.PublicBrainrot }): string
	local best: Types.PublicBrainrot? = nil
	local count = 0
	for _, b in list do
		if Selling.isSpecial(b.rarity, b.variant) then
			best = b
			count += 1
		end
	end
	if not best then
		return ""
	end
	local name = Catalog.fullName(best.speciesId, best.variant)
	if Selling.isSpecial(best.rarity, "Normal") then
		name = `{best.rarity} {name}`
	end
	local article = if string.find(name, "^[AEIOU]") then "an" else "a"
	local more = if count > 1
		then ` and {count - 1} more special {if count == 2 then "one" else "ones"}`
		else ""
	return `Includes {article} {name}{more}!`
end

local function Faces(scope: Scope, list: { Types.PublicBrainrot }): { Instance }
	local out: { Instance } = {}
	local shown = list
	if #list > TILES then
		shown = table.move(list, #list - TILES + 2, #list, 1, {})
	end
	local tiles = math.min(#list, TILES)
	local left = PANEL.X / 2 - (tiles * PITCH) / 2
	for i, b in shown do
		local x = left + (i - 1) * PITCH
		table.insert(
			out,
			Portrait(scope, {
				speciesId = b.speciesId,
				rarity = b.rarity,
				variant = b.variant,
				size = Vector2.new(FACE, FACE),
				position = UDim2.fromOffset(x + (PITCH - FACE) / 2, 62),
				radius = 16,
				stroke = true,
			})
		)
		table.insert(
			out,
			Text(scope, {
				text = Catalog.fullName(b.speciesId, b.variant),
				size = 15,
				fit = true,
				width = PITCH - 4,
				height = 36, -- two lines
				color = Theme.ink,
				outline = false,
				position = UDim2.fromOffset(x + PITCH / 2, 160),
				anchor = Vector2.new(0.5, 0),
			})
		)
	end
	if #shown < #list then
		table.insert(
			out,
			Text(scope, {
				text = `+{#list - #shown}`,
				size = 34,
				color = Theme.ink,
				outline = false,
				position = UDim2.fromOffset(left + (tiles - 0.5) * PITCH, 62 + FACE / 2),
				anchor = Vector2.new(0.5, 0.5),
			})
		)
	end
	return out
end

local function SellConfirm(scope: Scope, store: Store.Store): Instance
	local offer = scope:Computed(function(use): Offer?
		local ids = use(store.pendingSale)
		if not ids then
			return nil
		end
		local owned = Store.byId(use(store.brainrots))
		local total = Selling.check(owned :: any, ids)
		if not total then
			return nil
		end
		local list: { Types.PublicBrainrot } = {}
		for i, id in ids do
			list[i] = owned[id]
		end
		table.sort(list, Store.weakerFirst)
		return { list = list, total = total }
	end)
	local close = function()
		store.pendingSale:set(nil)
	end
	local one = scope:Computed(function(use)
		local o = use(offer)
		return o ~= nil and #o.list == 1
	end)

	return scope:New("Frame")({
		Name = "SellConfirm",
		BackgroundColor3 = Color3.fromHex("#0B0A1E"),
		BackgroundTransparency = 0.45,
		Size = UDim2.fromScale(1, 1),
		Visible = scope:Computed(function(use)
			return use(offer) ~= nil
		end),
		ZIndex = 30,
		[Fusion.Children] = {
			scope:New("TextButton")({ -- tap outside to keep them
				Text = "",
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				[Fusion.OnEvent("Activated")] = close,
			}),
			Pill(scope, {
				size = UDim2.fromOffset(PANEL.X, PANEL.Y),
				anchor = Vector2.new(0.5, 0.5),
				position = UDim2.new(0.5, 0, 0.5, 16),
				radius = 28,
				strokeThickness = 5,
				color = Theme.panel,
				children = {
					scope:New("TextButton")({ -- a tap on the panel isn't a tap outside
						Text = "",
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 0,
					}),
					Pill(scope, {
						size = UDim2.fromOffset(490, 68),
						anchor = Vector2.new(0.5, 0.5),
						position = UDim2.fromScale(0.5, 0),
						radius = 24,
						strokeThickness = 5,
						color = Theme.orange,
						children = {
							Text(scope, {
								text = scope:Computed(function(use)
									local o = use(offer)
									if not o or #o.list == 1 then
										return "SELL THIS BRAINROT?"
									end
									return `SELL {#o.list} BRAINROTS?`
								end),
								size = 36,
								position = UDim2.fromScale(0.5, 0.5),
								anchor = Vector2.new(0.5, 0.5),
							}),
						},
					}),
					scope:New("Frame")({
						Name = "Faces",
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						[Fusion.Children] = scope:Computed(function(use, inner: any): { Instance }
							local o = use(offer)
							return if o then Faces(inner, o.list) else {}
						end),
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							local o = use(offer)
							return if o then `+{Format.price(o.total)}` else ""
						end),
						size = 44,
						color = Theme.moneyDark,
						outline = false,
						position = UDim2.fromOffset(PANEL.X / 2, 196),
						anchor = Vector2.new(0.5, 0),
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							return if use(one) then "You can't get it back." else "You can't get them back."
						end),
						size = 20,
						body = true,
						color = Theme.muted,
						position = UDim2.fromOffset(PANEL.X / 2, 246),
						anchor = Vector2.new(0.5, 0),
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							local o = use(offer)
							return if o then warningFor(o.list) else ""
						end),
						size = 19,
						fit = true,
						width = PANEL.X - 48,
						color = Theme.red,
						outline = false,
						position = UDim2.fromOffset(PANEL.X / 2, 272),
						anchor = Vector2.new(0.5, 0),
					}),
					Button(scope, {
						size = Vector2.new(250, 62),
						position = UDim2.fromOffset(40, 312),
						color = Theme.white,
						text = scope:Computed(function(use)
							return if use(one) then "Keep it" else "Keep them"
						end),
						textSize = 26,
						onClick = close,
					}),
					Button(scope, {
						size = Vector2.new(250, 62),
						position = UDim2.fromOffset(PANEL.X - 290, 312),
						color = Theme.orange,
						text = "SELL",
						textSize = 30,
						onClick = function()
							local ids = Fusion.peek(store.pendingSale)
							if ids then
								Remotes.SellBrainrots:fire(ids)
								close()
							end
						end,
					}),
				},
			}),
		},
	})
end

return SellConfirm
