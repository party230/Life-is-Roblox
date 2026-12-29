--!strict
-- Brainrot records and their in-world models. All creation goes through `give`, which puts the new brainrot on a
-- pedestal (or in storage, Logic/Slots) and keeps the models in the base in sync with the save: one per pedestal.
-- A model carries Leaving = true while its runaway timer has run out (the client makes it fidget).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Brainrot = require(ReplicatedStorage.Shared.World.Brainrot)
local Config = require(ReplicatedStorage.Shared.Config)
local Slots = require(ReplicatedStorage.Shared.Logic.Slots)
local Types = require(ReplicatedStorage.Shared.Types)

local Builder = require(script.Parent.Parent.World.Builder)
local Entitlements = require(script.Parent.Parent.Entitlements)
local BaseService = require(script.Parent.BaseService)
local DataService = require(script.Parent.DataService)

local BrainrotService = {}

-- player -> brainrot id -> model
local models: { [Player]: { [string]: Model } } = {}
-- brainrots that are out of their base right now (running away / home); no model is kept for them here
local away: { [string]: boolean } = {}

function BrainrotService.newId(): string
	return HttpService:GenerateGUID(false)
end

local function clear(player: Player)
	local owned = models[player]
	if owned then
		for _, model in owned do
			model:Destroy()
		end
	end
	models[player] = nil
end

-- How many pedestals this player has open.
function BrainrotService.unlocked(player: Player): number
	return Slots.unlocked(Entitlements.bonusPedestals(player))
end

local function build(player: Player, refs: Builder.PlotRefs, b: Types.Brainrot, slot: number): Model
	local model = Brainrot.create(b.speciesId, b.rarity, b.variant)
	model:SetAttribute("BrainrotId", b.id)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute("Slot", slot)
	model:SetAttribute("Leaving", b.leaving)
	local hover = (model:GetAttribute("Hover") :: number?) or 0
	model:PivotTo(Builder.pedestalTop(refs, slot) * CFrame.new(0, hover, 0))
	model.Parent = refs.brainrots
	return model
end

-- Makes the base's pedestals and models match the save.
function BrainrotService.sync(player: Player)
	local data = DataService.get(player)
	local refs = BaseService.refsFor(player)
	if not data or not refs then
		return
	end
	local owned: { [string]: Model } = models[player] or {}
	models[player] = owned

	local wanted: { [string]: number } = {}
	for key, id in data.pedestals do
		if not away[id] and data.brainrots[id] then
			wanted[id] = tonumber(key) :: number
		end
	end
	for id, model in owned do
		if model:GetAttribute("Slot") ~= wanted[id] then
			model:Destroy()
			owned[id] = nil
		else
			model:SetAttribute("Leaving", data.brainrots[id].leaving)
		end
	end
	for id, slot in wanted do
		if not owned[id] then
			owned[id] = build(player, refs, data.brainrots[id], slot)
		end
	end
	Builder.showPedestals(refs, BrainrotService.unlocked(player), function(slot)
		local b = data.brainrots[data.pedestals[tostring(slot)] or ""]
		return if b then Config.Rarities.byId[b.rarity].color else nil
	end)
end

-- Fills free pedestals from storage, then updates the base and the player's screen. Call it whenever a pedestal
-- opens or empties.
function BrainrotService.refresh(player: Player)
	local data = DataService.get(player)
	if data then
		Slots.fill(data, BrainrotService.unlocked(player))
		BrainrotService.sync(player)
		DataService.sendSnapshot(player)
	end
end

-- Marks a brainrot as away from its base (running) so sync doesn't rebuild its model; `false` brings it back.
function BrainrotService.setAway(id: string, isAway: boolean)
	if isAway then
		away[id] = true
	else
		away[id] = nil
	end
end

-- Takes the model out of the base without destroying it (a runaway keeps its model while it runs).
function BrainrotService.detachModel(player: Player, id: string): Model?
	local owned = models[player]
	local model = owned and owned[id]
	if owned and model then
		owned[id] = nil
	end
	return model
end

-- Room on a pedestal or in storage.
function BrainrotService.hasRoom(player: Player): boolean
	local data = DataService.get(player)
	return data ~= nil and Slots.hasRoom(data, BrainrotService.unlocked(player))
end

-- Adds a brainrot to the player's save and base. Returns where it went, or nil if there was no room.
function BrainrotService.give(player: Player, brainrot: Types.Brainrot): Slots.Placed?
	local data = DataService.get(player)
	local placed = if data then Slots.add(data, brainrot, BrainrotService.unlocked(player)) else nil
	if placed then
		BrainrotService.sync(player)
		DataService.sendSnapshot(player)
	end
	return placed
end

-- Removes brainrots from the player's save entirely (sold, ran off to the belt, or ran home), then lets the best ones in
-- storage have their pedestals. Returns the records of those that were there.
function BrainrotService.take(player: Player, ids: { string }): { Types.Brainrot }
	local data = DataService.get(player)
	local taken: { Types.Brainrot } = {}
	if not data then
		return taken
	end
	for _, id in ids do
		local b = data.brainrots[id]
		if b then
			table.insert(taken, b)
			data.brainrots[id] = nil
			away[id] = nil
		end
	end
	for key, id in data.pedestals do
		if not data.brainrots[id] then
			data.pedestals[key] = nil
		end
	end
	BrainrotService.refresh(player)
	return taken
end

function BrainrotService.init() end

function BrainrotService.start()
	BaseService.assigned:connect(function(player)
		BrainrotService.sync(player)
	end)
	BaseService.released:connect(function(player, refs)
		clear(player)
		Builder.showPedestals(refs, Config.Game.START_SLOTS)
	end)
	Players.PlayerRemoving:Connect(clear)
end

return BrainrotService
