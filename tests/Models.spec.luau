--!strict
-- Every character model must satisfy the rig contract (docs/MODEL_CONTRACT.md), so part-built and future
-- mesh-built characters are interchangeable without touching game logic.
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Config = require("../src/shared/Config")
local DarkBolts = require("../src/shared/World/DarkBolts")
local Kit = require("../src/shared/World/Models/Kit")
local Framing = require("../src/shared/World/Framing")
local VariantLook = require("../src/shared/World/VariantLook")

local ROLES = { skin = true, eye = true, pupil = true, detail = true, glow = true }

local function checkContract(model: Model)
	local root = model.PrimaryPart :: BasePart
	expect(root).to.be.ok()
	expect(root.Name).to.equal("Root")
	expect(root.Anchored).to.equal(true)
	expect(root.Transparency).to.equal(1)
	for _, name in { "Nameplate", "Vfx", "TrailA", "TrailB" } do
		expect(root:FindFirstChild(name)).to.be.ok()
	end
	-- PivotTo(ground) must stand the model on the ground: the Root's pivot is at the feet
	local pivot = root.CFrame * root.PivotOffset
	expect(pivot.Position.Y).to.be.near(root.CFrame.Position.Y - root.Size.Y / 2, 1e-4)
	local anim = root:FindFirstChild("Anim") :: Motor6D
	expect(anim).to.be.ok()
	expect(anim.Part0).to.equal(root)
	local body = anim.Part1 :: BasePart
	expect(body).to.be.ok()
	local eyes, pupils = 0, 0
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d ~= root then
			expect(d.Anchored).to.equal(false)
			expect(d.CanCollide).to.equal(false)
			local role = d:GetAttribute("Role") :: string
			expect(ROLES[role]).to.equal(true)
			expect(d:GetAttribute("BaseColor")).to.be.ok()
			if role == "eye" then
				eyes += 1
			elseif role == "pupil" then
				pupils += 1
			end
			if d ~= body then
				-- joined to the rig by a weld or a spinner motor
				local joined = d:FindFirstChildOfClass("WeldConstraint") or d:FindFirstChild("Spinner")
				expect(joined).to.be.ok()
			end
		end
	end
	-- the Dark mutation needs eyes to turn red
	expect(eyes >= 2).to.equal(true)
	expect(pupils >= 2).to.equal(true)
end

-- Smallest and largest corner of everything visible.
local function bounds(model: Model): (Vector3, Vector3)
	local lo, hi = Vector3.new(math.huge, math.huge, math.huge), -Vector3.new(math.huge, math.huge, math.huge)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Root" then
			local half = d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local corner =
							d.CFrame:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
						lo, hi = lo:Min(corner), hi:Max(corner)
					end
				end
			end
		end
	end
	return lo, hi
end

-- Room there is: the belt is 10 wide with BUY HERE posts at 5.7 from its middle, pedestals stand 12 apart, and the
-- belt leaves BELT_GAP between brainrots.
local MAX_HALF_WIDTH = 5.4
local MAX_LENGTH = 11.4
local MAX_HEIGHT = 8
local MAX_PARTS = 130

