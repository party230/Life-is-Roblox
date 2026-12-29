--!strict
-- My Brainrots (approved mockup ui-sell-storage): everything you own, storage and pedestals on their own tabs, weakest
-- first. Tap the ones to sell, then the orange button (SellConfirm asks before anything goes).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Logic.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Selling = require(ReplicatedStorage.Shared.Logic.Selling)
local Types = require(ReplicatedStorage.Shared.Types)

local Button = require(script.Parent.Button)
local Pill = require(script.Parent.Pill)
local Portrait = require(script.Parent.Portrait)
local RarityChip = require(script.Parent.RarityChip)
local Store = require(script.Parent.Parent.Store)
local Text = require(script.Parent.Text)
local Theme = require(script.Parent.Parent.Theme)

type Scope = Fusion.Scope<typeof(Fusion)>
type Tab = "Storage" | "Pedestals"

local PANEL = Vector2.new(1160, 544)
local COLUMNS = 7
local CARD = Vector2.new(138, 150) -- plus a 4 px outline
local PITCH = Vector2.new(157, 176)
local PAD = 18 -- room for the chips, ticks and green rings that hang over the cards

local function Card(
	scope: Scope,
	b: Types.PublicBrainrot,
	index: any,
	picked: any,
	running: any,
	onClick: () -> ()
): Instance
	local variant = Config.Variants.byId[b.variant]
	return scope:New("Frame")({
		Name = "Card",
		BackgroundTransparency = 1,
		Position = scope:Computed(function(use)
			local i = use(index) - 1
			return UDim2.fromOffset(PAD + (i % COLUMNS) * PITCH.X, PAD + (i // COLUMNS) * PITCH.Y)
		end),
		Size = UDim2.fromOffset(CARD.X, CARD.Y),
		[Fusion.Children] = {
			scope:New("Frame")({ -- green ring
				BackgroundColor3 = Theme.green,
				Position = UDim2.fromOffset(-9, -9),
				Size = UDim2.new(1, 18, 1, 18),
				Visible = picked,
				[Fusion.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0, 25) }) },
			}),
			scope:New("TextButton")({
				Name = "Pick",
				Text = "",
				AutoButtonColor = false,
				BackgroundColor3 = scope:Computed(function(use)
					return if use(picked) then Theme.lighten(Theme.green, 0.82) else Theme.white
				end),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
				[Fusion.OnEvent("Activated")] = onClick,
				[Fusion.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0, 16) }),
					scope:New("UIStroke")({
						Color = Theme.ink,
						Thickness = 4,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					Portrait(scope, {
						speciesId = b.speciesId,
						rarity = b.rarity,
						variant = b.variant,
						size = Vector2.new(CARD.X - 12, 78),
						position = UDim2.fromOffset(6, 6),
						radius = 12,
					}),
					Text(scope, {
						text = Catalog.resolve(b.speciesId).displayName,
						size = 17,
						fit = true,
						width = CARD.X - 6,
						color = Theme.ink,
						outline = false,
						position = UDim2.fromOffset(CARD.X / 2, 86),
						anchor = Vector2.new(0.5, 0),
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							return if use(running) then "Running away!" else variant.id
						end),
						size = 13,
						body = true,
						color = scope:Computed(function(use)
							return if use(running)
								then Theme.red
								else Theme.variantText[variant.id] or Theme.muted
						end),
						position = UDim2.fromOffset(CARD.X / 2, 107),
						anchor = Vector2.new(0.5, 0),
					}),
					Text(scope, {
						text = Format.price(Selling.price(b.rarity, b.variant)),
						size = 20,
						color = Theme.moneyDark,
						outline = false,
						position = UDim2.fromOffset(CARD.X / 2, 122),
						anchor = Vector2.new(0.5, 0),
					}),
				},
			}),
			RarityChip(scope, b.rarity, 13, UDim2.fromOffset(-12, -12), true, 3),
			Pill(scope, { -- tick
				size = UDim2.fromOffset(28, 28),
				position = UDim2.new(1, -20, 0, -11),
				color = Theme.green,
				visible = picked,
				zIndex = 3,
				children = {
					Text(scope, {
						text = "✓",
						size = 18,
						position = UDim2.fromScale(0.5, 0.5),
						anchor = Vector2.new(0.5, 0.5),
					}),
				},
			}),
		},
	})
