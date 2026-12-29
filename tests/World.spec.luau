--!strict
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Belt = require("../src/shared/Logic/Belt")
local Config = require("../src/shared/Config")
local Cycle = require("../src/shared/Logic/Cycle")
local Plots = require("../src/shared/Logic/Plots")

describe("Cycle", function()
	local g = Config.Game

	it("walks Day -> Night and wraps every 14 minutes", function()
		expect(Cycle.length()).to.equal(14 * 60)
		expect(Cycle.at(0).phase).to.equal("Day")
		expect(Cycle.at(g.DAY_LENGTH - 1).phase).to.equal("Day")
		expect(Cycle.at(g.DAY_LENGTH).phase).to.equal("Night")
		expect(Cycle.at(Cycle.length() - 1).phase).to.equal("Night")
		local wrapped = Cycle.at(Cycle.length() + 5)
		expect(wrapped.phase).to.equal("Day")
		expect(wrapped.cycle).to.equal(1)
	end)

	it("reports time remaining in the phase", function()
		expect(Cycle.at(100).remaining).to.be.near(g.DAY_LENGTH - 100)
		expect(Cycle.at(g.DAY_LENGTH + 5).remaining).to.be.near(g.NIGHT_LENGTH - 5)
	end)

	it("finds when a phase next starts", function()
		expect(Cycle.nextStart(100, "Night")).to.equal(g.DAY_LENGTH)
		expect(Cycle.nextStart(g.DAY_LENGTH + 1, "Day")).to.equal(Cycle.length())
		expect(Cycle.nextStart(g.DAY_LENGTH + 1, "Night")).to.equal(Cycle.length() + g.DAY_LENGTH)
	end)
end)

describe("Belt", function()
	local shop, layout = Config.Shop, Config.Layout

	it("takes 48 s a lap, so 12 brainrots 4 s apart fill it evenly", function()
		expect(Belt.lapSeconds()).to.equal(48)
		expect(Belt.speed() * 48).to.be.near(Belt.length(), 1e-6)
	end)

	it("runs along the belt's centreline from the portal, always walking forward", function()
		local a = Belt.pose(0)
		expect(a.x).to.be.near(layout.BELT.radius, 1e-6)
		expect(a.z).to.be.near(0, 1e-6)
		for d = 0, Belt.length(), 10 do
			local p, q = Belt.pose(d), Belt.pose(d + 0.01)
			expect(math.sqrt(p.x ^ 2 + p.z ^ 2)).to.be.near(layout.BELT.radius, 1e-6)
			expect((q.x - p.x) * p.dirX + (q.z - p.z) * p.dirZ > 0).to.equal(true)
		end
	end)

	it("converts angles and distances both ways", function()
		for _, deg in { 0, 45, 120, 300 } do
			expect(Belt.angleAt(Belt.distAt(deg))).to.be.near(deg, 1e-6)
		end
		expect(Belt.nearest(0, 200)).to.be.near(Belt.length() / 4, 1e-6) -- +Z is 90 degrees
	end)

	it("puts a brainrot on offer at both buy points once a lap, one at a time", function()
		local seen: { [number]: number } = {}
		local dt = 0.05
		for t = 0, Belt.lapSeconds() - dt, dt do
			local at = Belt.buyPointAt(Belt.walked(0, t))
			if at then
				seen[at] = (seen[at] or 0) + dt
			end
		end
		for i in layout.BUY_POINTS do
			expect(seen[i]).to.be.near(shop.BUY_WINDOW / Belt.speed(), 0.11)
			expect(seen[i] < shop.SPAWN_SECONDS).to.equal(true)
		end
	end)

	it("finds an escaped brainrot a place between the others", function()
		local gap = shop.BELT_GAP
		expect(Belt.isClear(50, { 50 + gap, 50 - gap })).to.equal(true)
		expect(Belt.isClear(1, { Belt.length() - 1 })).to.equal(false) -- across the portal
		expect(Belt.clearSpot(100, { 20 })).to.equal(100)
		local full: { number } = {}
		for i = 0, shop.BELT_MAX_ITEMS - 1 do
			table.insert(full, i * Belt.length() / shop.BELT_MAX_ITEMS)
		end
		for d = 0, Belt.length(), 3.7 do
			local spot = Belt.clearSpot(d, full)
			expect(Belt.isClear(spot, full)).to.equal(true)
			expect(math.abs(spot - d) % (Belt.length() - gap) <= gap + 1).to.equal(true)
		end
	end)

	it("counts down to the next buy point", function()
		local first = Belt.distAt(layout.BUY_POINTS[1])
		expect(Belt.secondsToOffer(first)).to.equal(0)
		local before = first - shop.BUY_WINDOW / 2 - Belt.speed() * 3
		expect(Belt.secondsToOffer(before)).to.be.near(3, 1e-6)
		-- past the second one: the next is the first again, on the far side of the portal
		local late = Belt.distAt(layout.BUY_POINTS[2]) + shop.BUY_WINDOW
		expect(Belt.secondsToOffer(late) > 0).to.equal(true)
	end)

	it("lets new brainrots walk one lap and escaped ones pass the portal once more", function()
		expect(Belt.staySeconds(0)).to.be.near(48, 1e-6)
		local quarter = Belt.length() / 4
		expect(Belt.staySeconds(quarter)).to.be.near(48 * 1.75, 1e-6)
	end)
end)

