--!nocheck
-- Runs the real server (src/server/init.server.luau and every service) in Lune on tests/FakeEngine.luau, so tests can
-- join, walk about, buy and wait out a night in milliseconds. Pathfinding is a straight line and ProfileStore keeps
-- saves in memory.

local Engine = require("./FakeEngine")
local roblox = require("@lune/roblox")
local Instance, Vector3, CFrame, Enum = roblox.Instance, roblox.Vector3, roblox.CFrame, roblox.Enum

local Server = { warnings = Engine.warnings, advance = Engine.advance, now = Engine.now }

local Players = { PlayerAdded = Engine.signal(), PlayerRemoving = Engine.signal() }
local players = {}
function Players.GetPlayers()
	return table.clone(players)
end
function Players.GetPlayerByUserId(_, id)
	for _, p in players do
		if p.UserId == id then
			return p
		end
	end
	return nil
end

local function record(player, remote, ...)
	local log = player.received[remote.Name] or {}
	player.received[remote.Name] = log
	local args = Engine.copy({ ... })
	table.insert(log, args)
	if player.client then
		player.client.receive(remote.Name, table.unpack(args))
	end
end
for _, class in { "RemoteEvent", "UnreliableRemoteEvent" } do
	roblox.implementMethod(class, "FireClient", function(self, player, ...)
		record(player, self, ...)
	end)
	roblox.implementMethod(class, "FireAllClients", function(self, ...)
		for _, player in players do
			record(player, self, ...)
		end
	end)
end

-- Services ---------------------------------------------------------------------------------------------------------

local Runtime = Engine.runtime({
	Players = Players,
	RunService = {
		Heartbeat = Engine.heartbeat,
		IsServer = function()
			return true
		end,
		IsStudio = function()
			return true
		end,
	},
	PathfindingService = {
		CreatePath = function()
			local points = {}
			return {
				Status = Enum.PathStatus.Success,
				ComputeAsync = function(_, from, to)
					Engine.task.wait(0.1)
					points = { { Position = from }, { Position = to } }
				end,
				GetWaypoints = function()
					return points
				end,
			}
		end,
	},
	MarketplaceService = {
		PromptGamePassPurchaseFinished = Engine.signal(),
		UserOwnsGamePassAsync = function()
			return false
		end,
	},
}, {})

Server.saves = {}
Runtime.fake("src/server/Vendor/ProfileStore.luau", {
	New = function(_, template)
		return {
			StartSessionAsync = function(_, key)
				local profile =
					{ Data = Engine.copy(Server.saves[key] or template), OnSessionEnd = Engine.signal() }
				function profile.EndSession()
					Server.saves[key] = Engine.copy(profile.Data)
				end
				function profile.IsActive()
					return true
				end
				function profile.AddUserId() end
				function profile.Reconcile() end
				function profile.Save() end
				return profile
			end,
		}
	end,
})

-- What tests use -------------------------------------------------------------------------------------------------

Server.load = Runtime.load
Server.workspace = Runtime.workspace

function Server.start()
	if Server.started then
		return
	end
	Server.started = true
	Runtime.dataModel:GetService("Lighting").ClockTime = 14 -- Roblox's default
	Runtime.load("src/server/init.server.luau")
end

-- `withClient` also runs the real client for this player (player.client).
function Server.join(userId, name, withClient)
	local character = Instance.new("Model")
	character.Name = name
	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Anchored = true
	root.Parent = character
	character.PrimaryPart = root
	character.Parent = Runtime.workspace
	local player = {
		UserId = userId,
		Name = name,
		DisplayName = name,
		Parent = Players,
		Character = character,
		CharacterAdded = Engine.signal(),
		received = {}, -- remote name -> list of argument lists
		friends = {},
	}
	function player.IsFriendsWithAsync(_, id)
		return player.friends[id] == true
	end
	function player.Kick(_, why)
		player.kicked = why
	end
	function player.WaitForChild() end
	function player.FindFirstChild() end
	table.insert(players, player)
	Players.PlayerAdded:Fire(player)
	if withClient then
		require("./FakeClient").start(player, Runtime.dataModel) -- says ClientReady itself
	else
		Server.send(player, "ClientReady")
	end
	Server.advance(0.2)
	return player
end

function Server.leave(player)
	if player.client then
		player.client.stop()
		player.client = nil
	end
	Players.PlayerRemoving:Fire(player)
	table.remove(players, table.find(players, player))
	player.Parent = nil
	player.Character:Destroy()
	Server.advance(0.2)
end

-- As if the player's client fired a remote.
function Server.send(player, remoteName, ...)
	local remote =
		Runtime.dataModel:GetService("ReplicatedStorage"):FindFirstChild("Remotes"):FindFirstChild(remoteName)
	Engine.signalOf(remote, "OnServerEvent"):Fire(player, ...)
end

-- As if the player used a ProximityPrompt.
function Server.usePrompt(player, prompt)
	Engine.signalOf(prompt, "Triggered"):Fire(player)
end

function Server.moveTo(player, position)
	player.Character.PrimaryPart.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
end

function Engine.toServer(userId, remoteName, ...)
	Server.send(Players:GetPlayerByUserId(userId), remoteName, table.unpack(Engine.copy({ ... })))
end

-- The last arguments a remote sent this player.
function Server.last(player, remoteName)
	local log = player.received[remoteName]
	return if log then log[#log] else nil
end

-- Has this player been shown a message containing `text`?
function Server.told(player, text)
	for _, args in player.received.Notify or {} do
		if string.find(args[2], text, 1, true) then
			return true
		end
	end
	return false
end

return Server
