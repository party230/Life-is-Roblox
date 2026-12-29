--!strict
-- Spioniro Golubiro: a spy pigeon in a trench coat, tie and glasses with a camera round its neck.

local Kit = require("../Kit")
local Shapes = require("../Shapes")

local V = Vector3.new
local DETAIL: Kit.PartOpts = { role = "detail" }
local COAT = "#CDA36A"
local COAT_DARK = "#A67F4B"
local GREY = "#8792A3"
local GREY_DARK = "#5F6A7B"
local PINK = "#E98C7D"

return function(): Model
	local k = Kit.new("Spioniro Golubiro", 5.9, 3)
	k:blob("Coat", V(2.6, 3.4, 2.3), V(0, 2.6, 0.05), COAT)
	k:blob("CoatSkirt", V(2.7, 1.6, 2.4), V(0, 1.65, 0.05), COAT)
	k:blob("Shirt", V(1.0, 1.7, 0.7), V(0, 3.2, -0.82), "#FFFFFF")
	k:box("Tie", V(0.28, 1.0, 0.1), V(0, 3.0, -1.2), "#B8322E")
	k:box("Placket", V(0.12, 1.5, 0.12), V(0.12, 1.75, -1.16), COAT_DARK, DETAIL)
	Shapes.bands(k, "Belt", 2.6, 3.4, V(0, 2.6, 0.05), "y", { -0.6 }, 0.28, "#6E4B26")
	k:box("Buckle", V(0.45, 0.4, 0.14), V(0, 2.0, -1.3), "#F2C230", DETAIL)
	for side = -1, 1, 2 do
		k:box(
			`Lapel{side}`,
			V(0.55, 1.3, 0.16),
			V(side * 0.62, 3.45, -0.95),
			COAT_DARK,
			nil,
			V(6, side * 26, side * -22)
		)
		k:box(
			`Collar{side}`,
			V(0.9, 0.55, 0.3),
			V(side * 0.75, 4.1, -0.35),
			COAT_DARK,
			nil,
			V(0, side * 42, side * -14)
		)
		k:blob(`Button{side}`, V(0.18, 0.18, 0.12), V(side * 0.45, 1.6, -1.2), "#5B3B1C", nil, DETAIL)
		-- wings in the sleeves, legs
		k:limb(`Sleeve{side}`, V(side * 1.05, 3.5, 0), V(side * 1.65, 2.3, -0.25), 0.72, COAT)
		k:post(`Cuff{side}`, 0.24, 0.82, V(side * 1.62, 2.3, -0.24), COAT_DARK, V(12, 0, side * 24))
		k:blob(`Wing{side}`, V(0.4, 1.1, 0.8), V(side * 1.78, 1.85, -0.3), GREY, V(0, 0, side * 14))
		k:post(`Leg{side}`, 0.9, 0.26, V(side * 0.5, 0.55, -0.05), PINK)
		Shapes.birdFoot(k, `Foot{side}`, V(side * 0.5, 0, -0.05), PINK)
	end
	-- pigeon head with a shiny green and purple neck
	k:blob("NeckPurple", V(1.6, 0.7, 1.6), V(0, 4.15, 0), "#7D5BA6")
	k:blob("NeckGreen", V(1.55, 0.7, 1.55), V(0, 4.45, 0), "#3F9C7A")
	k:blob("Head", V(1.75, 1.6, 1.7), V(0, 5.05, -0.08), GREY)
	k:blob("Cere", V(0.46, 0.32, 0.36), V(0, 5.0, -0.98), "#F4F4F4")
	k:blob("Beak", V(0.38, 0.32, 0.8), V(0, 4.82, -1.2), "#3B3A44", V(-12, 0, 0))
	k:eyes(5.22, 0.42, -0.82, 0.5, "#FF9A3C")
	for side = -1, 1, 2 do
		Shapes.ring(k, `Frame{side}`, CFrame.new(side * 0.42, 5.22, -0.98), 0.32, 0.08, 10, "#17181E", DETAIL)
		k:limb(`Temple{side}`, V(side * 0.72, 5.24, -0.9), V(side * 0.85, 5.24, 0.1), 0.08, "#17181E", DETAIL)
	end
	k:box("Bridge", V(0.2, 0.08, 0.08), V(0, 5.26, -1.02), "#17181E", DETAIL)
	k:blob("Tail", V(0.9, 0.3, 1.5), V(0, 1.25, 1.35), GREY_DARK, V(28, 0, 0))
	-- camera
	for side = -1, 1, 2 do
		k:limb(`Strap{side}`, V(side * 0.6, 3.95, -0.7), V(side * 0.42, 2.75, -1.32), 0.1, "#2A2228", DETAIL)
	end
	k:box("Camera", V(1.05, 0.68, 0.4), V(0, 2.5, -1.4), "#2B2D35")
	k:box("CameraTop", V(0.45, 0.2, 0.32), V(0, 2.92, -1.4), "#2B2D35")
	k:rod("Lens", 0.35, 0.56, V(0, 2.48, -1.7), "#4A4E59")
	k:rod("LensGlass", 0.37, 0.38, V(0, 2.48, -1.71), "#74C7F2", DETAIL)
	k:box("Flash", V(0.2, 0.16, 0.06), V(0.34, 2.7, -1.62), "#FFF3B0", DETAIL)

	return k:finish({ idle = "sway" })
end
