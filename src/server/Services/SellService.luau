--!strict
-- Sells a player's brainrots back for cash. The price and what can be sold are decided here (Logic/Selling).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Logic.Catalog)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Selling = require(ReplicatedStorage.Shared.Logic.Selling)

local BrainrotService = require(script.Parent.BrainrotService)
local DataService = require(script.Parent.DataService)
local EconomyService = require(script.Parent.EconomyService)

local SellService = {}

function SellService.sell(player: Player, ids: { string })
	local data = DataService.get(player)
	if not data then
		return
	end
	local total, why = Selling.check(data.brainrots :: any, ids)
	if not total then
		Remotes.Notify:fireClient(player, "warn", why or "That can't be sold.")
		return
	end
	-- Nothing from here on yields, so the brainrots and the cash change hands together.
	local sold = BrainrotService.take(player, ids)
	EconomyService.grant(player, total)
	local what = if #sold == 1
		then Catalog.fullName(sold[1].speciesId, sold[1].variant)
		else `{#sold} brainrots`
	Remotes.Notify:fireClient(player, "good", `Sold {what} for {Format.price(total)}.`)
end

function SellService.init() end

function SellService.start()
	Remotes.SellBrainrots:connect(SellService.sell)
end

return SellService
