--!strict
-- World geometry in studs (D41, from the approved v4 design). The colosseum is at the world origin with the conveyor
-- looping it; 12 bases sit in a ring around the hub with their gates facing it. Plot-local coordinates: X = right,
-- Z = back; the gate is at local -Z (LookVector, toward the hub).

export type Vec2 = { x: number, z: number }

local Layout = {
	-- Ring
	BASE_COUNT = 12,
	PLOT_FIRST_ANGLE_DEG = 15, -- bases at 15 + 30 * k degrees
	GATE_RADIUS = 230, -- hub centre -> gate: gate to the belt's edge is 169 studs = 10.6 s at WalkSpeed 16
	PLOT_WIDTH = 64, -- local X
	PLOT_DEPTH = 84, -- local Z
	PLOT_RING_RADIUS = 272, -- hub centre -> plot centre (GATE_RADIUS + PLOT_DEPTH / 2)
	MAP_RADIUS = 374,
	FLOOR_TOP = 1, -- plot floor surface height
	WALL_HEIGHT = 12,

	-- Hub
	HUB_RADIUS = 112,
	HUB_TOP = 0.6, -- plaza floor surface height
	-- Colosseum: a sand floor, a low wall, stands in tiers, and an outer wall with four entrances
	ARENA = table.freeze({
		sand = 22, -- radius
		wall = 23.5,
		tiers = 5,
		tierWidth = 3,
		outer = 41.5,
		height = 15,
		screenY = 28, -- centre of the hanging big screen, above the plaza
	}),
	ENTRANCES = table.freeze({ 45, 135, 225, 315 }) :: { number }, -- degrees
	-- Conveyor: a full loop round the colosseum, walked toward increasing degrees from the portal
	BELT = table.freeze({
		radius = 56, -- centreline
		width = 10,
		segments = 60,
		portalDeg = 0,
	}),
	BUY_POINTS = table.freeze({ 120, 300 }) :: { number }, -- degrees
	-- Hub features: angle (degrees, 0 = +X) and distance from the centre, all between the spokes, facing the centre
	FOOD_SHOP = table.freeze({ deg = 30, radius = 90 }),
	HUB_SPAWN = table.freeze({ deg = 60, radius = 88 }),
	LEADERBOARDS = table.freeze({ deg = 90, radius = 92 }),
	INDEX_BOARD = table.freeze({ deg = 150, radius = 92 }),
	CHAMPION_STATUE = table.freeze({ deg = 180, radius = 78 }),
	TRADE_ZONE = table.freeze({ deg = 210, radius = 90 }),
	REBIRTH_FOUNTAIN = table.freeze({ deg = 270, radius = 90 }),
	GADGET_SHOP = table.freeze({ deg = 330, radius = 90 }),
	SPOKE_WIDTH = 12,
	RING_ROAD_RADIUS = 214, -- road along the gates
	LANE_INSET = 6, -- escape lanes run at PLOT_RING_RADIUS - LANE_INSET between neighbouring side exits

	-- Base interior: 16 pedestals in a 4-column grid, in unlock order. The first Game.START_SLOTS are open from the
	-- start; the rest open with the +4 Pedestals pass and, later, one per rebirth.
	PEDESTAL_SIZE = 5,
	PEDESTAL_HEIGHT = 1.6,
	SLOTS = table.freeze({
		table.freeze({ x = -23, z = -19 }),
		table.freeze({ x = -11, z = -19 }),
		table.freeze({ x = 11, z = -19 }),
		table.freeze({ x = 23, z = -19 }),
		table.freeze({ x = -23, z = -4 }),
		table.freeze({ x = -11, z = -4 }),
		table.freeze({ x = 11, z = -4 }),
		table.freeze({ x = 23, z = -4 }),
		table.freeze({ x = -11, z = 11 }),
		table.freeze({ x = 11, z = 11 }),
		-- locked at the start
		table.freeze({ x = -23, z = 11 }),
		table.freeze({ x = 23, z = 11 }),
		table.freeze({ x = -11, z = 26 }),
		table.freeze({ x = 11, z = 26 }),
		table.freeze({ x = -23, z = 26 }),
		table.freeze({ x = 23, z = 26 }),
	}) :: { Vec2 },
	COLLECTOR = table.freeze({ x = -19, z = -34, width = 8, depth = 5 }),
	STEAL_PAD = table.freeze({ x = 21, z = -33, diameter = 9 }),
	SHUTTER_BUTTON = table.freeze({ x = 10.5, z = -38 }) :: Vec2,
	GATE = table.freeze({ z = -42, width = 14 }),
	SPAWN = table.freeze({ x = 9, z = -30 }) :: Vec2,
	LANE_EXIT = table.freeze({ zMin = -14, zMax = -4 }), -- in both side walls

	-- Nameplates: hidden beyond NAMEPLATE_MAX_DISTANCE (your own stay visible further)
	NAMEPLATE_WIDTH = 5.6,
	NAMEPLATE_LINE = 0.72,
	NAMEPLATE_MAX_DISTANCE = 60,
	NAMEPLATE_OWN_MAX_DISTANCE = 140,
}

return table.freeze(Layout)
