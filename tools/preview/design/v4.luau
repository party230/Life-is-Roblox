--!nocheck
-- Shared pieces of the v4 design renders (design/roster.luau, design/v4map.luau): the design doc's numbers, the
-- proposed roster, nameplates with the owner's loyalty bar, and stand-in players. Uses the game's real Blocks,
-- Decor, Kit and VariantLook so the look is the one already in the game.

local Runtime = require("../runtime")
local roblox = require("@lune/roblox")
local Instance, Vector3, Color3, Enum, UDim2, Vector2 =
	roblox.Instance, roblox.Vector3, roblox.Color3, roblox.Enum, roblox.UDim2, roblox.Vector2
local CFrame, Random = Runtime.CFrame, Runtime.Random
local load = Runtime.load

local V4 = {}

V4.Blocks = load("src/server/World/Blocks.luau")
V4.Decor = load("src/server/World/Decor.luau")
V4.Parts = load("src/shared/World/Parts.luau")
local VariantLook = load("src/shared/World/VariantLook.luau")
local Blocks = V4.Blocks

V4.world = V4.Parts.folder("World", Runtime.workspace)
V4.rng = Random.new(11)
local function roll()
	return V4.rng:NextNumber()
end

-- Design doc §3 ----------------------------------------------------------------------------------------------

V4.ROSTER = { "toastronaut", "pickelbo", "mushmallow", "lampion", "teapotamus", "thunderpuff" }
V4.SPECIES = {
	toastronaut = { name = "Toastronaut", type = "Electric" },
	pickelbo = { name = "Pickelbo", type = "Water" },
	mushmallow = { name = "Mushmallow", type = "Nature" },
	lampion = { name = "Lampion", type = "Fire" },
	teapotamus = { name = "Teapotamus", type = "Water" },
	thunderpuff = { name = "Thunderpuff", type = "Electric" },
}
V4.TYPE_COLOR = { Fire = "#FF7A2E", Water = "#4DB4FF", Nature = "#5BE05A", Electric = "#FFE23D" }
V4.RARITY = {
	Common = { color = "#B8C0CC", price = 100, income = 2 },
	Uncommon = { color = "#4CD964", price = 750, income = 10 },
	Rare = { color = "#4DA3FF", price = 5e3, income = 45 },
	Epic = { color = "#B15CFF", price = 40e3, income = 250 },
	Legendary = { color = "#FFB21E", price = 350e3, income = 1600 },
	Mythic = { color = "#FF466E", price = 3e6, income = 10e3 },
	Secret = { color = "#FFFFFF", price = 25e6, income = 70e3 },
}
V4.MUTATION = {
	Normal = { mult = 1 },
	Gold = { mult = 2, color = "#FFD23F" },
	Rainbow = { mult = 4, color = "#FF8FE5" },
	Dark = { mult = 6, color = "#FF3B3B" },
}

local function short(n)
	for _, u in { { 1e6, "M" }, { 1e3, "K" } } do
		if n >= u[1] then
			return (string.gsub(string.format("%.1f", n / u[1]), "%.0$", "")) .. u[2]
		end
	end
	return tostring(n)
end
V4.short = short

-- Nameplates ----------------------------------------------------------------------------------------------------

local LINE = 0.72
local WIDTH = 5.6

local function textLine(gui, order, text, color, height, total)
	local l = Instance.new("TextLabel")
	l.LayoutOrder = order
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, height / total)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = text
	l.TextColor3 = Color3.fromHex(color)
	local s = Instance.new("UIStroke")
	s.Thickness = 3.5
	s.Color = Color3.new(0, 0, 0)
	s.Parent = l
	l.Parent = gui
end

-- One bar row (value 0..1). `owner` rows are hidden from other players.
function V4.barRow(gui, order, value, color, back, height, total, width, icon, owner)
	local bar = Instance.new("Frame")
	bar.LayoutOrder = order
	bar.Size = UDim2.fromScale(width or 1, height / total)
	bar.BackgroundColor3 = Color3.fromHex(back)
	bar:SetAttribute("Bar", value)
	bar:SetAttribute("OwnerOnly", owner == true)
	if icon then
		bar:SetAttribute("Icon", icon)
		bar:SetAttribute("IconColor", Color3.fromHex("#FF4F7B"))
	end
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = Color3.fromHex(color)
	fill.Parent = bar
	bar.Parent = gui
