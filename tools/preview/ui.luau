--!nocheck
-- Plays short scenes with the real client and server (tests/FakeServer.luau, FakeClient.luau) and dumps what is on the
-- player's screen as JSON for ui.mjs to draw. Needs Packages/ (wally install).
-- Usage (repo root): see README.md (Previews)

local Client = require("../../tests/FakeClient")
local Server = require("../../tests/FakeServer")
local World = require("../../tests/ServerWorld")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

Server.start()
local Config = Server.load("src/shared/Config/init.luau")
local Catalog = Server.load("src/shared/Logic/Catalog.luau")
local DataService = Server.load("src/server/Services/DataService.luau")
local ShopService = Server.load("src/server/Services/ShopService.luau")

-- Screen -> JSON -----------------------------------------------------------------------------------------------------

local function rgb(c)
	return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end

local function dim2(d)
	return { d.X.Scale, d.X.Offset, d.Y.Scale, d.Y.Offset }
end

local function prop(inst, name, default)
	local ok, value = pcall(function()
		return inst[name]
	end)
	return if ok and value ~= nil then value else default
end

local function dump(inst)
	local node = {
		name = inst.Name,
		visible = inst.Visible,
		pos = dim2(prop(inst, "Position", roblox.UDim2.new())),
		size = dim2(prop(inst, "Size", roblox.UDim2.new())),
		anchor = {
			prop(inst, "AnchorPoint", roblox.Vector2.zero).X,
			prop(inst, "AnchorPoint", roblox.Vector2.zero).Y,
		},
		z = prop(inst, "ZIndex", 1),
		color = rgb(inst.BackgroundColor3),
		alpha = 1 - inst.BackgroundTransparency,
		clip = prop(inst, "ClipsDescendants", false),
		auto = prop(inst, "AutomaticSize", roblox.Enum.AutomaticSize.None).Name,
		children = {},
	}
	if inst:IsA("TextLabel") or inst:IsA("TextButton") then
		node.text = inst.Text
		node.textColor = rgb(inst.TextColor3)
		node.textSize = inst.TextSize
		if prop(inst, "TextScaled", false) then
			node.fit = inst:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize
		end
		node.align = prop(inst, "TextXAlignment", roblox.Enum.TextXAlignment.Center).Name
		node.font = if string.find(tostring(prop(inst, "FontFace", "")), "Nunito", 1, true)
			then "Nunito"
			else "Fredoka"
	elseif inst:IsA("ScrollingFrame") then
		node.canvas = inst.CanvasSize.Y.Offset
		node.bar = { width = inst.ScrollBarThickness, color = rgb(inst.ScrollBarImageColor3) }
	elseif inst:IsA("ViewportFrame") then
		local model, camera = inst:FindFirstChildOfClass("Model"), inst:FindFirstChildOfClass("Camera")
		local at, look = camera.CFrame.Position, camera.CFrame.LookVector
		node.brainrot = {
			species = model:GetAttribute("SpeciesId"),
			variant = model:GetAttribute("Variant") or "Normal",
			size = { inst.Size.X.Offset, inst.Size.Y.Offset },
			-- the card's own camera, for portraits.luau
			turn = select(2, model.PrimaryPart.CFrame:ToOrientation()),
			camera = { at.X, at.Y, at.Z },
			look = { look.X, look.Y, look.Z },
			fov = camera.FieldOfView,
		}
	end
	for _, child in inst:GetChildren() do
		if child:IsA("GuiObject") then
			table.insert(node.children, dump(child))
		elseif child:IsA("UICorner") then
			node.corner = { child.CornerRadius.Scale, child.CornerRadius.Offset }
		elseif child:IsA("UIStroke") then
			node.stroke = { color = rgb(child.Color), width = child.Thickness }
			node.stroke.rainbow = child:FindFirstChildOfClass("UIGradient") ~= nil
		elseif child:IsA("UIPadding") then
			node.padding = { child.PaddingLeft.Offset, child.PaddingRight.Offset }
		elseif child:IsA("UIListLayout") then
			node.gap = child.Padding.Offset
		end
	end
	return node
end

local scenes = {}
local function snap(name, background, player)
	local root = player.client.gui:FindFirstChildOfClass("ScreenGui"):FindFirstChild("Root")
	table.insert(scenes, { name = name, background = background, root = dump(root) })
end

