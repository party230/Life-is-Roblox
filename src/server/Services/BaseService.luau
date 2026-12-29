--!strict
-- Plots: builds the map, gives every player a free base as soon as their save has loaded (next to a friend if
-- possible), spawns them there, and frees the base when they leave.

local Players = game:GetService("Players")
local StarterPack = game:GetService("StarterPack")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Config = require(ReplicatedStorage.Shared.Config)
local Plots = require(ReplicatedStorage.Shared.Logic.Plots)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)

local Bat = require(script.Parent.Parent.World.Bat)
local Builder = require(script.Parent.Parent.World.Builder)
local DataService = require(script.Parent.DataService)

export type PlotRefs = Builder.PlotRefs

local BaseService = {
	assigned = Signal.new() :: Signal.Signal<Player, PlotRefs>,
	released = Signal.new() :: Signal.Signal<Player, PlotRefs>,
}

local refs: { [number]: PlotRefs } = {}
local owners: { [number]: Player } = {}
local plotOf: { [Player]: number } = {}

function BaseService.plotOf(player: Player): number?
	return plotOf[player]
end

function BaseService.refs(index: number): PlotRefs
	return refs[index]
end

function BaseService.refsFor(player: Player): PlotRefs?
	local index = plotOf[player]
	return if index then refs[index] else nil
end

function BaseService.ownerOf(index: number): Player?
	return owners[index]
end

local function spawnAtPlot(player: Player)
	local r = BaseService.refsFor(player)
	local character = player.Character
	if r and character then
		character:PivotTo(Builder.spawnCFrame(r))
	end
end

local function assign(player: Player, index: number): boolean
	if not refs[index] or owners[index] or plotOf[player] or player.Parent ~= Players then
		return false
	end
	owners[index] = player
	plotOf[player] = index
	local r = refs[index]
	-- Roblox display names are already filtered; base names typed by players will go through TextService.
	r.signLabel.Text = `{player.DisplayName}'s Base`
	r.model:SetAttribute("OwnerUserId", player.UserId)
	spawnAtPlot(player)
	BaseService.assigned:fire(player, r)
	return true
end

local function isFriend(a: Player, b: Player): boolean
	local ok, result = pcall(a.IsFriendsWithAsync, a, b.UserId)
	return ok and result == true
end

-- Free plot next to a friend if there is one, else the first free plot.
local function autoAssign(player: Player)
	for i = 1, Config.Game.PLOT_COUNT do
		if not owners[i] then
			local left, right = Plots.neighbours(i)
			for _, n in { left, right } do
				local neighbour = owners[n]
				if neighbour and isFriend(player, neighbour) and assign(player, i) then
					return
				end
			end
		end
	end
	-- isFriend yields, so look again: a plot that was free above may be gone by now
	for i = 1, Config.Game.PLOT_COUNT do
		if assign(player, i) then
			return
		end
	end
	if player.Parent == Players then
		-- Server is full of plots (shouldn't happen with MaxPlayers = PLOT_COUNT).
		player:Kick("This server has no free bases. Please try another server.")
	end
end

local function release(player: Player)
	local index = plotOf[player]
	plotOf[player] = nil
	if not index then
		return
	end
	owners[index] = nil
	local r = refs[index]
	r.signLabel.Text = "FREE BASE"
	r.model:SetAttribute("OwnerUserId", nil)
	BaseService.released:fire(player, r)
end

function BaseService.init()
	refs = Builder.build()
	-- everyone carries the Bonk bat (style reference); it catches runaways (and thieves, from build step 3)
	if not StarterPack:FindFirstChild("Bonk Bat") then
		Bat.build().Parent = StarterPack
	end
	StarterPlayer.CameraMaxZoomDistance = Config.Game.CAMERA_MAX_ZOOM
	StarterPlayer.CameraMinZoomDistance = Config.Game.CAMERA_MIN_ZOOM
end

function BaseService.start()
	local function setup(player: Player)
		player.CameraMaxZoomDistance = Config.Game.CAMERA_MAX_ZOOM
		player.CameraMinZoomDistance = Config.Game.CAMERA_MIN_ZOOM
		player.CharacterAdded:Connect(function(character)
			if plotOf[player] then
				character:WaitForChild("HumanoidRootPart", 5)
				task.defer(spawnAtPlot, player)
			end
		end)
	end
	Players.PlayerAdded:Connect(setup)
	for _, player in Players:GetPlayers() do
		setup(player)
	end

	DataService.loaded:connect(autoAssign)
	Players.PlayerRemoving:Connect(release)
end

return BaseService
