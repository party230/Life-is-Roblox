--!strict
-- A brainrot's 3D preview on a tile in its rarity's light tint (shop cards, storage, selling).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Preview = require(script.Parent.Preview)
local Theme = require(script.Parent.Parent.Theme)

type Scope = Fusion.Scope<typeof(Fusion)>

export type Props = {
	speciesId: string,
	rarity: string,
	variant: string,
	size: Vector2,
	position: UDim2,
	radius: number,
	covered: number?, -- how much of its height a badge covers at the top (0..1)
	stroke: boolean?, -- ink outline (on tiles that aren't already inside a card)
}

local function Portrait(scope: Scope, props: Props): Instance
	return scope:New("Frame")({
		Name = "Portrait",
		BackgroundColor3 = Theme.lighten(
			if Theme.isRainbowRim(props.rarity) then Theme.purple else Theme.rarity(props.rarity),
			0.7
		),
		Position = props.position,
		Size = UDim2.fromOffset(props.size.X, props.size.Y),
		[Fusion.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, props.radius) }),
			if props.stroke then scope:New("UIStroke")({ Color = Theme.ink, Thickness = 4 }) else nil :: any,
			Preview(scope, props.speciesId, props.rarity, props.variant, props.size, props.covered),
		},
	})
end

return Portrait