describe("Plots", function()
	it("puts every plot on the ring, facing the plaza", function()
		for i = 1, Config.Game.PLOT_COUNT do
			local pose = Plots.pose(i)
			expect(math.sqrt(pose.x ^ 2 + pose.z ^ 2)).to.be.near(Config.Layout.PLOT_RING_RADIUS, 1e-6)
			-- LookVector = (-sin yaw, -cos yaw) must point at the origin
			local lx, lz = -math.sin(pose.yaw), -math.cos(pose.yaw)
			local tx, tz = -pose.x / Config.Layout.PLOT_RING_RADIUS, -pose.z / Config.Layout.PLOT_RING_RADIUS
			expect(lx).to.be.near(tx, 1e-6)
			expect(lz).to.be.near(tz, 1e-6)
		end
	end)

	it("converts local <-> world consistently", function()
		local pose = Plots.pose(3)
		local wx, wz = Plots.toWorld(pose, 5, -7)
		local lx, lz = Plots.toLocal(pose, wx, wz)
		expect(lx).to.be.near(5, 1e-9)
		expect(lz).to.be.near(-7, 1e-9)
		-- the gate (local -Z) is closer to the plaza than the back wall
		local gx, gz = Plots.toWorld(pose, 0, -20)
		local bx, bz = Plots.toWorld(pose, 0, 20)
		expect(gx ^ 2 + gz ^ 2 < bx ^ 2 + bz ^ 2).to.equal(true)
	end)

	it("finds ring neighbours with wraparound", function()
		local n = Config.Game.PLOT_COUNT
		expect(n).to.equal(12) -- 12 bases (D38)
		local a, b = Plots.neighbours(1)
		expect(a).to.equal(n)
		expect(b).to.equal(2)
		local c, d = Plots.neighbours(n)
		expect(c).to.equal(n - 1)
		expect(d).to.equal(1)
	end)

	it("puts every gate within a 10-15 s walk of the conveyor", function()
		local L = Config.Layout
		local walk = L.GATE_RADIUS - (L.BELT.radius + L.BELT.width / 2)
		local seconds = walk / 16 -- default WalkSpeed
		expect(seconds >= 10 and seconds <= 15).to.equal(true)
		-- the gate sits GATE_RADIUS from the hub: plot centre minus half its depth
		expect(L.PLOT_RING_RADIUS - L.PLOT_DEPTH / 2).to.equal(L.GATE_RADIUS)
	end)

	it("keeps plots from overlapping", function()
		local p1, p2 = Plots.pose(1), Plots.pose(2)
		local dist = math.sqrt((p1.x - p2.x) ^ 2 + (p1.z - p2.z) ^ 2)
		expect(dist > Config.Layout.PLOT_WIDTH + 10).to.equal(true)
	end)
end)

describe("Base layout", function()
	local L = Config.Layout

	it("has 16 pedestals, none in the way of another, all inside the walls", function()
		expect(#L.SLOTS).to.equal(Config.Game.MAX_SLOTS)
		for i, a in L.SLOTS do
			expect(math.abs(a.x) + L.PEDESTAL_SIZE / 2 < L.PLOT_WIDTH / 2 - 2).to.equal(true)
			expect(a.z + L.PEDESTAL_SIZE / 2 < L.PLOT_DEPTH / 2 - 2).to.equal(true)
			for j = i + 1, #L.SLOTS do
				local b = L.SLOTS[j]
				expect(math.max(math.abs(a.x - b.x), math.abs(a.z - b.z)) >= L.PEDESTAL_SIZE + 6).to.equal(
					true
				)
			end
		end
	end)
end)

return nil