describe("Character models", function()
	-- Every brainrot on the list, because any of them can come out of the portal.
	for _, def in Config.Species.list do
		if def.model and string.sub(def.model, 1, 5) == "mesh:" then
			continue
		end
		it(`{def.id} satisfies the rig contract, stands on the ground and fits`, function()
			local build = require(`../src/shared/World/Models/Characters/{def.id}`) :: any
			local model = build() :: Model
			checkContract(model)
			expect(model.Name).to.equal(def.displayName)
			local lo, hi = bounds(model)
			local hover = model:GetAttribute("Hover") :: number
			if hover == 0 then
				expect(math.abs(lo.Y) < 0.35).to.equal(true)
			else
				expect(lo.Y > 0).to.equal(true)
			end
			local root = model.PrimaryPart :: BasePart
			expect((root.CFrame * root.PivotOffset).Position.Y).to.be.near(0, 1e-4)
			expect(math.max(-lo.X, hi.X) <= MAX_HALF_WIDTH).to.equal(true)
			expect(hi.Z - lo.Z <= MAX_LENGTH).to.equal(true)
			expect(hi.Y - lo.Y <= MAX_HEIGHT).to.equal(true)
			local parts = 0
			for _, d in model:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
				end
			end
			expect(parts <= MAX_PARTS).to.equal(true)
		end)
	end

	it("every brainrot faces you in its card picture, not cut off and not tiny", function()
		local tan = math.tan(math.rad(Framing.FOV / 2))
		for _, def in Config.Species.list do
			local model = (require(`../src/shared/World/Models/Characters/{def.id}`) :: any)() :: Model
			local root = model.PrimaryPart :: BasePart
			local move = Framing.TURN * (root.CFrame * root.PivotOffset):Inverse()
			for _, d in model:GetDescendants() do
				if d:IsA("BasePart") then
					d.CFrame = move * d.CFrame
				end
			end
			local eye, body = nil :: BasePart?, model:FindFirstChild("Body") :: BasePart
			for _, d in model:GetDescendants() do
				if d:IsA("BasePart") and d:GetAttribute("Role") == "eye" then
					eye = eye or d
				end
			end
			-- the shop card (its badge covers the top quarter), the storage card and the square in the sell question
			for _, card in { { 162 / 132, 0.25 }, { 126 / 78, 0 }, { 1, 0 } } do
				local aspect, covered = card[1], card[2]
				local camera = Framing.camera(model, aspect, if covered > 0 then covered else nil)
				local x, y, top = 0, 0, -1
				-- the camera looks along -Z, so what is nearer to it has the larger Z
				local eyeAt = camera:PointToObjectSpace((eye :: BasePart).CFrame.Position)
				expect(eyeAt.Z > camera:PointToObjectSpace(body.CFrame.Position).Z).to.equal(true)
				for _, d in model:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 0.99 then
						local at = camera:PointToObjectSpace(d.CFrame.Position)
						expect(at.Z < -1).to.equal(true)
						x = math.max(x, math.abs(at.X / at.Z) / (tan * aspect))
						y = math.max(y, math.abs(at.Y / at.Z) / tan)
						top = math.max(top, at.Y / -at.Z / tan)
					end
				end
				expect(x < 0.95 and y < 0.95).to.equal(true) -- in the picture
				expect(top < 1 - 2 * covered).to.equal(true) -- and clear of the badge
				expect(x > 0.55 or y > 0.45).to.equal(true) -- and filling it (these are the parts' middles)
			end
		end
	end)

	it("Kit.within scales and moves what is built inside it, and nests", function()
		local k = Kit.new("Within", 4)
		k:box("Before", Vector3.new(1, 1, 1), Vector3.zero, "#FFFFFF")
		local small: BasePart, after: BasePart
		k:within(CFrame.new(10, 0, 0) * CFrame.Angles(0, math.rad(90), 0), 0.5, function()
			k:within(CFrame.new(0, 2, 0), 0.5, function()
				small = k:box("Small", Vector3.new(4, 4, 8), Vector3.new(0, 0, -4), "#FFFFFF")
			end)
		end)
		after = k:box("After", Vector3.new(1, 1, 1), Vector3.new(0, 3, 0), "#FFFFFF")
		expect(small.Size).to.equal(Vector3.new(1, 1, 2))
		-- front (-Z) turned 90 degrees about Y points to -X
		expect((small.CFrame.Position - Vector3.new(9, 1, 0)).Magnitude < 1e-3).to.equal(true)
		expect((after.CFrame.Position - Vector3.new(0, 3, 0)).Magnitude < 1e-3).to.equal(true)
	end)

	it("Kit.adopt turns a plain (mesh-style) model into the same rig", function()
		local model = Instance.new("Model")
		model.Name = "MeshThing"
		local body = Instance.new("Part")
		body.Name = "BodyMesh"
		body.Size = Vector3.new(3, 4, 2)
		body.CFrame = CFrame.new(10, 2, 5)
		body.Anchored = true
		body.Parent = model
		for side = -1, 1, 2 do
			local eye = Instance.new("Part")
			eye.Name = "EyeL"
			eye.Size = Vector3.new(0.5, 0.5, 0.5)
			eye.CFrame = CFrame.new(10 + side * 0.6, 3, 4)
			eye.Parent = model
			local pupil = Instance.new("Part")
			pupil.Name = "PupilL"
			pupil.Size = Vector3.new(0.2, 0.2, 0.2)
			pupil.CFrame = CFrame.new(10 + side * 0.6, 3, 3.8)
			pupil.Parent = model
		end
		Kit.adopt(model)
		checkContract(model)
		local root = model.PrimaryPart :: BasePart
		expect((root.CFrame * root.PivotOffset).Position.Y).to.be.near(0, 1e-4) -- feet at the lowest point
		expect(root.CFrame.Position.X).to.be.near(10, 1e-4)
	end)
end)

describe("Mutation looks (D36, D41)", function()
	local build = require("../src/shared/World/Models/Characters/brr_brr_patapim") :: any

	it("Rainbow splits the body into every band, top band first", function()
		local model = build() :: Model
		VariantLook.apply(model, "Rainbow")
		local seen: { [number]: boolean } = {}
		local topY, topBand = -math.huge, -1
		for _, d in model:GetDescendants() do
			local band = d:GetAttribute("RainbowBand") :: number?
			if d:IsA("BasePart") and band then
				seen[band] = true
				if d.CFrame.Position.Y > topY then
					topY, topBand = d.CFrame.Position.Y, band
				end
				local role = d:GetAttribute("Role")
				expect(role ~= "eye" and role ~= "pupil").to.equal(true)
			end
		end
		for b = 0, #Config.Variants.RAINBOW_BANDS - 1 do
			expect(seen[b]).to.equal(true)
		end
		expect(topBand).to.equal(0)
	end)

	it("Rainbow colours scroll upward through the bands", function()
		local bands = Config.Variants.RAINBOW_BANDS
		-- the colour on band 1 now is on band 0 one step later
		expect(VariantLook.rainbowColor(0, 1)).to.equal(VariantLook.rainbowColor(1, 0))
		expect(VariantLook.rainbowColor(#bands - 1, 1)).to.equal(Color3.fromHex(bands[1]))
	end)

	it("Gold turns the body gold and leaves the face alone", function()
		local model = build() :: Model
		local before: { [BasePart]: Color3 } = {}
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				before[d] = d.Color
			end
		end
		VariantLook.apply(model, "Gold")
		local shades: { [string]: boolean } = {}
		for _, hex in Config.Variants.GOLD_SHADES do
			shades[Color3.fromHex(hex):ToHex()] = true
		end
		local golden = 0
		for d, colour in before do
			local role = d:GetAttribute("Role")
			if role == "eye" or role == "pupil" then
				expect(d.Color).to.equal(colour)
			elseif shades[d.Color:ToHex()] then
				golden += 1
			end
		end
		expect(golden > 10).to.equal(true)
	end)

	it("Dark is black with glowing red eyes", function()
		local model = build() :: Model
		VariantLook.apply(model, "Dark")
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "Root" then
				local role = d:GetAttribute("Role")
				if role == "eye" then
					expect(d.Material).to.equal(Enum.Material.Neon)
					expect(d.Color).to.equal(Color3.fromHex(Config.Variants.DARK_EYE_COLOR))
				elseif role ~= "pupil" then
					local c = d.Color
					expect(c.R + c.G + c.B < 0.35).to.equal(true) -- darkest DARK_PALETTE shades
				end
			end
		end
	end)

	it("Dark lightning stays close around the model", function()
		local seed = 1
		local function rng(): number
			seed = (seed * 48271) % 2147483647
			return seed / 2147483647
		end
		local size = Vector3.new(3, 6, 3)
		local segs = DarkBolts.strike(rng, size, Config.Variants.DARK_BOLTS)
		expect(#segs > 0).to.equal(true)
		expect(#segs <= DarkBolts.maxSegments(Config.Variants.DARK_BOLTS)).to.equal(true)
		for _, s in segs do
			expect(s.length > 0).to.equal(true)
			local p = s.cframe.Position
			expect(math.abs(p.X) < size.X * 2.5 and math.abs(p.Y) < size.Y * 1.5).to.equal(true)
		end
	end)
end)

return nil
