--!strict
-- World CFrames along the conveyor (Logic/Belt has the maths). Used by the map builder, the server's buy prompts and
-- the client that walks the brainrots along it.

local Belt = require("../Logic/Belt")
local Config = require("../Config")

local BeltTrack = {}

BeltTrack.TOP = Config.Layout.HUB_TOP + 1 -- belt surface height

-- On the belt's surface `dist` studs from the portal, facing the way the brainrots walk.
function BeltTrack.cframe(dist: number): CFrame
	local p = Belt.pose(dist)
	local right = Vector3.new(-p.dirZ, 0, p.dirX) -- walking direction x up
	return CFrame.fromMatrix(Vector3.new(p.x, BeltTrack.TOP, p.z), right, Vector3.yAxis)
end

-- Stands a brainrot (World/Brainrot) on the belt.
function BeltTrack.place(model: Model, dist: number)
	local root = model.PrimaryPart
	if root then
		local hover = (model:GetAttribute("Hover") :: number?) or 0
		root.CFrame = BeltTrack.cframe(dist) * CFrame.new(0, hover, 0) * root.PivotOffset:Inverse()
	end
end

return BeltTrack
