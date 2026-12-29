--!strict
-- Core tunables from the design doc. All balance numbers live in Config; never hard-code them in logic.
-- Times are in seconds unless the name says otherwise.

local Game = {
	-- Day/night (one in-game day = both = 14 minutes)
	DAY_LENGTH = 600,
	NIGHT_LENGTH = 240,

	-- Economy
	START_CASH = 100,
	START_SLOTS = 10, -- pedestals open from the start
	MAX_SLOTS = 16, -- the rest open with the +4 Pedestals pass and one per rebirth
	INCOME_TICK_SECONDS = 1,
	OFFLINE_RATE = 0.25,
	OFFLINE_CAP_HOURS = 4,
	COLLECT_RADIUS = 7, -- how close (studs, horizontal) you must be to your collector pad
	-- Brainrots that don't fit on a pedestal wait in storage. Your best earners always stand on the pedestals
	-- (Logic/Slots); stored ones earn nothing and never get hungry.
	STORAGE_SLOTS = 50,

	-- Bases: one per player, claimed on join, next to a friend if possible
	PLOT_COUNT = 12,

	-- The Bonk Bat (how far it reaches a runaway is in Config/Loyalty)
	BONK_COOLDOWN = 0.6,

	-- Camera: third-person follow cam with a zoom-out cap so players can't scout the whole map
	CAMERA_MIN_ZOOM = 6,
	CAMERA_MAX_ZOOM = 38,

	STUDIO_TEST_CASH = 10_000_000, -- Studio only: what the "DEV: +$10M" button gives
}

return table.freeze(Game)
