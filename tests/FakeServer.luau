--!nocheck
-- Runs the real server (src/server/init.server.luau and every service) in Lune against a small stand-in for the
-- engine, on a virtual clock, so tests can join, walk about, buy and wait out a night in milliseconds.
-- Stand-ins: Players, RunService, task, os clocks, remotes (the real Net wrapper on recorded events), TweenService,
-- PathfindingService (straight lines) and ProfileStore (saves in memory). Not covered: physics, rendering, real
-- pathfinding, DataStores.

local Runtime = require("../tools/preview/runtime")
local roblox = require("@lune/roblox")
local Instance, Vector3, CFrame, Enum = roblox.Instance, roblox.Vector3, roblox.CFrame, roblox.Enum

local Server = { warnings = {} }

-- Lune parts have a CFrame but no Position, and it can't be added; read it off the CFrame instead.
function Runtime.rewrite(source)
	for _, part in { "%w*[rR]oot", "collector", "foodCounter", "r" } do
		source = string.gsub(source, `(%f[%w]{part})%.Position%f[^%w]`, "%1.CFrame.Position")
	end
	return source
end

-- Signals and the clock ----------------------------------------------------------------------------------------

local function newSignal()
	local handlers = {}
	return {
		Connect = function(_, fn)
			handlers[fn] = true
			return {
				Disconnect = function()
					handlers[fn] = nil
				end,
			}
		end,
		Fire = function(_, ...)
			for fn in table.clone(handlers) do
				Server.task.spawn(fn, ...)
			end
		end,
	}
end

local now = 1_000_000
local waiting = {} -- { at, thread, args }

local function resume(thread, ...)
	local ok, err = coroutine.resume(thread, ...)
	if not ok then
		error(`{err}\n{debug.traceback(thread)}`, 0)
	end
end

local function schedule(at, thread, ...)
	table.insert(waiting, { at = at, thread = thread, args = table.pack(...) })
end

local function threadOf(fn)
	return if type(fn) == "thread" then fn else coroutine.create(fn)
end

Server.task = {
	spawn = function(fn, ...)
		local thread = threadOf(fn)
		resume(thread, ...)
		return thread
	end,
	defer = function(fn, ...)
		schedule(now, threadOf(fn), ...)
	end,
	delay = function(seconds, fn, ...)
		schedule(now + seconds, threadOf(fn), ...)
	end,
	wait = function(seconds)
		schedule(now + (seconds or 0), coroutine.running())
		return coroutine.yield()
	end,
}

local heartbeat = newSignal()
local STEP = 0.05

-- Lets `seconds` of game time pass. `every(now)` runs after each frame.
function Server.advance(seconds, every)
	local finish = now + seconds
	while now < finish - 1e-9 do
		now += STEP
		local due = {}
		for i = #waiting, 1, -1 do
			if waiting[i].at <= now then
				table.insert(due, 1, table.remove(waiting, i))
			end
		end
		for _, w in due do
			resume(w.thread, table.unpack(w.args, 1, w.args.n))
		end
		heartbeat:Fire(STEP)
		if every then
			every(now)
		end
	end
end

function Server.now()
	return now
end

-- Instance members Lune doesn't have -----------------------------------------------------------------------------

local signals = {}
local nextId = 0
local function signalOf(inst, event)
	local id = inst:GetAttribute("FakeId")
	if not id then
		nextId += 1
		id = nextId
		inst:SetAttribute("FakeId", id)
	end
	local key = `{id}.{event}`
	signals[key] = signals[key] or newSignal()
	return signals[key]
end
for class, event in { RemoteEvent = "OnServerEvent", ProximityPrompt = "Triggered", Tool = "Activated" } do
	roblox.implementProperty(class, event, function(self)
		return signalOf(self, event)
	end)
end
roblox.implementProperty("Instance", "ChildAdded", function(self)
	return signalOf(self, "ChildAdded")
end)
roblox.implementMethod("Instance", "GetAttributeChangedSignal", function(self, name)
	return signalOf(self, `Attribute.{name}`)
end)
roblox.implementMethod("Workspace", "GetServerTimeNow", function()
	return now
end)
roblox.implementMethod("Sound", "Play", function() end)
roblox.implementMethod("Model", "PivotTo", function(self, cf)
	Runtime.place(self, cf)
end)

local Players = { PlayerAdded = newSignal(), PlayerRemoving = newSignal() }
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
	table.insert(log, { ... })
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

local guids = 0
local services = {
	Players = Players,
	RunService = {
		Heartbeat = heartbeat,
		IsServer = function()
			return true
		end,
		IsStudio = function()
			return true
		end,
	},
	HttpService = {
		GenerateGUID = function()
			guids += 1
			return string.format("%08x-0000-4000-8000-%012x", guids, guids)
		end,
	},
	TweenService = {
		Create = function(_, inst, _info, goals)
			return {
				Play = function()
					for key, value in goals do
						inst[key] = value
					end
				end,
			}
		end,
	},
	PathfindingService = {
		CreatePath = function()
			local points = {}
			return {
				Status = Enum.PathStatus.Success,
				ComputeAsync = function(_, from, to)
					Server.task.wait(0.1)
					points = { { Position = from }, { Position = to } }
				end,
				GetWaypoints = function()
					return points
				end,
			}
		end,
	},
	MarketplaceService = {
		PromptGamePassPurchaseFinished = newSignal(),
		UserOwnsGamePassAsync = function()
			return false
		end,
	},
}
local globals = Runtime.globals
local game = globals.game
globals.game = {
	GetService = function(_, name)
		return services[name] or game:GetService(name)
	end,
}
globals.task = Server.task
globals.os = setmetatable({
	clock = function()
		return now
	end,
	time = function()
		return math.floor(now)
	end,
}, { __index = os })
globals.TweenInfo = { new = function() end }
globals.warn = function(...)
	table.insert(Server.warnings, table.concat({ ... }, " "))
end

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end

Server.saves = {}
Runtime.fake("src/server/Vendor/ProfileStore.luau", {
	New = function(_, template)
		return {
			StartSessionAsync = function(_, key)
				local profile = { Data = deepCopy(Server.saves[key] or template), OnSessionEnd = newSignal() }
				function profile.EndSession()
					Server.saves[key] = deepCopy(profile.Data)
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
	Runtime.load("src/server/init.server.luau")
end

function Server.join(userId, name)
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
		CharacterAdded = newSignal(),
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
	Server.send(player, "ClientReady")
	Server.advance(0.2)
	return player
end

function Server.leave(player)
	Players.PlayerRemoving:Fire(player)
	table.remove(players, table.find(players, player))
	player.Parent = nil
	player.Character:Destroy()
	Server.advance(0.2)
end

-- As if the player's client fired a remote.
function Server.send(player, remoteName, ...)
	local remote = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes"):FindFirstChild(remoteName)
	signalOf(remote, "OnServerEvent"):Fire(player, ...)
end

-- As if the player used a ProximityPrompt.
function Server.usePrompt(player, prompt)
	signalOf(prompt, "Triggered"):Fire(player)
end

function Server.moveTo(player, position)
	player.Character.PrimaryPart.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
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
