--!strict
-- Day/night clock: a 10-minute day, then a 4-minute night with stars, flickering lamps and drifting ghosts (D41).
-- Studio only: the DevSetPhase remote (N key) jumps to the next day or night, and the Workspace attribute
-- `CycleTimeScale` (e.g. 20) fast-forwards.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Cycle = require(ReplicatedStorage.Shared.Logic.Cycle)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)

local Ghosts = require(script.Parent.Parent.World.Ghosts)
local DataService = require(script.Parent.DataService)

local CycleService = {
	-- (newPhase, previousPhase)
	phaseChanged = Signal.new() :: Signal.Signal<Types.CyclePhase, Types.CyclePhase?>,
	-- The middle of the night (runaways and stolen brainrots running home leave now, D39)
	midnight = Signal.new() :: Signal.Signal<>,
}

-- Tuned for Future lighting (set in default.project.json) to match the style reference (assets/reference/style.png):
-- saturated and bright by day; at night a purple starry sky while the world stays vivid, not dark.
type Look = {
	clock: number,
	ambient: Color3,
	outdoor: Color3,
	brightness: number,
	exposure: number,
	haze: number,
	atmoColor: Color3,
	decay: Color3,
	density: number,
}
local LIGHTING: { [Types.CyclePhase]: Look } = {
	Day = {
		clock = 14,
		ambient = Color3.fromRGB(110, 110, 120),
		outdoor = Color3.fromRGB(165, 165, 175),
		brightness = 3.2,
		exposure = 0.15,
		haze = 0.4,
		atmoColor = Color3.fromRGB(199, 220, 255),
		decay = Color3.fromRGB(106, 140, 200),
		density = 0.22,
	},
	Night = {
		clock = 0,
		ambient = Color3.fromRGB(105, 100, 150),
		outdoor = Color3.fromRGB(155, 145, 210),
		brightness = 2.4,
		exposure = 0.45,
		haze = 0.8,
		atmoColor = Color3.fromRGB(120, 85, 200),
		decay = Color3.fromRGB(70, 40, 140),
		density = 0.3,
	},
}

local elapsed = 0
local ghosts = Ghosts.build()
local firedMidnight: { [number]: boolean } = {}
local current: Cycle.PhaseInfo = Cycle.at(elapsed)

local function timeScale(): number
	if not RunService:IsStudio() then
		return 1
	end
	local v = workspace:GetAttribute("CycleTimeScale")
	return if type(v) == "number" and v > 0 then v else 1
end

function CycleService.phase(): Types.CyclePhase
	return current.phase
end

-- Studio time scale (Workspace attribute CycleTimeScale); 1 on live servers.
function CycleService.timeScale(): number
	return timeScale()
end

function CycleService.state(): Remotes.CycleState
	return {
		phase = current.phase,
		endsAt = workspace:GetServerTimeNow() + current.remaining / timeScale(),
		cycle = current.cycle,
	}
end

local function applyLook(phase: Types.CyclePhase, instant: boolean)
	ghosts.Parent = if phase == "Night" then workspace else nil
	local look = LIGHTING[phase]
	local info = TweenInfo.new(if instant then 0 else 4, Enum.EasingStyle.Sine)
	TweenService:Create(Lighting, info, {
		ClockTime = look.clock,
		Ambient = look.ambient,
		OutdoorAmbient = look.outdoor,
		Brightness = look.brightness,
		ExposureCompensation = look.exposure,
	}):Play()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		TweenService:Create(atmosphere, info, {
			Haze = look.haze,
			Color = look.atmoColor,
			Decay = look.decay,
			Density = look.density,
		}):Play()
	end
end

function CycleService.init()
	applyLook(current.phase, true)
end

function CycleService.start()
	local lastBroadcast = 0
	Remotes.DevSetPhase:connect(function(_, phase)
		if not RunService:IsStudio() then
			return -- never on live servers
		end
		elapsed = Cycle.nextStart(elapsed, if phase == "Night" then "Night" else "Day")
	end)
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt * timeScale()
		local info = Cycle.at(elapsed)
		local previous = current
		current = info
		-- crossed the middle of the night?
		local g = Config.Game
		local mid = g.DAY_LENGTH + g.NIGHT_LENGTH * Config.Loyalty.RUNAWAY_AT_NIGHT_FRACTION
		local into = elapsed - info.cycle * Cycle.length()
		if info.phase == "Night" and into >= mid and not firedMidnight[info.cycle] then
			firedMidnight[info.cycle] = true
			CycleService.midnight:fire()
		end
		if info.phase ~= previous.phase or info.cycle ~= previous.cycle then
			applyLook(info.phase, false)
			Remotes.CycleState:fireAll(CycleService.state())
			CycleService.phaseChanged:fire(info.phase, previous.phase)
		elseif os.clock() - lastBroadcast > 30 then
			-- periodic resync (cheap) so clients never drift far
			lastBroadcast = os.clock()
			Remotes.CycleState:fireAll(CycleService.state())
		end
	end)
	DataService.sessionReady:connect(function(player)
		Remotes.CycleState:fireClient(player, CycleService.state())
	end)
	workspace:GetAttributeChangedSignal("CycleTimeScale"):Connect(function()
		Remotes.CycleState:fireList(Players:GetPlayers(), CycleService.state())
	end)
end

return CycleService