end

-- The approved bar language (D39): one long bar, no text, green -> yellow at 25% -> red at 10%.
function V4.loyaltyColor(v)
	return if v <= 0.10 then "#FF3B3B" elseif v <= 0.25 then "#FFD23F" else "#3DDC84"
end

function V4.plate(model, rows, height)
	local root = model.PrimaryPart
	local total = 0
	for _, r in rows do
		total += r.h
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "Nameplate"
	gui.Size = UDim2.fromScale(WIDTH, total)
	gui.SizeOffset = Vector2.new(0, 0.5)
	gui.StudsOffsetWorldSpace = Vector3.new(0, root.Size.Y / 2 + (height or 0.7), 0)
	gui.MaxDistance = 200
	gui.Adornee = root
	for i, r in rows do
		if r.bar then
			V4.barRow(gui, i, r.bar, r.color, r.back or "#1E2A22", r.h, total, r.w, r.icon, r.owner)
		else
			textLine(gui, i, r.text, r.color, r.h, total)
		end
	end
	gui.Parent = root
	return gui
end

-- Brainrots -----------------------------------------------------------------------------------------------------

local GOLD_LIGHT, GOLD_MID, GOLD_DARK = "#FFCB2B", "#F2A50C", "#C97A05"
local function gold(model)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Name ~= "Root" then
			local role = p:GetAttribute("Role")
			local lum = 0.299 * p.Color.R + 0.587 * p.Color.G + 0.114 * p.Color.B
			if role == "eye" or role == "pupil" or (role == "detail" and lum < 0.3) then
				continue
			end
			if p.Transparency > 0.05 then
				p.Color = Color3.fromHex("#FFE9A8")
				continue
			end
			p.Color =
				Color3.fromHex(if lum > 0.68 then GOLD_LIGHT elseif lum > 0.38 then GOLD_MID else GOLD_DARK)
			p.Material = Enum.Material.SmoothPlastic
			p.Reflectance = 0.25
		end
	end
	-- sparkles (particles in game)
	local root = model.PrimaryPart
	for i = 1, 7 do
		local a = i * 2.4
		local pos = root.CFrame.Position
			+ Vector3.new(
				math.cos(a) * root.Size.X * 0.75,
				((i * 0.37) % 1 - 0.4) * root.Size.Y,
				math.sin(a) * root.Size.X * 0.75
			)
		local s = 0.22 + (i % 3) * 0.08
		for _, size in { Vector3.new(s * 0.3, s * 1.6, s * 0.3), Vector3.new(s * 1.6, s * 0.3, s * 0.3) } do
			local p = Blocks.neon(model, "Sparkle", size, CFrame.new(pos), "#FFF6C8")
			p:SetAttribute("Role", "glow")
		end
	end
end

