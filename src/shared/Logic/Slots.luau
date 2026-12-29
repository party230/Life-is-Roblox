--!strict
-- Pedestals. Slot keys are strings "1".."16" in saves (DataStore JSON can't hold sparse arrays) and open in order:
-- START_SLOTS from the start, then one by one with the +4 Pedestals pass and rebirths. `unlocked` = how many are open.
-- Your best earners always stand on the pedestals; the rest wait in storage, where they earn nothing.

local Config = require("../Config")
local Types = require("../Types")

local Slots = {}

-- Pedestals open with `bonus` extra ones (pass, rebirths).
function Slots.unlocked(bonus: number): number
	return math.min(Config.Game.START_SLOTS + bonus, Config.Game.MAX_SLOTS)
end

function Slots.firstFree(data: Types.PlayerData, unlocked: number): number?
	for i = 1, unlocked do
		if data.pedestals[tostring(i)] == nil then
			return i
		end
	end
	return nil
end

function Slots.slotOf(data: Types.PlayerData, brainrotId: string): number?
	for key, id in data.pedestals do
		if id == brainrotId then
			return tonumber(key)
		end
	end
	return nil
end

function Slots.placedCount(data: Types.PlayerData): number
	local n = 0
	for _ in data.pedestals do
		n += 1
	end
	return n
end

-- Brainrots in storage (not on a pedestal).
local function stored(data: Types.PlayerData): { Types.Brainrot }
	local onPedestal: { [string]: boolean } = {}
	for _, id in data.pedestals do
		onPedestal[id] = true
	end
	local out: { Types.Brainrot } = {}
	for id, b in data.brainrots do
		if not onPedestal[id] then
			table.insert(out, b)
		end
	end
	return out
end

function Slots.storageCount(data: Types.PlayerData): number
	return #stored(data)
end

-- Is there room for one more, on a pedestal or in storage?
function Slots.hasRoom(data: Types.PlayerData, unlocked: number): boolean
	return Slots.firstFree(data, unlocked) ~= nil or Slots.storageCount(data) < Config.Game.STORAGE_SLOTS
end

-- The lowest earner on a pedestal (never one that's out running away).
local function weakest(data: Types.PlayerData): (string?, Types.Brainrot?)
	local key: string?, worst: Types.Brainrot? = nil, nil
	for k, id in data.pedestals do
		local b = data.brainrots[id]
		if b and not b.running and (worst == nil or b.incomePerSec < worst.incomePerSec) then
			key, worst = k, b
		end
	end
	return key, worst
end

export type Placed = { where: "pedestal" | "storage", replaced: Types.Brainrot? }

-- Adds a brainrot to the save: onto a free pedestal; else, if it earns more than your weakest one there, it takes that
-- pedestal and the weakest goes to storage; else into storage. nil = no room (nothing changed).
function Slots.add(data: Types.PlayerData, brainrot: Types.Brainrot, unlocked: number): Placed?
	if not Slots.hasRoom(data, unlocked) then
		return nil
	end
	data.brainrots[brainrot.id] = brainrot
	local free = Slots.firstFree(data, unlocked)
	if free then
		data.pedestals[tostring(free)] = brainrot.id
		return { where = "pedestal" }
	end
	local key, worst = weakest(data)
	if key and worst and brainrot.incomePerSec > worst.incomePerSec then
		data.pedestals[key] = brainrot.id
		return { where = "pedestal", replaced = worst }
	end
	return { where = "storage" }
end

-- Fills free pedestals with the best earners in storage (one left, a pass opened more). Returns true if any moved.
function Slots.fill(data: Types.PlayerData, unlocked: number): boolean
	local changed = false
	local waiting = stored(data)
	table.sort(waiting, function(a, b)
		if a.incomePerSec ~= b.incomePerSec then
			return a.incomePerSec > b.incomePerSec
		end
		return a.id < b.id
	end)
	for _, b in waiting do
		local slot = Slots.firstFree(data, unlocked)
		if not slot then
			break
		end
		data.pedestals[tostring(slot)] = b.id
		changed = true
	end
	return changed
end

-- Drops pedestal entries that point at missing brainrots or locked pedestals (e.g. a pass was refunded), moving those
-- brainrots to storage. Returns true if anything changed.
function Slots.sanitize(data: Types.PlayerData, unlocked: number): boolean
	local changed = false
	for key, id in data.pedestals do
		local slot = tonumber(key)
		if data.brainrots[id] == nil or slot == nil or slot < 1 or slot > unlocked then
			data.pedestals[key] = nil
			changed = true
		end
	end
	return changed
end

return Slots
