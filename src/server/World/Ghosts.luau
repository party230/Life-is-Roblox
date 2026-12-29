--!strict
-- Night mood (D41): 16 friendly ghosts drifting between the hub and the bases. Pure decoration: they can't be touched.
-- Clients make them float (WorldAnimator, by the "Ghost" tag).

local CollectionService = game:GetService("CollectionService")

local Blocks = require(script.Parent.Blocks)

local Ghosts = {}

local COUNT = 16
local WHITE = "#DDE6FF"
local INK = "#1A1030"
local SHEER: Blocks.Opts = { transparency = 0.35, canCollide = false }

local function ghost(parent: Instance, cf: CFrame)
	local m = Instance.new("Model")
	m.Name = "Ghost"
	local body = Blocks.box(m, "Body", Vector3.new(3, 3.4, 2.4), cf, WHITE, SHEER)
	local pieces: { BasePart } = {}
	table.insert(
		pieces,
		Blocks.box(m, "Head", Vector3.new(2.6, 1.2, 2.1), cf * CFrame.new(0, 2.2, 0), WHITE, SHEER)
	)
	for x = -1, 1 do
		table.insert(
			pieces,
			Blocks.box(
				m,
				"Tail",
				Vector3.new(0.8, 1.2 + (x + 1) * 0.3, 2),
				cf * CFrame.new(x, -2.2, 0),
				WHITE,
				SHEER
			)
		)
	end
	for _, side in { -1, 1 } do
		table.insert(
			pieces,
			Blocks.box(m, "Eye", Vector3.new(0.5, 0.8, 0.1), cf * CFrame.new(side * 0.6, 0.7, -1.3), INK, {
				canCollide = false,
			})
		)
	end
	-- welded to the body, so clients only have to move that
	for _, p in pieces do
		p.Anchored = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = body
		weld.Part1 = p
		weld.Parent = p
	end
	body.CanQuery = false
	body.CanTouch = false
	m.PrimaryPart = body
	CollectionService:AddTag(m, "Ghost")
	m.Parent = parent
end

-- Builds the ghosts in their own folder, not in the world yet (CycleService shows it at night).
function Ghosts.build(): Folder
	local folder = Instance.new("Folder")
	folder.Name = "Ghosts"
	for i = 1, COUNT do
		local r = 66 + (i * 37) % 90
		local cf = Blocks.facingHub(r, i * 47, 7 + (i % 4) * 2.5) * CFrame.Angles(0, i, 0)
		ghost(folder, cf)
	end
	return folder
end

return Ghosts
