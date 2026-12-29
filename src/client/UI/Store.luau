--!strict
-- Reactive client state: Fusion Values fed by server remotes. Read-only mirror of server truth.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Selling = require(ReplicatedStorage.Shared.Logic.Selling)
local Types = require(ReplicatedStorage.Shared.Types)

type Scope = Fusion.Scope<typeof(Fusion)>
type V<T> = Fusion.Value<T, any>

export type Toast = { id: number, kind: Remotes.NotifyKind, text: string }

export type Store = {
	cash: V<number>,
	uncollected: V<number>,
	perSec: V<number>,
	slotsUnlocked: V<number>,
	placedCount: V<number>,
	storageCount: V<number>,
	brainrots: V<{ Types.PublicBrainrot }>,
	food: V<{ [string]: number }>,
	collarSlots: V<number>,
	dayLength: V<number>,
	snapshotAt: V<number>, -- os.clock() when the last snapshot arrived (timers are extrapolated from it)
	phase: V<Types.CyclePhase>,
	phaseEndsAt: V<number>,
	now: V<number>, -- server time, ticks ~5x a second
	listings: V<{ Types.PublicListing }>, -- everything on the belt
	nextSpawnAt: V<number>,
	toast: V<Toast?>,
	shopVisible: V<boolean>,
	foodVisible: V<boolean>,
	storageVisible: V<boolean>, -- My Brainrots
	pendingSale: V<{ string }?>, -- ids waiting for a yes in SellConfirm
	cardBrainrot: V<string?>, -- brainrot id shown in the brainrot card (feed / inspect), nil = closed
	pushToast: (kind: Remotes.NotifyKind, text: string) -> (),
}

local Store = {}

-- A brainrot's runaway timer right now, in in-game days (extrapolated from the last snapshot; the server is truth).
function Store.timerNow(b: Types.PublicBrainrot, snapshotAt: number, dayLength: number): number
	if b.bondCollared or b.leaving then
		return b.timerDays
	end
	return math.max(0, b.timerDays - (os.clock() - snapshotAt) / math.max(1, dayLength))
end

function Store.byId(list: { Types.PublicBrainrot }): { [string]: Types.PublicBrainrot }
	local out: { [string]: Types.PublicBrainrot } = {}
	for _, b in list do
		out[b.id] = b
	end
	return out
end

-- Sort order: cheapest first, the same ones side by side.
function Store.weakerFirst(a: Types.PublicBrainrot, b: Types.PublicBrainrot): boolean
	local pa, pb = Selling.price(a.rarity, a.variant), Selling.price(b.rarity, b.variant)
	if pa ~= pb then
		return pa < pb
	elseif a.speciesId ~= b.speciesId then
		return a.speciesId < b.speciesId
	end
	return a.id < b.id
end

-- Opens "are you sure?" for these, or says why they can't be sold.
function Store.askToSell(store: Store, ids: { string })
	local total, why = Selling.check(Store.byId(Fusion.peek(store.brainrots)) :: any, ids)
	if total then
		store.pendingSale:set(ids)
	else
		store.pushToast("warn", why or "That can't be sold.")
	end
end

local TOAST_SECONDS = 3.5

function Store.new(scope: Scope): Store
	local store: Store = {
		cash = scope:Value(0) :: any,
		uncollected = scope:Value(0) :: any,
		perSec = scope:Value(0) :: any,
		slotsUnlocked = scope:Value(0) :: any,
		placedCount = scope:Value(0) :: any,
		storageCount = scope:Value(0) :: any,
		brainrots = scope:Value({}) :: any,
		food = scope:Value({}) :: any,
		collarSlots = scope:Value(0) :: any,
		dayLength = scope:Value(840) :: any,
		snapshotAt = scope:Value(os.clock()) :: any,
		phase = scope:Value("Day" :: Types.CyclePhase) :: any,
		phaseEndsAt = scope:Value(0) :: any,
		now = scope:Value(workspace:GetServerTimeNow()) :: any,
		listings = scope:Value({}) :: any,
		nextSpawnAt = scope:Value(0) :: any,
		toast = scope:Value(nil :: Toast?) :: any,
		shopVisible = scope:Value(false) :: any,
		foodVisible = scope:Value(false) :: any,
		storageVisible = scope:Value(false) :: any,
		pendingSale = scope:Value(nil :: { string }?) :: any,
		cardBrainrot = scope:Value(nil :: string?) :: any,
		pushToast = function() end,
	}

	table.insert(
		scope,
		Remotes.DataSnapshot:connect(function(snap)
			store.cash:set(snap.cash)
			store.uncollected:set(snap.uncollectedCash)
			store.perSec:set(snap.incomePerSec)
			store.slotsUnlocked:set(snap.slotsUnlocked)
			local placed = 0
			for _, b in snap.brainrots do
				if b.slot then
					placed += 1
				end
			end
			store.placedCount:set(placed)
			store.storageCount:set(snap.storageCount)
			store.brainrots:set(snap.brainrots)
			-- a question about one that has since run off closes for good
			local pending = Fusion.peek(store.pendingSale)
			if pending and not Selling.check(Store.byId(snap.brainrots) :: any, pending) then
				store.pendingSale:set(nil)
			end
			store.food:set(snap.food)
			store.collarSlots:set(snap.collarSlots)
			store.dayLength:set(snap.dayLength)
			store.snapshotAt:set(os.clock())
		end)
	)
	table.insert(
		scope,
		Remotes.CashUpdate:connect(function(cash, uncollected, perSec)
			store.cash:set(cash)
			store.uncollected:set(uncollected)
			store.perSec:set(perSec)
		end)
	)
	table.insert(
		scope,
		Remotes.CycleState:connect(function(state)
			store.phase:set(state.phase)
			store.phaseEndsAt:set(state.endsAt)
		end)
	)
	-- A listing never changes while it's on the belt, so keep the tables we have: the Shop panel then keeps its cards.
	local known: { [string]: Types.PublicListing } = {}
	table.insert(
		scope,
		Remotes.ShopState:connect(function(state)
			local list: { Types.PublicListing } = {}
			local byId: { [string]: Types.PublicListing } = {}
			for _, l in state.listings do
				byId[l.id] = known[l.id] or l
				table.insert(list, byId[l.id])
			end
			known = byId
			store.listings:set(list)
			store.nextSpawnAt:set(state.nextSpawnAt)
		end)
	)

	-- Toasts: one at a time (approved HUD-3), queued.
	local queue: { Toast } = {}
	local serial = 0
	local showing = false
	local function pump()
		if showing then
			return
		end
		local nextToast = table.remove(queue, 1)
		if not nextToast then
			store.toast:set(nil)
			return
		end
		showing = true
		store.toast:set(nextToast)
		task.delay(TOAST_SECONDS, function()
			showing = false
			pump()
		end)
	end
	store.pushToast = function(kind, text)
		serial += 1
		table.insert(queue, { id = serial, kind = kind, text = text })
		if #queue > 4 then
			table.remove(queue, 1)
		end
		pump()
	end
	table.insert(scope, Remotes.Notify:connect(store.pushToast))

	local acc = 0
	table.insert(
		scope,
		RunService.Heartbeat:Connect(function(dt)
			acc += dt
			if acc >= 0.2 then
				acc = 0
				store.now:set(workspace:GetServerTimeNow())
			end
		end)
	)

	return store
end

return Store