-- opts: scale, price, loyalty (owner bar 0..1), typeLine, nameplate (false = none, "mutation" = mutation name only)
function V4.brainrot(id, rarity, mutation, cf, opts)
	opts = opts or {}
	local model = load(`tools/preview/design/characters/{id}.luau`)()
	if mutation == "Rainbow" then
		VariantLook.apply(model, "Rainbow")
	elseif mutation == "Dark" then
		VariantLook.apply(model, "Evil") -- the approved black + red lightning look
		model:SetAttribute("Variant", "Evil")
	elseif mutation == "Gold" then
		gold(model)
	end
	if opts.scale then
		Runtime.scale(model, opts.scale)
	end
	local hover = (model:GetAttribute("Hover") or 0) * (opts.scale or 1)
	Runtime.place(model, cf * CFrame.new(0, hover, 0))
	if mutation == "Dark" then
		Runtime.lightning(model, roll)
	end
	if opts.nameplate ~= false then
		local r, m = V4.RARITY[rarity], V4.MUTATION[mutation]
		local rows = {}
		if opts.nameplate == "mutation" then
			table.insert(rows, { text = mutation, color = m.color or "#FFFFFF", h = 1.5 })
		else
			if opts.loyalty then
				table.insert(rows, {
					bar = opts.loyalty,
					color = V4.loyaltyColor(opts.loyalty),
					back = if opts.loyalty <= 0 then "#5A1010" else "#1E2A22",
					h = 0.66,
					icon = "♥",
					owner = true,
				})
			end
			if m.color then
				table.insert(rows, { text = mutation, color = m.color, h = LINE * 0.9 })
			end
			table.insert(rows, { text = V4.SPECIES[id].name, color = "#FFFFFF", h = LINE * 1.1 })
			table.insert(rows, { text = rarity, color = r.color, h = LINE * 0.9 })
			if opts.typeLine then
				local t = V4.SPECIES[id].type
				table.insert(rows, { text = t, color = V4.TYPE_COLOR[t], h = LINE * 0.9 })
			end
			table.insert(rows, { text = `${short(r.income * m.mult)}/s`, color = "#FFE34D", h = LINE * 0.9 })
			if opts.price then
				table.insert(rows, {
					text = `${short(r.price * m.mult * (if opts.price == "escaped" then 0.6 else 1))}`,
					color = "#5CFF6B",
					h = LINE,
				})
			end
			if opts.price == "escaped" then
				table.insert(rows, 1, { text = "ESCAPED! 40% OFF", color = "#FF8A3D", h = LINE })
			end
		end
		V4.plate(model, rows)
	end
	model.Parent = opts.parent or V4.world
	return model
end

-- Stand-in players (R15 avatars in game) ------------------------------------------------------------------------

local SHIRTS = { "#2F8CFF", "#FF4F7B", "#2CC764", "#FFB21E", "#8B5CF6", "#1FC1C1", "#FFFFFF", "#E84DDB" }
local SKIN = { "#8D5A3B", "#F2C9A0", "#C68E5E" }
-- opts: sit, arms ("up" = cheering / carrying)
function V4.person(cf, i, opts)
	opts = opts or {}
	local box = Blocks.box
	local w = V4.world
	local skin = SKIN[i % 3 + 1]
	local shirt = SHIRTS[i % #SHIRTS + 1]
	local dy = 0
	if opts.sit then
		dy = -1.2
		box(w, "Legs", Vector3.new(2, 0.9, 2.2), cf * CFrame.new(0, 0.45, -0.7), "#2B3A67")
	else
		box(w, "Legs", Vector3.new(2, 2, 1), cf * CFrame.new(0, 1, 0), "#2B3A67")
	end
	box(w, "Torso", Vector3.new(2, 2, 1), cf * CFrame.new(0, 3 + dy, 0), shirt)
	for _, side in { -1, 1 } do
		local arm = if opts.arms == "up"
			then CFrame.new(side * 1.5, 4.6 + dy, 0)
			else CFrame.new(side * 1.5, 3 + dy, 0)
		box(w, "Arm", Vector3.new(0.95, 2, 0.95), cf * arm, skin)
	end
	box(w, "Head", Vector3.new(1.25, 1.25, 1.25), cf * CFrame.new(0, 4.62 + dy, 0), skin)
	box(
		w,
		"Hair",
		Vector3.new(1.4, 0.5, 1.4),
		cf * CFrame.new(0, 5.35 + dy, 0),
		if i % 2 == 0 then "#3B2414" else "#1B1B1B"
	)
	for _, side in { -1, 1 } do
		box(
			w,
			"Eye",
			Vector3.new(0.14, 0.26, 0.05),
			cf * CFrame.new(side * 0.26, 4.72 + dy, -0.64),
			"#141018"
		)
	end
end

-- Invisible anchor carrying a floating label.
function V4.label(pos, lines, width, lineHeight, maxDistance)
	local a = Blocks.box(V4.world, "Anchor", Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), "#FFFFFF", {
		transparency = 1,
	})
	return Blocks.floating(a, lines, width, lineHeight, 0, maxDistance or 600)
end

return V4
