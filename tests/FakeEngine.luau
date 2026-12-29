--!nocheck
--!nolint DeprecatedApi
-- A small stand-in for the Roblox engine in Lune: signals, a virtual clock, the task library, remotes, prompts and the
-- few services the game uses. FakeServer.luau and FakeClient.luau run the real server and client on it. Each gets its
-- own copy of the module runtime (tools/preview/runtime.luau), as they do in Roblox; the clock is shared.
-- Not covered: physics, rendering, real pathfinding, DataStores.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Instance, CFrame, Vector3 = roblox.Instance, roblox.CFrame, roblox.Vector3

local Engine = { warnings = {} }

-- Signals ------------------------------------------------------------------------------------------------------

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({ handlers = {} }, Signal)
end

function Signal:Connect(fn)
	local entry = { fn = fn }
	table.insert(self.handlers, entry)
	local function disconnect()
		local i = table.find(self.handlers, entry)
		if i then
			table.remove(self.handlers, i)
		end
	end
	return { Disconnect = disconnect, destroy = disconnect } -- Fusion cleans up tables through destroy()
end

function Signal:Fire(...)
	for _, entry in table.clone(self.handlers) do
		Engine.task.spawn(entry.fn, ...)
	end
end

Engine.signal = Signal.new

-- Clock and task library -----------------------------------------------------------------------------------------

local now = 1_000_000
local reads = 0 -- os.clock moves on a hair each time it's read, as a real one does (Fusion relies on it)
local waiting = {} -- { at, thread, args, owner }

local function resume(thread, ...)
	local ok, err = coroutine.resume(thread, ...)
	if not ok then
		error(`{err}\n{debug.traceback(thread)}`, 0)
	end
end

local function schedule(owner, at, thread, ...)
	table.insert(waiting, { at = at, thread = thread, args = table.pack(...), owner = owner })
	return thread
end

local function threadOf(fn)
	return if type(fn) == "thread" then fn else coroutine.create(fn)
end

-- `owner.stopped` = true ends every thread waiting through that copy of the library (a client that has left).
local function taskLibrary(owner)
	return {
		spawn = function(fn, ...)
			local thread = threadOf(fn)
			resume(thread, ...)
			return thread
		end,
		defer = function(fn, ...)
			return schedule(owner, now, threadOf(fn), ...)
		end,
		delay = function(seconds, fn, ...)
			return schedule(owner, now + seconds, threadOf(fn), ...)
		end,
		wait = function(seconds)
			schedule(owner, now + (seconds or 0), coroutine.running())
			return coroutine.yield()
		end,
	}
end
Engine.task = taskLibrary({})

Engine.heartbeat = Signal.new()
Engine.frames = {} -- client -> its RenderStepped signal
local STEP = 0.05

-- Lets `seconds` of game time pass. `every(now)` runs after each frame.
function Engine.advance(seconds, every)
	local finish = now + seconds
	while now < finish - 1e-9 do
		now += STEP
		reads = 0
		local due = {}
		for i = #waiting, 1, -1 do
			if waiting[i].at <= now then
				table.insert(due, 1, table.remove(waiting, i))
			end
		end
		for _, w in due do
			if not w.owner.stopped then
				resume(w.thread, table.unpack(w.args, 1, w.args.n))
			end
		end
		for _, renderStepped in Engine.frames do
			renderStepped:Fire(STEP)
		end
		Engine.heartbeat:Fire(STEP)
		if every then
			every(now)
		end
	end
end

function Engine.now()
	return now
end

function Engine.copy(value)
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = Engine.copy(v)
	end
	return out
end

-- Instance members Lune doesn't have --------------------------------------------------------------------------------

local signals = {}
local interned = {}
local nextId = 0
local function idOf(inst)
	local id = inst:GetAttribute("FakeId")
	if not id then
		nextId += 1
		id = nextId
		inst:SetAttribute("FakeId", id)
	end
	return id
end

function Engine.signalOf(inst, event)
	local key = `{idOf(inst)}.{event}`
	signals[key] = signals[key] or Signal.new()
	return signals[key]
end

-- Lune hands out a new object each time it returns an instance; this makes them usable as table keys.
function Engine.intern(inst)
	local id = idOf(inst)
	interned[id] = interned[id] or inst
	return interned[id]
