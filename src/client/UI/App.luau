--!strict
-- Mounts the game UI. Everything is laid out in design px (1440x664 landscape phone) inside a root frame
-- that's scaled to the real screen, so the mockups translate 1:1.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage.Shared.Config)
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local Hud = require(script.Parent.Components.Hud)
local BrainrotCard = require(script.Parent.Components.BrainrotCard)
local FoodPanel = require(script.Parent.Components.FoodPanel)
local SellConfirm = require(script.Parent.Components.SellConfirm)
local ShopPanel = require(script.Parent.Components.ShopPanel)
local StoragePanel = require(script.Parent.Components.StoragePanel)
local Store = require(script.Parent.Store)
local Theme = require(script.Parent.Theme)

type Scope = Fusion.Scope<typeof(Fusion)>

local App = {}

-- Studio-only test buttons down the left side under Storage (N = day/night). The server ignores them on live servers.
local function DevBar(scope: Scope, store: Store.Store): Instance
	local function toggleDay()
		Remotes.DevSetPhase:fire(if Fusion.peek(store.phase) == "Night" then "Day" else "Night")
	end
	table.insert(
		scope,
		UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == Enum.KeyCode.N then
				toggleDay()
			end
		end)
	)
	local function action(name: string): () -> ()
		return function()
			Remotes.DevAction:fire(name)
		end
	end
	local buttons: { Instance } = {}
	for i, def in
		{
			{ label = "+$10M", onClick = action("AddCash") },
			{ label = "Rare spawn", onClick = action("RareSpawn") },
			{ label = "Day ⇄ Night (N)", onClick = toggleDay },
			{ label = "Expire my timers", onClick = action("ExpireTimers") },
			{ label = "Midnight now", onClick = action("Midnight") },
		}
	do
		buttons[i] = scope:New("TextButton")({
			Name = "DevButton",
			Position = UDim2.fromOffset(0, (i - 1) * 40),
			Size = UDim2.fromOffset(176, 34),
			BackgroundColor3 = Theme.ink,
			BackgroundTransparency = 0.3,
			TextColor3 = Theme.white,
			FontFace = Theme.body,
			TextSize = 16,
			Text = `DEV: {def.label}`,
			[Fusion.OnEvent("Activated")] = def.onClick,
			[Fusion.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) }) },
		})
	end
	return scope:New("Frame")({
		Name = "DevBar",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 420),
		Size = UDim2.fromOffset(176, #buttons * 40),
		[Fusion.Children] = buttons,
	})
end

local MIN_SCALE = 0.45
local MAX_SCALE = 1.3

function App.mount(): Store.Store
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local scope = Fusion.scoped(Fusion)
	local store = Store.new(scope)

	local camera = workspace.CurrentCamera
	local viewport = scope:Value(camera.ViewportSize)
	table.insert(
		scope,
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			viewport:set(camera.ViewportSize)
		end)
	)
	local uiScale = scope:Computed(function(use)
		local size = use(viewport)
		-- fit the design canvas inside the screen
		local s = math.min(size.Y / Theme.DESIGN_HEIGHT, size.X / Theme.DESIGN_WIDTH)
		return math.clamp(s, MIN_SCALE, MAX_SCALE)
	end)

	scope:New("ScreenGui")({
		Name = "RotShiftUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = playerGui,
		[Fusion.Children] = {
			scope:New("Frame")({
				Name = "Root",
				BackgroundTransparency = 1,
				Size = scope:Computed(function(use)
					local s = use(uiScale)
					return UDim2.fromScale(1 / s, 1 / s)
				end),
				[Fusion.Children] = {
					scope:New("UIScale")({ Scale = uiScale }),
					Hud.CashPills(scope, store),
					Hud.CycleTimer(scope, store),
					Hud.Buttons(scope, store),
					Hud.Toast(scope, store),
					ShopPanel(scope, store),
					FoodPanel(scope, store),
					StoragePanel(scope, store),
					BrainrotCard(scope, store),
					SellConfirm(scope, store),
					if RunService:IsStudio() then DevBar(scope, store) else nil :: any,
				},
			}),
		},
	})

	-- Shop stalls: prompts with an "Opens" attribute open their screen (the hub Food Shop).
	table.insert(
		scope,
		ProximityPromptService.PromptTriggered:Connect(function(prompt)
			if prompt:GetAttribute("Opens") == "Food" then
				store.shopVisible:set(false)
				store.storageVisible:set(false)
				store.foodVisible:set(true)
			end
		end)
	)

	-- Camera zoom cap (approved Q2) is also enforced on the server via Player.CameraMaxZoomDistance.
	player.CameraMaxZoomDistance = Config.Game.CAMERA_MAX_ZOOM
	return store
end

return App
