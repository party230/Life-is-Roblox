--!strict
-- Mutations (design doc §3; "variant" in code and saves). Any character can roll one, at any rarity. The base design
-- never changes: a mutation only recolours it and adds effects. Visual parameters are read by shared/World/Variants.

export type VariantId = "Normal" | "Gold" | "Rainbow" | "Dark"

export type VariantDef = {
	id: VariantId,
	displayName: string, -- shown above the name on nameplates ("" = hidden)
	weight: number, -- conveyor odds in percent
	incomeMult: number,
	priceMult: number, -- a mutated one costs more by the same factor, so it pays back as fast
	nameColor: string, -- nameplate colour for the mutation line
}

local list: { VariantDef } = {
	{ id = "Normal", displayName = "", weight = 93.7, incomeMult = 1, priceMult = 1, nameColor = "#FFFFFF" },
	{ id = "Gold", displayName = "Gold", weight = 5, incomeMult = 2, priceMult = 2, nameColor = "#FFD23F" },
	{
		id = "Rainbow",
		displayName = "Rainbow",
		weight = 1,
		incomeMult = 4,
		priceMult = 4,
		nameColor = "#FF8FE5",
	},
	{ id = "Dark", displayName = "Dark", weight = 0.3, incomeMult = 6, priceMult = 6, nameColor = "#FF3B3B" },
}

local byId: { [string]: VariantDef } = {}
for _, def in list do
	byId[def.id] = table.freeze(def)
end

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
	-- Gold: light, mid and dark shades by the original part's brightness; see-through parts get a pale gold tint.
	GOLD_SHADES = table.freeze({ "#C97A05", "#F2A50C", "#FFCB2B" }),
	GOLD_GLASS = "#FFE9A8",
	GOLD_SPARKLE = "#FFF6C8",
	GOLD_REFLECTANCE = 0.25,
	-- Rainbow: parts are split top-to-bottom into these bands, which scroll upward in game.
	RAINBOW_BANDS = table.freeze({
		"#FF3B3B",
		"#FF9A1F",
		"#FFE23D",
		"#3EE05A",
		"#2FA8FF",
		"#8B5CFF",
		"#FF5CD6",
	}),
	RAINBOW_CYCLE_SECONDS = 2.8, -- one full trip of a colour through all bands
	-- Dark: black body, glowing red eyes, red lightning crackling around it.
	DARK_PALETTE = table.freeze({ "#050507", "#0E0E12", "#18181E" }),
	DARK_EYE_COLOR = "#FF1E1E",
	DARK_PUPIL_COLOR = "#FFC4C4",
	DARK_BOLT_COLOR = "#FF2A2A",
	DARK_BOLTS = 3, -- bolts visible at once
	DARK_BOLT_INTERVAL = table.freeze({ 0.08, 0.22 }), -- seconds between re-strikes (random in range)
})
