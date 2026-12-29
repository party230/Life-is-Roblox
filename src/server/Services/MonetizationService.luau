--!strict
-- Game-pass ownership feeding Entitlements, and an idempotent ProcessReceipt for the dev products that exist so far
-- (Robux food bundles). The full store is build step 6.
-- Rules (owner): nothing purchasable stops stealing, reveals other players' loyalty, or guarantees catching a
-- runaway. Product ids in Config/Products are placeholders (0) until they're created in the Creator Dashboard.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Template = require(ReplicatedStorage.Shared.Data.Template)

local Entitlements = require(script.Parent.Parent.Entitlements)
local BrainrotService = require(script.Parent.BrainrotService)
local DataService = require(script.Parent.DataService)
local FoodService = require(script.Parent.FoodService)

local MonetizationService = {}

local P = Config.Products
local owned: { [Player]: { [string]: boolean } } = {}

local function owns(player: Player, key: string): boolean
	local passes = owned[player]
	return passes ~= nil and passes[key] == true
end

local function refreshPasses(player: Player)
	local passes: { [string]: boolean } = owned[player] or {}
	owned[player] = passes
	for _, def in P.gamePasses do
		if def.id ~= 0 and not passes[def.key] then
			local ok, has =
				pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, def.id)
			passes[def.key] = ok and has == true
		end
	end
	BrainrotService.refresh(player)
end

-- Grants a dev product to a loaded player. Returns false if it can't be granted yet.
local function grant(player: Player, key: string): boolean
	local foodId, bundle = string.match(key, "^Food_(.+)_(%d+)$")
	if foodId and bundle then
		return FoodService.grant(player, foodId, tonumber(bundle) :: number)
	end
	return false -- other products arrive with the full store
end

local function processReceipt(receipt: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	local data = player and DataService.get(player)
	if not player or not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local receiptId = tostring(receipt.PurchaseId)
	if table.find(data.grantedReceipts, receiptId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- already granted (idempotent)
	end
	local key: string? = nil
	for _, def in P.devProducts do
		if def.id ~= 0 and def.id == receipt.ProductId then
			key = def.key
			break
		end
	end
	if not key or not grant(player, key) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	table.insert(data.grantedReceipts, receiptId)
	while #data.grantedReceipts > Template.MAX_RECEIPT_HISTORY do
		table.remove(data.grantedReceipts, 1)
	end
	DataService.save(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function MonetizationService.init()
	Entitlements.setProvider({
		bonusPedestals = function(player)
			return if owns(player, "ExtraPedestals") then P.EXTRA_PEDESTALS else 0
		end,
		incomeMultiplier = function(player)
			return if owns(player, "DoubleIncome") then P.DOUBLE_INCOME_MULT else 1
		end,
		hasAutoCollect = function(player)
			return owns(player, "AutoCollect")
		end,
		hasBondCollar = function(player)
			return owns(player, "BondCollar")
		end,
	})
end

function MonetizationService.start()
	MarketplaceService.ProcessReceipt = processReceipt
	Players.PlayerAdded:Connect(function(player)
		task.spawn(refreshPasses, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(refreshPasses, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		for _, def in P.gamePasses do
			if def.id == passId then
				local passes = owned[player] or {}
				owned[player] = passes
				passes[def.key] = true
			end
		end
		BrainrotService.refresh(player)
	end)
end

return MonetizationService