end

local function StoragePanel(scope: Scope, store: Store.Store): Instance
	local tab = scope:Value("Storage" :: Tab)
	local picks = scope:Value({} :: { [string]: boolean })

	-- Brainrots on the open tab, weakest first (nothing is listed or built while the panel is closed)
	local byId = scope:Computed(function(use): { [string]: Types.PublicBrainrot }
		return Store.byId(use(store.brainrots))
	end)
	local shown = scope:Computed(function(use): { string }
		if not use(store.storageVisible) then
			return {}
		end
		local onPedestal = use(tab) == "Pedestals"
		local list: { Types.PublicBrainrot } = {}
		for _, b in use(byId) do
			if (b.slot ~= nil) == onPedestal then
				table.insert(list, b)
			end
		end
		table.sort(list, Store.weakerFirst)
		local ids: { string } = {}
		for i, b in list do
			ids[i] = b.id
		end
		return ids
	end)
	-- What's picked and still on this tab
	local selected = scope:Computed(function(use): { string }
		local ids: { string } = {}
		for _, id in use(shown) do
			if use(picks)[id] then
				table.insert(ids, id)
			end
		end
		return ids
	end)

	local function pick(ids: { string }, on: boolean)
		local new: { [string]: boolean } = table.clone(Fusion.peek(picks))
		for _, id in ids do
			new[id] = on
		end
		picks:set(new)
	end
	local function open(name: Tab)
		tab:set(name)
		picks:set({})
	end
	local function close()
		store.storageVisible:set(false)
		open("Storage")
	end
	local function toggle(id: string)
		local b = Fusion.peek(byId)[id]
		if b and b.running then
			store.pushToast("warn", "It's running away! Catch it first.")
			return
		end
		pick({ id }, not Fusion.peek(picks)[id])
	end
	local function pickPlainCommons()
		local ids: { string } = {}
		for _, id in Fusion.peek(shown) do
			local b = Fusion.peek(byId)[id]
			if b.rarity == "Common" and b.variant == "Normal" and not b.running then
				table.insert(ids, id)
			end
		end
		if #ids == 0 then
			store.pushToast("info", "No plain Commons here.")
		end
		pick(ids, true)
	end

	local function TabButton(name: Tab, x: number, width: number, label: any): Instance
		return Button(scope, {
			size = Vector2.new(width, 50),
			position = UDim2.fromOffset(x, 46),
			color = scope:Computed(function(use)
				return if use(tab) == name then Theme.yellow else Theme.white
			end),
			text = label,
			textSize = 21,
			onClick = function()
				open(name)
			end,
		})
	end

	return scope:New("Frame")({
		Name = "StoragePanel",
		BackgroundColor3 = Color3.fromHex("#0B0A1E"),
		BackgroundTransparency = 0.45,
		Size = UDim2.fromScale(1, 1),
		Visible = store.storageVisible,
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
				position = UDim2.new(0.5, 0, 0.5, 44),
				radius = 28,
				strokeThickness = 5,
				color = Theme.panel,
				children = {
					scope:New("TextButton")({ -- a tap between the cards isn't a tap outside
						Text = "",
						BackgroundTransparency = 1,
						AutoButtonColor = false,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 0,
					}),
					Pill(scope, {
						size = UDim2.fromOffset(410, 68),
						anchor = Vector2.new(0.5, 0.5),
						position = UDim2.fromScale(0.5, 0),
						radius = 24,
						strokeThickness = 5,
						color = Theme.orange,
						children = {
							Text(scope, {
								text = "MY BRAINROTS",
								size = 38,
								position = UDim2.fromScale(0.5, 0.5),
								anchor = Vector2.new(0.5, 0.5),
							}),
						},
					}),
					Button(scope, {
						size = Vector2.new(68, 68),
						anchor = Vector2.new(0.5, 0.5),
						position = UDim2.new(1, -10, 0, 4),
						color = Theme.red,
						text = "✕",
						textSize = 34,
						onClick = close,
					}),
					TabButton(
						"Storage",
						26,
						210,
						scope:Computed(function(use)
							return `Storage {use(store.storageCount)}/{Config.Game.STORAGE_SLOTS}`
						end)
					),
					TabButton(
						"Pedestals",
						250,
						224,
						scope:Computed(function(use)
							return `Pedestals {use(store.placedCount)}/{use(store.slotsUnlocked)}`
						end)
					),
					Text(scope, {
						text = "Tap the ones you want to sell",
						size = 20,
						body = true,
						color = Theme.muted,
						align = Enum.TextXAlignment.Right,
						position = UDim2.new(1, -30, 0, 58),
						anchor = Vector2.new(1, 0),
					}),
					Text(scope, {
						text = scope:Computed(function(use)
							return if use(tab) == "Storage"
								then "Nothing in storage. The ones that don't fit on your pedestals wait here."
								else "No brainrots yet. Buy your first one from the belt!"
						end),
						size = 22,
						body = true,
						color = Theme.muted,
						position = UDim2.fromOffset(PANEL.X / 2, 260),
						anchor = Vector2.new(0.5, 0),
						visible = scope:Computed(function(use)
							return #use(shown) == 0
						end),
					}),
					scope:New("ScrollingFrame")({
						Name = "Grid",
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						ClipsDescendants = true,
						Position = UDim2.fromOffset(12, 104),
						Size = UDim2.new(1, -20, 0, 352),
						-- fixed sizes on purpose: AutomaticCanvasSize goes wrong under a UIScale
						CanvasSize = scope:Computed(function(use)
							return UDim2.fromOffset(0, math.ceil(#use(shown) / COLUMNS) * PITCH.Y + PAD)
						end),
						ScrollingDirection = Enum.ScrollingDirection.Y,
						ScrollBarThickness = 9,
						ScrollBarImageColor3 = Color3.fromHex("#B9B0A0"),
						[Fusion.Children] = scope:ForValues(shown, function(_, inner: any, id: string)
							return Card(
								inner,
								Fusion.peek(byId)[id],
								inner:Computed(function(use): number
									return table.find(use(shown), id) or 1
								end),
								inner:Computed(function(use): boolean
									return use(picks)[id] == true
								end),
								inner:Computed(function(use): boolean
									local b = use(byId)[id]
									return if b then b.running else false
								end),
								function()
									toggle(id)
								end
							)
						end),
					}),
					Button(scope, {
						size = Vector2.new(250, 56),
						position = UDim2.fromOffset(26, 470),
						color = Theme.white,
						text = "+ Plain Commons",
						textSize = 21,
						onClick = pickPlainCommons,
					}),
					Button(scope, {
						size = Vector2.new(110, 56),
						position = UDim2.fromOffset(290, 470),
						color = Theme.white,
						text = "Clear",
						textSize = 21,
						onClick = function()
							picks:set({})
						end,
					}),
					Button(scope, {
						size = Vector2.new(336, 60),
						position = UDim2.fromOffset(PANEL.X - 362, 468),
						color = Theme.orange,
						text = scope:Computed(function(use)
							local ids = use(selected)
							local total = 0
							for _, id in ids do
								local b = use(byId)[id]
								total += Selling.price(b.rarity, b.variant)
							end
							return if #ids > 0 then `SELL {#ids} for {Format.price(total)}` else "SELL"
						end),
						textSize = 26,
						enabled = scope:Computed(function(use)
							return #use(selected) > 0
						end),
						onClick = function()
							Store.askToSell(store, Fusion.peek(selected))
						end,
					}),
				},
			}),
		},
	})
end

return StoragePanel
