--!nocheck
-- Runs the real client (src/client: Fusion UI and controllers) for one FakeServer player, wired to that server through
-- the real remotes. Needs Packages/ (scripts/install-tools.sh, then wally install).

local Engine = require("./FakeEngine")
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local Instance, Vector2 = roblox.Instance, roblox.Vector2

local FUSION = "Packages/_Index/elttob_fusion@0.3.0/fusion/src"

local Client = {}

function Client.available()
	return fs.isDir(FUSION)
end

function Client.start(player, world)
	local workspace = world:GetService("Workspace") -- the server's own world stands in for its replicated copy
	local self = { player = player }
	local input, prompts, renderStepped = Engine.signal(), Engine.signal(), Engine.signal()
	Engine.frames[self] = renderStepped
	local bound = {}

	local Runtime = Engine.runtime({
		Players = { LocalPlayer = player },
		RunService = {
			Heartbeat = Engine.heartbeat,
			RenderStepped = renderStepped,
			IsServer = function()
				return false
			end,
			IsClient = function()
				return true
			end,
			IsStudio = function()
				return self.studio == true
			end,
			BindToRenderStep = function(_, name, _priority, fn)
				bound[name] = renderStepped:Connect(fn)
			end,
			UnbindFromRenderStep = function(_, name)
				bound[name].Disconnect()
			end,
		},
		Lighting = world:GetService("Lighting"),
		UserInputService = { InputBegan = input },
		ProximityPromptService = { PromptTriggered = prompts },
		CollectionService = {
			GetTagged = function(_, tag)
				local out = {}
				if not self.animateWorld then
					return out -- searching the world every frame is slow; tests turn it on when they need it
				end
				for _, d in workspace:GetDescendants() do
					if d:HasTag(tag) then
						table.insert(out, Engine.intern(d))
					end
				end
				return out
			end,
			AddTag = function(_, inst, tag)
				inst:AddTag(tag)
			end,
			HasTag = function(_, inst, tag)
				return inst:HasTag(tag)
			end,
			GetInstanceAddedSignal = function(_, tag)
				return Engine.signalOf(workspace, `Added.{tag}.{player.UserId}`)
			end,
			GetInstanceRemovedSignal = function(_, tag)
				return Engine.signalOf(workspace, `Removed.{tag}.{player.UserId}`)
			end,
		},
	}, self)
	Runtime.globals.workspace = workspace
	workspace.CurrentCamera.ViewportSize = Vector2.new(1440, 664)

	local storage = Runtime.dataModel:GetService("ReplicatedStorage")
	local remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	remotes:SetAttribute("ClientOf", player.UserId)
	remotes.Parent = storage
	local packages = Instance.new("Folder")
	packages.Name = "Packages"
	packages.Parent = storage
	Runtime.mirror(FUSION, "Fusion", packages)
	Runtime.mirror("src/client", "Client", Runtime.dataModel:GetService("StarterPlayer"))

	-- Fusion un-parents instances it has already destroyed, which Roblox allows and Lune doesn't.
	local rewrite = Runtime.rewrite
	function Runtime.rewrite(source)
		return (
			string.gsub(
				rewrite(source),
				"oldInstance%.Parent = nil",
				"pcall(function() oldInstance.Parent = nil end)"
			)
		)
	end

	local gui = Instance.new("Folder")
	gui.Name = "PlayerGui"
	player.WaitForChild = function(_, name)
		return if name == "PlayerGui" then gui else nil
	end

	self.gui = gui
	self.load = Runtime.load
	function self.stop()
		self.stopped = true
		Engine.frames[self] = nil
	end
	function self.receive(remoteName, ...)
		Engine.signalOf(remotes:WaitForChild(remoteName), "OnClientEvent"):Fire(...)
	end
	function self.openPrompt(prompt)
		prompts:Fire(prompt)
	end

	-- On screen: the element and everything above it is visible.
	local function shown(inst)
		while inst and inst ~= gui do
			if inst:IsA("GuiObject") and not inst.Visible then
				return false
			end
			inst = inst.Parent
		end
		return true
	end
	-- Every text on screen, top to bottom in tree order.
	function self.texts()
		local out = {}
		for _, d in gui:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and shown(d) then
				table.insert(out, d.Text)
			end
		end
		return out
	end
	function self.sees(text)
		for _, t in self.texts() do
			if string.find(t, text, 1, true) then
				return true
			end
		end
		return false
	end
	-- Presses the button showing `text` (or nearest above it).
	function self.press(text)
		for _, d in gui:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text == text and shown(d) then
				local button = d
				while button and button ~= gui and not button:IsA("GuiButton") do
					button = button.Parent
				end
				if not button or button == gui then -- a caption under its button
					button = d.Parent:FindFirstChildWhichIsA("GuiButton")
				end
				assert(button, `"{text}" is not on a button`)
				Engine.signalOf(button, "Activated"):Fire()
				Engine.advance(0.1)
				return
			end
		end
		error(`no button on screen says "{text}"; there is: {table.concat(self.texts(), " | ")}`)
	end

	-- Taps the card (storage grid) showing all of these texts.
	function self.pressCard(...)
		for _, card in gui:GetDescendants() do
			if card.Name == "Card" and shown(card) then
				local missing = {}
				for _, text in { ... } do
					missing[text] = true
				end
				for _, d in card:GetDescendants() do
					if d:IsA("TextLabel") then
						missing[d.Text] = nil
					end
				end
				if next(missing) == nil then
					Engine.signalOf(card:FindFirstChildWhichIsA("GuiButton"), "Activated"):Fire()
					Engine.advance(0.1)
					return
				end
			end
		end
		error(`no card on screen shows "{table.concat({ ... }, " + ")}"`)
	end

	function self.showCard(brainrotId)
		self.store.cardBrainrot:set(brainrotId)
	end

	player.client = self
	self.studio = Client.studio
	local App = Runtime.load("src/client/UI/App.luau")
	local mount = App.mount
	function App.mount()
		self.store = mount()
		return self.store
	end
	Runtime.load("src/client/init.client.luau")
	return self
end

return Client