end

for class, events in
	{
		Instance = { "ChildAdded" },
		RemoteEvent = { "OnServerEvent", "OnClientEvent" },
		ProximityPrompt = { "Triggered" },
		Tool = { "Activated" },
		GuiObject = { "MouseLeave" },
		GuiButton = { "Activated", "MouseButton1Down", "MouseButton1Up" },
	}
do
	for _, event in events do
		roblox.implementProperty(class, event, function(self)
			return Engine.signalOf(self, event)
		end)
	end
end
roblox.implementMethod("Instance", "GetAttributeChangedSignal", function(self, name)
	return Engine.signalOf(self, `Attribute.{name}`)
end)
roblox.implementMethod("Instance", "GetPropertyChangedSignal", function(self, name)
	return Engine.signalOf(self, `Property.{name}`)
end)
roblox.implementMethod("Workspace", "GetServerTimeNow", function()
	return now
end)
roblox.implementMethod("Sound", "Play", function() end)

local function placeModel(model, cf)
	local root = model.PrimaryPart
	local pivot = root.CFrame * root.PivotOffset
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CFrame = cf * pivot:Inverse() * d.CFrame
		end
	end
end
roblox.implementMethod("Model", "PivotTo", placeModel)
roblox.implementMethod("Model", "GetBoundingBox", function(self)
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, d in self:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local r = d.Size.Magnitude / 2 -- near enough to frame a preview
			lo = lo:Min(d.CFrame.Position - Vector3.one * r)
			hi = hi:Max(d.CFrame.Position + Vector3.one * r)
		end
	end
	return CFrame.new((lo + hi) / 2), hi - lo
end)

-- A client's Remotes folder makes its events as they are asked for (Roblox replicates them) and belongs to a player.
roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	local child = self:FindFirstChild(name)
	if not child and self:GetAttribute("ClientOf") then
		child = Instance.new("RemoteEvent")
		child.Name = name
		child.Parent = self
	end
	return child
end)
roblox.implementMethod("RemoteEvent", "FireServer", function(self, ...)
	Engine.toServer(self.Parent:GetAttribute("ClientOf"), self.Name, ...)
end)

-- Module runtimes -----------------------------------------------------------------------------------------------------

local guids = 0

-- A fresh copy of the module runtime for `owner` (see taskLibrary). `services` are stand-ins that replace or add to the engine's own.
function Engine.runtime(services, owner)
	local lune =
		{ ["@lune/fs"] = fs, ["@lune/luau"] = luau, ["@lune/roblox"] = roblox, ["@lune/serde"] = serde }
	local Runtime = luau.load(fs.readFile("tools/preview/runtime.luau"), {
		debugName = "tools/preview/runtime",
		environment = setmetatable({
			require = function(name)
				return lune[name]
			end,
		}, { __index = getfenv(0) }),
		injectGlobals = false,
	})()

	-- Lune parts have a CFrame but no Position, and it can't be added; read it off the CFrame instead.
	function Runtime.rewrite(source)
		for _, part in { "%w*[rR]oot", "collector", "foodCounter", "r" } do
			source = string.gsub(source, `(%f[%w]{part})%.Position%f[^%w]`, "%1.CFrame.Position")
		end
		return source
	end

	local all = {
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
	}
	for name, service in services do
		all[name] = service
	end
	local globals = Runtime.globals
	local game = globals.game
	globals.game = {
		GetService = function(_, name)
			return all[name] or game:GetService(name)
		end,
	}
	globals.task = taskLibrary(owner)
	globals.os = setmetatable({
		clock = function()
			reads += 1
			return now + reads * 1e-8
		end,
		time = function()
			return math.floor(now)
		end,
	}, { __index = os })
	globals.TweenInfo = { new = function() end }
	globals.typeof = function(value)
		return if getmetatable(value) == Signal then "RBXScriptSignal" else typeof(value)
	end
	globals.xpcall = function(fn, handler, ...) -- Lune's own errors aren't strings
		return xpcall(fn, function(err)
			return handler(tostring(err))
		end, ...)
	end
	globals.warn = function(...)
		table.insert(Engine.warnings, table.concat({ ... }, " "))
	end
	Runtime.game = globals.game
	return Runtime
end

return Engine
