--!strict
-- Conveyor maths (design doc §4). The belt is a circle, so a brainrot's place on it is just how far it has walked from
-- the portal, and that follows from when it stepped on: the server and every client work it out from the same two
-- numbers (start distance, start time). Distances are studs along the belt's centreline; angles are hub degrees.

local Config = require("../Config")

local Belt = {}

local B = Config.Layout.BELT
local LENGTH = 2 * math.pi * B.radius

export type Pose = { x: number, z: number, dirX: number, dirZ: number } -- on the hub plane, walking direction

function Belt.length(): number
	return LENGTH
end

function Belt.lapSeconds(): number
	return Config.Shop.SPAWN_SECONDS * Config.Shop.BELT_MAX_ITEMS
end

-- Studs per second: one lap takes exactly as long as filling the belt, so brainrots walk evenly spaced.
function Belt.speed(): number
	return LENGTH / Belt.lapSeconds()
end

function Belt.angleAt(dist: number): number
	return (B.portalDeg + dist / LENGTH * 360) % 360
end

function Belt.distAt(deg: number): number
	return ((deg - B.portalDeg) % 360) / 360 * LENGTH
end

-- Where the belt passes closest to a point on the ground (an escaped brainrot joins there).
function Belt.nearest(x: number, z: number): number
	return Belt.distAt(math.deg(math.atan2(z, x)))
end

function Belt.pose(dist: number): Pose
	local a = math.rad(Belt.angleAt(dist))
	return {
		x = math.cos(a) * B.radius,
		z = math.sin(a) * B.radius,
		dirX = -math.sin(a),
		dirZ = math.cos(a),
	}
end

-- How far a brainrot that stepped on at `startDist` `age` seconds ago has walked (not wrapped).
function Belt.walked(startDist: number, age: number): number
	return startDist + math.max(0, age) * Belt.speed()
end

-- Seconds until it leaves through the portal. New ones step on at the portal (0) and walk one lap. Escaped ones join
-- partway round and walk past the portal once more, so everyone gets a full lap to buy them.
function Belt.staySeconds(startDist: number): number
	local leaveAt = if startDist > 0 then 2 * LENGTH else LENGTH
	return (leaveAt - startDist) / Belt.speed()
end

-- Is this place on the belt at least BELT_GAP studs from everyone in `others` (their distances)?
function Belt.isClear(dist: number, others: { number }): boolean
	for _, o in others do
		local apart = (dist - o) % LENGTH
		if math.min(apart, LENGTH - apart) < Config.Shop.BELT_GAP then
			return false
		end
	end
	return true
end

-- The nearest clear place to `dist` (where an escaped brainrot joins, so it doesn't walk inside another one).
function Belt.clearSpot(dist: number, others: { number }): number
	for step = 0, math.ceil(LENGTH / 2) do
		for _, d in { dist + step, dist - step } do
			if Belt.isClear(d, others) then
				return d % LENGTH
			end
		end
	end
	return dist % LENGTH
end

-- The buy point (index in Layout.BUY_POINTS) a brainrot is on offer at right now, or nil.
function Belt.buyPointAt(dist: number): number?
	local half = Config.Shop.BUY_WINDOW / 2
	for i, deg in Config.Layout.BUY_POINTS do
		local off = (dist - Belt.distAt(deg) + LENGTH / 2) % LENGTH - LENGTH / 2
		if math.abs(off) <= half then
			return i
		end
	end
	return nil
end

-- Seconds until a brainrot at `dist` is next on offer (0 = right now).
function Belt.secondsToOffer(dist: number): number
	if Belt.buyPointAt(dist) then
		return 0
	end
	local best = math.huge
	for _, deg in Config.Layout.BUY_POINTS do
		local start = Belt.distAt(deg) - Config.Shop.BUY_WINDOW / 2
		best = math.min(best, ((start - dist) % LENGTH) / Belt.speed())
	end
	return best
end

return Belt