-- Scenes ---------------------------------------------------------------------------------------------------------------

local nextUser = 900
local function join(cash)
	nextUser += 1
	local player = Server.join(nextUser, "Ann", true)
	DataService.get(player).cash = cash
	return player
end

Server.advance(50)
local ann = join(12_400)
for i, species in
	{ "ballerina_cappuccina", "tralalero_tralala", "bombardiro_crocodilo", "cappuccino_assassino" }
do
	World.own(ann, species, if i % 2 == 0 then "Rare" else "Uncommon", if i == 3 then "Gold" else "Normal")
end
-- one of each kind of card, a runaway among them
local escaped = World.own(ann, "tung_tung_tung_sahur", "Rare", "Normal")
local Belt = Server.load("src/shared/Logic/Belt.luau")
local back = Belt.distAt(Config.Layout.BUY_POINTS[1]) - 9 * Belt.speed() -- 3 s short of the sign when the picture is taken
Server.load("src/server/Services/BrainrotService.luau").take(ann, { escaped.id })
ShopService.addEscaped(escaped, back)
Server.advance(5)
ann.client.press("Shop")
ann.client.press("i")
Server.advance(1)
snap("ui-shop", "world-conveyor-day.png", ann)
ann.client.press("✕")
Server.leave(ann)

Client.studio = true
local bob = join(12_400)
Client.studio = false
World.own(bob, "tralalero_tralala", "Epic", "Rainbow")
Server.advance(1.2)
Server.send(bob, "DevAction", "RareSpawn")
Server.advance(0.5)
snap("ui-hud-day", "world-pedestals-day.png", bob)
Server.send(bob, "DevSetPhase", "Night")
Server.advance(70)
snap("ui-hud-night", "world-hub-night.png", bob)
Server.send(bob, "DevSetPhase", "Day")
Server.leave(bob)

local cat = join(250_000)
local b = World.own(cat, "bombardiro_crocodilo", "Rare", "Gold")
local data = DataService.get(cat)
data.food[Config.Food.list[2].id] = 6
b.loyalty = 62
b.timerDays *= 0.2
DataService.sendSnapshot(cat)
Server.advance(3)
cat.client.showCard(b.id)
Server.advance(0.5)
snap("ui-brainrot-card", "world-pedestals-day.png", cat)
cat.client.showCard(nil)
cat.client.openPrompt(World.hub.foodCounter:FindFirstChildOfClass("ProximityPrompt"))
Server.advance(0.5)
snap("ui-food-shop", "world-hub-day.png", cat)
Server.leave(cat)

-- storage: picked the same way as in the approved mockup, then the question
local dan = join(12_400)
local pile = {
	{ "tung_tung_tung_sahur", "Common" },
	{ "los_orcalitos", "Common" },
	{ "bananita_dolphinita", "Common" },
	{ "tralalero_tralala", "Common" },
	{ "svinino_bombondino", "Common" },
	{ "bombardino_gusini", "Common", "Gold" },
	{ "tralalero_tralala", "Common", "Rainbow" },
	{ "glorbo_fruttodrillo", "Uncommon" },
	{ "spioniro_golubiro", "Uncommon" },
	{ "bombardiro_crocodilo", "Uncommon" },
	{ "cavallo_virtuoso", "Uncommon" },
	{ "elefantino_frigorifero", "Uncommon", "Gold" },
	{ "las_tralaleritas", "Rare" },
	{ "chimpanzini_bananini", "Rare" },
	{ "la_grande_combinasion", "Rare" },
	{ "cappuccino_assassino", "Common", "Dark" },
}
for i = 1, 10 do
	World.own(dan, Catalog.spawnable()[i].id, if i > 8 then "Legendary" else "Epic", "Normal")
end
for _, b in pile do
	World.own(dan, b[1], b[2], b[3] or "Normal")
end
Server.advance(1.2)
dan.client.press("Storage")
dan.client.press("+ Plain Commons")
dan.client.pressCard("Tung Tung Tung Sahur", "$50") -- unpick one, and take a Rainbow instead
dan.client.pressCard("Tralalero Tralala", "Rainbow")
snap("ui-storage", "world-pedestals-day.png", dan)
dan.client.press("SELL 5 for $400")
snap("ui-sell-confirm", "world-pedestals-day.png", dan)
Server.leave(dan)

print(serde.encode("json", scenes))
