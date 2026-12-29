--!nocheck
-- What Server.spec and Client.spec both need to find their way round the running server.

local Server = require("./FakeServer")
local roblox = require("@lune/roblox")

Server.start()
local load = Server.load
local Belt = load("src/shared/Logic/Belt.luau")
local BeltTrack = load("src/shared/World/BeltTrack.luau")
local BrainrotService = load("src/server/Services/BrainrotService.luau")
local Builder = load("src/server/World/Builder.luau")
local Config = load("src/shared/Config/init.luau")
local Roll = load("src/shared/Logic/Roll.luau")

local World = {}

World.hub = Builder.hub()

function World.onBelt()
	return World.hub.beltItems:GetChildren()
end

function World.distOf(model)
	return Belt.walked(model:GetAttribute("BeltDist"), Server.now() - model:GetAttribute("BeltAt"))
end

function World.promptOf(model)
	return model.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
end

-- The id a player's shop screen has for a brainrot on the belt.
function World.idOf(player, model)
	for _, l in Server.last(player, "ShopState")[1].listings do
		if l.startAt == model:GetAttribute("BeltAt") then
			return l.id
		end
	end
	error("not listed")
end

-- Beside the belt at a buy point.
function World.goToBuyPoint(player, index)
	local cf = BeltTrack.cframe(Belt.distAt(Config.Layout.BUY_POINTS[index]))
	Server.moveTo(player, (cf * roblox.CFrame.new(9.6, 0, 0)).Position)
end

-- Waits until a brainrot is on offer at a buy point and returns its model and prompt.
function World.waitForOffer(index)
	for _ = 1, 200 do
		for _, model in World.onBelt() do
			if Belt.buyPointAt(World.distOf(model)) == index and World.promptOf(model).Enabled then
				return model, World.promptOf(model)
			end
		end
		Server.advance(0.1)
	end
	error("nothing came past the buy point")
end

function World.own(player, speciesId, rarity, variant)
	local b = Roll.newBrainrot(BrainrotService.newId(), speciesId, rarity, variant, player.UserId, 0)
	return b, BrainrotService.give(player, b)
end

return World
