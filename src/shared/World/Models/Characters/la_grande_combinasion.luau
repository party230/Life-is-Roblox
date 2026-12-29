--!strict
-- La Grande Combinasion: a stitched-together mix: Tung Tung Tung Sahur's log and Boneca's tyre side by side, Lirili's and
-- Boneca's heads on top, Trippi Troppi's shrimp legs out of one side, a shark's fin and trainer, and a bomber's wing.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local WOOD = "#C99560"
local WOOD_DARK = "#9C6B3C"
local SHARK = "#6F8FB2"
local SHRIMP = "#E8734F"
local OLIVE = "#6E7B4C"

return function(): Model
	local k = Kit.new("La Grande Combinasion", 6.7, 4)
	local wood = { material = Enum.Material.Wood }
	-- the log, with Tung Tung's face
	k:post("Log", 3.0, 2.3, V(0.8, 2.75, 0), WOOD, nil, wood)
	k:post("LogRing", 0.16, 2.36, V(0.8, 1.35, 0), WOOD_DARK, nil, wood)
	k:within(CFrame.new(0.95, 0, 0), 1, function()
		k:eyes(2.95, 0.42, -1.1, 0.68)
		Shapes.brows(k, 3.44, 0.42, -1.14, 0.6, -8, "#4A2E16")
		k:blob("Nose", V(0.32, 0.46, 0.34), V(0, 2.52, -1.18), WOOD_DARK)
		k:box("Mouth", V(0.6, 0.13, 0.12), V(0, 2.1, -1.14), "#3A2414", DETAIL)
	end)
	-- the tyre
	k:rod("Tyre", 1.15, 2.7, V(-1.05, 2.7, 0), "#26272D")
	k:rod("TyreWall", 1.3, 2.3, V(-1.05, 2.7, 0), "#33353D")
	k:rod("Rim", 1.4, 1.5, V(-1.05, 2.7, 0), "#B9C1CA")
	k:rod("RimDark", 1.44, 1.05, V(-1.05, 2.7, 0), "#6F7883")
	k:rod("Hub", 1.54, 0.45, V(-1.05, 2.7, 0), "#D7DDE3")
	for i = 0, 15 do
		local a = i * math.pi / 8
		k:box(
			`Tread{i}`,
			V(0.26, 0.18, 1.22),
			V(-1.05 + math.sin(a) * 1.35, 2.7 + math.cos(a) * 1.35, 0),
			"#1A1B20",
			nil,
			V(0, 0, -math.deg(a))
		)
	end
	-- stitches where they meet
	for i = -2, 2 do
		k:box(
			`Stitch{i}`,
			V(0.5, 0.1, 0.1),
			V(-0.22, 2.7 + i * 0.42, -0.95 + math.abs(i) * 0.02),
			"#FFFFFF",
			DETAIL,
			V(0, 0, if i % 2 == 0 then 22 else -22)
		)
	end
	-- heads
	Shapes.elephantHead(k, V(1.2, 5.3, 0.1), 0.74, "#8FB07A", "#E9B3A6")
	Shapes.frogHead(k, V(-1.15, 4.75, -0.1), 0.86)
	k:blob("Flower", V(0.6, 0.28, 0.6), V(1.2, 6.1, 0.15), "#F0569A")
	-- alarm clock between the heads
	k:rod("Clock", 0.4, 0.95, V(-0.05, 6.1, -0.2), "#D9382F")
	k:rod("ClockFace", 0.44, 0.75, V(-0.05, 6.1, -0.2), "#FFFFFF", DETAIL)
	k:box("HandA", V(0.07, 0.3, 0.06), V(-0.05, 6.2, -0.45), "#1B1A20", DETAIL)
	k:box("HandB", V(0.22, 0.07, 0.06), V(0.03, 6.1, -0.45), "#1B1A20", DETAIL)
	k:limb("ClockPost", V(-0.05, 5.0, 0), V(-0.05, 5.7, -0.1), 0.2, "#8D98A5")
	-- shrimp legs out of the log's side
	for i = 0, 3 do
		local z = -0.65 + i * 0.42
		local knee = V(2.75, 2.75 - i * 0.12, z - 0.1)
		k:limb(`ShrimpTop{i}`, V(1.7, 2.3, z), knee, 0.22, SHRIMP)
		k:blob(`ShrimpKnee{i}`, V(0.26, 0.26, 0.26), knee, SHRIMP)
		k:limb(`ShrimpLow{i}`, knee, V(3.05, 1.65 - i * 0.08, z - 0.25), 0.16, SHRIMP)
	end
	-- a bomber's wing with its propeller out of the tyre's side
	k:box("Wing", V(2.2, 0.22, 1.5), V(-3.1, 3.1, 0.25), OLIVE, nil, V(0, 0, -6))
	k:rod("Engine", 1.2, 0.75, V(-3.2, 2.95, -0.35), "#4A4F57")
	Shapes.propeller(k, "Prop", V(-3.2, 2.95, -1.05), 1.5, "#22252A", 6)
	-- shark fin and tail behind
	k:wedge("SharkFin", V(0.3, 1.5, 1.4), V(0.1, 3.9, 1.35), SHARK)
	k:blob("SharkBack", V(1.7, 1.9, 2.4), V(0, 2.7, 1.05), SHARK)
	k:wedge("SharkTail", V(0.28, 1.6, 1.1), V(0, 3.4, 2.55), SHARK, V(-20, 0, 0))
	-- legs: Tralalero's in a blue trainer, Tung Tung's in Lirili's sandal, Tung Tung's bat
	k:post("SharkLeg", 1.1, 0.68, V(-1.0, 1.0, 0), "#DCE6EE")
	Shapes.sneaker(k, "Shoe", V(-1.0, 0, 0), "#2667E0")
	k:post("LogLeg", 1.1, 0.5, V(0.9, 0.9, 0), WOOD, nil, wood)
	k:blob("LogFoot", V(0.9, 0.5, 1.4), V(0.92, 0.38, -0.25), WOOD)
	k:box("Sandal", V(1.1, 0.16, 1.7), V(0.92, 0.08, -0.28), "#6B3F1D")
	k:box("SandalStrap", V(1.0, 0.34, 0.3), V(0.92, 0.44, -0.55), "#8A5528")
	k:limb("Arm", V(1.75, 3.4, -0.2), V(2.25, 3.0, -1.1), 0.36, WOOD, wood)
	k:blob("Hand", V(0.46, 0.46, 0.46), V(2.25, 3.0, -1.1), WOOD)
	k:limb("BatHandle", V(2.2, 2.7, -1.2), V(2.45, 4.0, -0.85), 0.24, "#8A5A2E", wood)
	k:limb("BatBarrel", V(2.45, 4.0, -0.85), V(2.85, 5.6, -0.4), 0.52, "#8A5A2E", wood)
	k:blob("BatEnd", V(0.52, 0.52, 0.52), V(2.85, 5.6, -0.4), "#8A5A2E", nil, wood)

	return k:finish({ idle = "sway" })
end
