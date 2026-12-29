--!strict
-- Day/night clock (design doc §2: a 10-minute day, a 4-minute night). The server starts the clock once; everything
-- else derives the phase from elapsed time. Dawn is the moment a night ends.

local Config = require("../Config")
local Types = require("../Types")

export type PhaseInfo = {
	phase: Types.CyclePhase,
	remaining: number, -- seconds left in this phase
	cycle: number, -- 0-based cycle (day) number
	phaseStart: number, -- elapsed time the phase began
}

local Cycle = {}

local DAY, NIGHT = Config.Game.DAY_LENGTH, Config.Game.NIGHT_LENGTH

function Cycle.length(): number
	return DAY + NIGHT
end

function Cycle.at(elapsed: number): PhaseInfo
	local total = DAY + NIGHT
	local t = math.max(0, elapsed)
	local cycle = t // total
	local start = cycle * total
	if t - start < DAY then
		return { phase = "Day", remaining = start + DAY - t, cycle = cycle, phaseStart = start }
	end
	return { phase = "Night", remaining = start + total - t, cycle = cycle, phaseStart = start + DAY }
end

-- Elapsed time at which the given phase next starts (the Studio Day/Night switch jumps there).
function Cycle.nextStart(elapsed: number, phase: Types.CyclePhase): number
	local info = Cycle.at(elapsed)
	local start = info.cycle * Cycle.length() + (if phase == "Night" then DAY else 0)
	return if start > elapsed then start else start + Cycle.length()
end

return Cycle
