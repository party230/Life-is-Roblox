--!strict
-- Where the camera of a brainrot's card picture goes: close enough to fill the card, far enough that nothing is cut
-- off, whatever its shape (a plane, a tall giraffe, a group of three).

local Framing = {}

Framing.FOV = 30 -- vertical, in degrees
Framing.TURN = CFrame.Angles(0, math.rad(-24), 0) -- how the model stands: facing the camera, a bit from the side

local TILT = math.rad(-3) -- looking down a little
-- How much of the card the brainrot may take, measured from its middle (1 = the edge)
local FILL_X = 0.92
local FILL_Y = 0.76
local FILL_BOTTOM = 0.88 -- when something covers the top

-- `aspect` = the card's width / height, `covered` = the part of its height at the top that a badge covers (0..1).
-- The model must already stand where it will be shown (see TURN).
function Framing.camera(model: Model, aspect: number, covered: number?): CFrame
	local top = if covered then 1 - 2 * covered else FILL_Y
	local bottom = if covered then FILL_BOTTOM else FILL_Y
	local fillY = (top + bottom) / 2
	local look = CFrame.Angles(0, math.pi, 0) * CFrame.Angles(TILT, 0, 0) -- from -Z towards the model
	local right, up, back = look.RightVector, look.UpVector, -look.LookVector
	local tan = math.tan(math.rad(Framing.FOV / 2))

	-- each visible part's middle and reach along the camera's axes
	local boxes: { { at: Vector3, reach: Vector3 } } = {}
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), -Vector3.new(math.huge, math.huge, math.huge)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 0.99 then
			local cf, half = part.CFrame, part.Size / 2
			local x, y, z = cf.RightVector * half.X, cf.UpVector * half.Y, cf.LookVector * half.Z
			local round = part:IsA("Part") and part.Shape == Enum.PartType.Ball
				or part:FindFirstChildOfClass("SpecialMesh") ~= nil
			local function reach(axis: Vector3): number
				local a, b, c = math.abs(x:Dot(axis)), math.abs(y:Dot(axis)), math.abs(z:Dot(axis))
				return if round then math.sqrt(a * a + b * b + c * c) else a + b + c
			end
			local at = Vector3.new(cf.Position:Dot(right), cf.Position:Dot(up), cf.Position:Dot(back))
			local r = Vector3.new(reach(right), reach(up), reach(back))
			table.insert(boxes, { at = at, reach = r })
			lo, hi = lo:Min(at - r), hi:Max(at + r)
		end
	end
	if #boxes == 0 then
		return look + back * 10
	end

	local midX, midY, distance = (lo.X + hi.X) / 2, (lo.Y + hi.Y) / 2, 0
	for _, b in boxes do
		local x = (math.abs(b.at.X - midX) + b.reach.X) / (tan * aspect * FILL_X)
		local y = (math.abs(b.at.Y - midY) + b.reach.Y) / (tan * fillY)
		distance = math.max(distance, math.max(x, y) + b.at.Z)
	end
	midY += (bottom - top) / 2 * tan * distance -- a covered top moves the brainrot down
	return look + right * midX + up * midY + back * distance
end

return table.freeze(Framing)
