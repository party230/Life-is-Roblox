--!strict
-- 3D preview of a brainrot in a ViewportFrame (shop cards, storage, selling).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Framing = require(ReplicatedStorage.Shared.World.Framing)
local Models = require(ReplicatedStorage.Shared.World.Models)
local Variants = require(ReplicatedStorage.Shared.World.Variants)
local Fusion = require(ReplicatedStorage.Packages.Fusion)

type Scope = Fusion.Scope<typeof(Fusion)>

local function Preview(
	scope: Scope,
	speciesId: string,
	rarity: string,
	variant: string,
	size: Vector2,
	covered: number?
): Instance
	local model = Models.build(speciesId, rarity)
	Variants.apply(model, variant)
	model:PivotTo(Framing.TURN)
	local camera = Instance.new("Camera")
	camera.FieldOfView = Framing.FOV
	camera.CFrame = Framing.camera(model, size.X / size.Y, covered)
	table.insert(scope, model)
	table.insert(scope, camera)
	local viewport = scope:New("ViewportFrame")({
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(size.X, size.Y),
		Ambient = Color3.fromRGB(200, 200, 200),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-1, -2, 1),
		CurrentCamera = camera,
	})
	model.Parent = viewport
	camera.Parent = viewport
	return viewport
end

return Preview
