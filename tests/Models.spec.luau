--!strict
-- Every character model must satisfy the rig contract (docs/MODEL_CONTRACT.md), so part-built and future
-- mesh-built characters are interchangeable without touching game logic.
local Harness = require("./Harness")
local describe, it, expect = Harness.describe, Harness.it, Harness.expect

local Config = require("../src/shared/Config")
local DarkBolts = require("../src/shared/World/DarkBolts")
local Kit = require("../src/shared/World/Models/Kit")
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

local function lowestPoint(model: Model): number
	local lowest = math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "Root" then
			local half = d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local corner =
							d.CFrame:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
						lowest = math.min(lowest, corner.Y)
					end
				end
			end
		end
	end
	return lowest
end

describe("Character models", function()
	-- every part-built model key in Config must have a builder that satisfies the contract
	for _, def in Config.Species.list do
		local name = def.model
		if not name or string.sub(name, 1, 5) == "mesh:" then
			continue
		end
		it(`{name} satisfies the rig contract and stands on the ground`, function()
			local build = require(`../src/shared/World/Models/Characters/{name}`) :: any
			local model = build() :: Model
			checkContract(model)
			local hover = model:GetAttribute("Hover") :: number
			if hover == 0 then
				expect(math.abs(lowestPoint(model)) < 0.35).to.equal(true)
				local root = model.PrimaryPart :: BasePart
				expect((root.CFrame * root.PivotOffset).Position.Y).to.be.near(0, 1e-4)
			end
		end)
	end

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
