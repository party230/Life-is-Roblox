--!nocheck
-- Runs the real world builder (src/server/World/Builder.luau) headless in Lune, puts brainrots on the conveyor and
-- in the bases with the real Brainrot.create, and dumps every part, light and text label for world.mjs (three.js)
-- to render. Usage (repo root): lune run tools/preview/world.luau > build/world.json

local Runtime = require("./runtime")
local load, place = Runtime.load, Runtime.place
local Random, CFrame = Runtime.Random, Runtime.CFrame
local roblox = require("@lune/roblox")
local Color3 = roblox.Color3

local Belt = load("src/shared/Logic/Belt.luau")
local BeltTrack = load("src/shared/World/BeltTrack.luau")
local Brainrot = load("src/shared/World/Brainrot.luau")
local Builder = load("src/server/World/Builder.luau")
local Catalog = load("src/shared/Logic/Catalog.luau")
local Config = load("src/shared/Config/init.luau")
local Format = load("src/shared/Util/Format.luau")
local Ghosts = load("src/server/World/Ghosts.luau")
local Hub = load("src/server/World/Hub.luau")
local OwnerStatus = load("src/shared/World/OwnerStatus.luau")
local ShopStock = load("src/shared/Logic/ShopStock.luau")

local plots = Builder.build()
local hub = Builder.hub()

local rng = Random.new(3)
local function roll()
	return rng:NextNumber()
end

local function stand(model, cf, parent)
	place(model, cf * CFrame.new(0, model:GetAttribute("Hover") or 0, 0))
	Runtime.lightning(model, roll)
	model.Parent = parent
end

-- The belt, full: twelve brainrots a spawn apart, one of them escaped from a base
for i, item in
	{
		{ "cappuccino_assassino", "Epic", "Dark" },
		{ "tung_tung_tung_sahur", "Common", "Normal" },
		{ "brr_brr_patapim", "Uncommon", "Normal" },
		{ "ballerina_cappuccina", "Common", "Gold" },
		{ "tralalero_tralala", "Rare", "Normal", true },
		{ "bombardiro_crocodilo", "Common", "Normal" },
		{ "brr_brr_patapim", "Epic", "Normal" },
		{ "tung_tung_tung_sahur", "Uncommon", "Rainbow" },
		{ "bombardiro_crocodilo", "Common", "Normal" },
		{ "ballerina_cappuccina", "Uncommon", "Normal" },
		{ "tralalero_tralala", "Common", "Normal" },
		{ "cappuccino_assassino", "Rare", "Normal" },
	}
do
	local id, rarity, variant, escaped = item[1], item[2], item[3], item[4] == true
	local model = Brainrot.create(id, rarity, variant, {
		price = ShopStock.price(rarity, variant, escaped),
		escaped = escaped,
	})
	local spacing = Belt.length() / Config.Shop.BELT_MAX_ITEMS
	stand(model, BeltTrack.cframe((i - 0.6) * spacing), hub.beltItems)
end

-- The rare-spawn alarm, going off
hub.announceLabels[1].Text = "DARK SPAWNED!"
hub.announceLabels[1].TextColor3 = Color3.fromHex(Config.Variants.byId.Dark.nameColor)
hub.announceLabels[2].Text = "Epic Cappuccino Assassino is on the belt"
hub.announceGui.Enabled = true
for _, alarm in hub.alarms do
	alarm.Color = Color3.fromHex(Hub.ALARM_ON)
end

-- Bases. Entries: brainrot, rarity, mutation, loyalty 0..1, timer 0..1 (owner rows, your base only)
local function fill(index, sign, open, cash, entries)
	local refs = plots[index]
	refs.signLabel.Text = sign
	refs.collectorLabel.Text = Format.cash(cash)
	Builder.showPedestals(refs, open, function(slot)
		local e = entries[slot]
		return e and Config.Rarities.byId[e[2]].color
	end)
	for slot, e in entries do
		local model = Brainrot.create(e[1], e[2], e[3])
		stand(model, Builder.pedestalTop(refs, slot), refs.brainrots)
		if e[4] then
			local gui = model.PrimaryPart:FindFirstChild("Nameplate"):FindFirstChild("Nameplate")
			OwnerStatus.attach(gui)
			OwnerStatus.set(gui, e[4], e[5])
		end
	end
	return refs
end

fill(1, "Your Base", Config.Game.START_SLOTS, 84200, {
	[1] = { "brr_brr_patapim", "Epic", "Normal", 0.92, 0.9 },
	[2] = { "tung_tung_tung_sahur", "Common", "Gold", 0.7, 0.62 },
	[3] = { "ballerina_cappuccina", "Rare", "Normal", 0.35, 0.2 },
	[4] = { "tralalero_tralala", "Legendary", "Normal", 0.6, 0.45 },
	[5] = { "bombardiro_crocodilo", "Uncommon", "Normal", 0.12, 0.08 },
	[6] = { "cappuccino_assassino", "Mythic", "Dark", 0.83, 0.75 },
	[7] = { "tung_tung_tung_sahur", "Uncommon", "Normal", 0.4, 0.33 },
	[8] = { "brr_brr_patapim", "Rare", "Rainbow", 1, 1 },
	[10] = { "ballerina_cappuccina", "Common", "Normal", 0.62, 0.7 },
})
-- the +4 pedestals pass, and mutations next to each other
fill(2, "Neighbour's Base", Config.Game.START_SLOTS + Config.Products.EXTRA_PEDESTALS, 402000, {
	[1] = { "tralalero_tralala", "Mythic", "Gold" },
	[2] = { "brr_brr_patapim", "Legendary", "Normal" },
	[3] = { "cappuccino_assassino", "Epic", "Normal" },
	[4] = { "tung_tung_tung_sahur", "Rare", "Rainbow" },
	[11] = { "bombardiro_crocodilo", "Secret", "Normal" },
	[13] = { "ballerina_cappuccina", "Uncommon", "Dark" },
})
local roster = Catalog.spawnable()
for i = 3, Config.Game.PLOT_COUNT do
	if i % 3 ~= 0 then
		fill(i, "Brainrotter's Base", Config.Game.START_SLOTS, 0, {
			[1] = { roster[i % #roster + 1].id, "Uncommon", "Normal" },
			[2] = { roster[(i + 2) % #roster + 1].id, "Common", "Normal" },
			[5] = { roster[(i + 4) % #roster + 1].id, "Rare", "Gold" },
		})
	end
end

-- Night ghosts: CycleService puts them in the world at night, so only the night shots draw them
local ghosts = Ghosts.build()
for _, d in ghosts:GetDescendants() do
	if d:IsA("BasePart") then
		d:SetAttribute("NightOnly", true)
	end
end
ghosts.Parent = Runtime.workspace

print(Runtime.dump({
	plotOrigin = Runtime.comps(plots[1].origin),
	neighbourBase = Runtime.comps(plots[2].origin),
}))
