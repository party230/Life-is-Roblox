--!strict
-- Resolves character ids to their config rows. Game logic goes through here, never through names.
-- A disabled or removed character resolves to the placeholder, so saves never break.

local Config = require("../Config")

export type SpeciesDef = typeof(Config.Species.list[1])

local Catalog = {}

-- The def to show for an owned brainrot.
function Catalog.resolve(speciesId: string): SpeciesDef
	local def = Config.Species.byId[speciesId]
	if def and not def.disabled then
		return def
	end
	return Config.Species.placeholder
end

function Catalog.isPlaceholder(def: SpeciesDef): boolean
	return def.model == "placeholder"
end

-- "Gold Tung Tung Tung Sahur", "Tralalero Tralala": how messages name one.
function Catalog.fullName(speciesId: string, variant: string): string
	local v = Config.Variants.byId[variant]
	local name = Catalog.resolve(speciesId).displayName
	return if v and v.displayName ~= "" then `{v.displayName} {name}` else name
end

-- Can this character appear on the conveyor?
function Catalog.isSpawnable(def: SpeciesDef): boolean
	return not def.disabled and def.model ~= nil
end

function Catalog.spawnable(): { SpeciesDef }
	local out: { SpeciesDef } = {}
	for _, def in Config.Species.list do
		if Catalog.isSpawnable(def) then
			table.insert(out, def)
		end
	end
	return out
end

return Catalog
