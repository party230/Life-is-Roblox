--!strict
-- World movement each client draws for itself (D41):
--  * walks the brainrots on the conveyor smoothly, from where and when they stepped on (Logic/Belt); the server only
--    sends rough positions
--  * at night: makes the ghosts float about and some of the lamps flicker

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Belt = require(ReplicatedStorage.Shared.Logic.Belt)
local BeltTrack = require(ReplicatedStorage.Shared.World.BeltTrack)

local WorldAnimator = {}

local FLICKER_EVERY = 3 -- one lamp in this many flickers

local function walkBelt()
	local now = workspace:GetServerTimeNow()
	for _, model in CollectionService:GetTagged("Brainrot") do
		local startDist = model:GetAttribute("BeltDist")
		local startAt = model:GetAttribute("BeltAt")
		if type(startDist) == "number" and type(startAt) == "number" and model:IsDescendantOf(workspace) then
			BeltTrack.place(model :: Model, Belt.walked(startDist, now - startAt))
		end
	end
end

local homes: { [Instance]: CFrame } = {}
local function floatGhosts()
	local t = os.clock()
	for i, ghost in CollectionService:GetTagged("Ghost") do
		local body = (ghost :: Model).PrimaryPart
		if body then
			local home = homes[ghost] or body.CFrame
			homes[ghost] = home
			local k = t * 0.35 + i
			body.CFrame = home
				* CFrame.new(math.sin(k) * 6, math.sin(k * 2.3) * 1.2, math.cos(k * 0.7) * 6)
				* CFrame.Angles(0, math.sin(k * 0.5) * 1.2, 0)
		end
	end
end

local function flickerLamps(night: boolean)
	local t = os.clock()
	for i, head in CollectionService:GetTagged("FlickerLamp") do
		if i % FLICKER_EVERY == 0 then
			local on = not night or math.noise(t * 2.5, i * 7.3) > -0.25
			local light = head:FindFirstChildOfClass("PointLight")
			if light and light.Enabled ~= on then
				light.Enabled = on;
				(head :: BasePart).Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end
	end
end

function WorldAnimator.init() end

function WorldAnimator.start()
	RunService.RenderStepped:Connect(function()
		walkBelt()
		floatGhosts()
	end)
	while true do
		task.wait(0.1)
		flickerLamps(Lighting.ClockTime < 6 or Lighting.ClockTime > 18)
	end
end

return WorldAnimator
