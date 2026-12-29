--!strict
-- Character roster (design doc §3). THE ONLY PLACE character names live: game logic and saves use the stable `id`, so
-- any character can be renamed, re-modelled or swapped by editing its row here. Any character can roll any rarity.
--
-- Fields:
--   id           stable save key; never change it once players own copies (rename displayName instead)
--   displayName  shown on nameplates / UI
--   element      battle type (battles arrive in build step 4)
--   special      name of its special attack (step 4)
--   model        key into shared/World/Models (builder or mesh asset); nil = not built yet (never spawns)
--   disabled     true = removed from the conveyor; owned copies show as a mystery crate
--                (saves are untouched, so re-enabling restores them)

export type ElementId = "Fire" | "Water" | "Nature" | "Electric"

export type SpeciesDef = {
	id: string,
	displayName: string,
	element: ElementId,
	special: string,
	model: string?,
	disabled: boolean,
}

-- Ids listed here are pulled from the game without touching saves.
local DISABLED: { [string]: boolean } = {}

local function S(id: string, displayName: string, element: ElementId, special: string): SpeciesDef
	return {
		id = id,
		displayName = displayName,
		element = element,
		special = special,
		model = id,
		disabled = DISABLED[id] == true,
	}
end

local list: { SpeciesDef } = {
	S("toastronaut", "Toastronaut", "Electric", "Burnt Orbit"),
	S("pickelbo", "Pickelbo", "Water", "Brine Tsunami"),
	S("mushmallow", "Mushmallow", "Nature", "Spore Bomb"),
	S("lampion", "Lampion", "Fire", "Blinding Roar"),
	S("teapotamus", "Teapotamus", "Water", "Boiling Geyser"),
	S("thunderpuff", "Thunderpuff", "Electric", "Static Storm"),
}

local byId: { [string]: SpeciesDef } = {}
for _, def in list do
	byId[def.id] = table.freeze(def)
end

-- Shown for disabled or removed characters: a crate in the brainrot's rarity colour.
local placeholder: SpeciesDef = table.freeze({
	id = "placeholder",
	displayName = "Mystery Brainrot",
	element = "Nature" :: ElementId,
	special = "",
	model = "placeholder",
	disabled = false,
})

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
	placeholder = placeholder,
})
