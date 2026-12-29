--!strict
-- Character roster: the owner's 50 (D21, D43). THE ONLY PLACE character names live: game logic and saves use the stable
-- `id`, so any character can be renamed, re-modelled or swapped by editing its row here (LEGAL_REVIEW.md). Any
-- character can roll any rarity (design doc §3); the headings below are the tiers the list was first written in.
--
-- Fields:
--   id           stable save key; never change it once players own copies (rename displayName instead)
--   displayName  shown on nameplates / UI
--   model        key into shared/World/Models (builder or mesh asset); nil = not switched on yet (never spawns)
--   disabled     true = removed from the conveyor; owned copies show as a mystery crate
--                (saves are untouched, so re-enabling restores them)

export type SpeciesDef = {
	id: string,
	displayName: string,
	model: string?,
	disabled: boolean,
}

-- Ids disabled for legal or quality reasons: put an id here to pull it from the game without touching saves.
local DISABLED: { [string]: boolean } = {}

-- `built` = its model is approved, so it can come out of the portal. The 44 without it have a builder too, waiting for
-- the owner's OK (D44).
local function S(id: string, displayName: string, built: boolean?): SpeciesDef
	return {
		id = id,
		displayName = displayName,
		model = if built then id else nil,
		disabled = DISABLED[id] == true,
	}
end

local list: { SpeciesDef } = {
	-- Common
	S("bobrito_bandito", "Bobrito Bandito"),
	S("trulimero_trulichina", "Trulimero Trulichina"),
	S("frulli_frulla", "Frulli Frulla"),
	S("talpa_di_ferro", "Talpa Di Ferro"),
	S("pipi_kiwi", "Pipi Kiwi"),
	S("pipi_corni", "Pipi Corni"),
	S("penguino_cocosino", "Penguino Cocosino"),
	S("salamino_pinguino", "Salamino Pinguino"),
	S("agarrini_la_palini", "Agarrini La Palini"),
	S("svinino_bombondino", "Svinino Bombondino"),
	-- Uncommon
	S("lirili_larila", "Lirili Larila"),
	S("boneca_ambalabu", "Boneca Ambalabu"),
	S("burbaloni_luliloli", "Burbaloni Luliloli"),
	S("orangutini_ananasini", "Orangutini Ananasini"),
	S("spioniro_golubiro", "Spioniro Golubiro"),
	S("zibra_zubra_zibralini", "Zibra Zubra Zibralini"),
	S("bananita_dolphinita", "Bananita Dolphinita"),
	S("tigroligre_frutonni", "Tigroligre Frutonni"),
	S("rhino_toasterino", "Rhino Toasterino"),
	-- Rare
	S("brr_brr_patapim", "Brr Brr Patapim", true),
	S("trippi_troppi", "Trippi Troppi"),
	S("chimpanzini_bananini", "Chimpanzini Bananini"),
	S("bombombini_gusini", "Bombombini Gusini"),
	S("cappuccino_assassino", "Cappuccino Assassino", true),
	S("frigo_camelo", "Frigo Camelo"),
	S("glorbo_fruttodrillo", "Glorbo Fruttodrillo"),
	S("tric_trac_baraboom", "Tric Trac Baraboom"),
	S("cavallo_virtuoso", "Cavallo Virtuoso"),
	-- Epic
	S("ballerina_cappuccina", "Ballerina Cappuccina", true),
	S("girafa_celeste", "Girafa Celeste"),
	S("cocofanto_elefanto", "Cocofanto Elefanto"),
	S("graipuss_medussi", "Graipuss Medussi"),
	S("chef_crabracadabra", "Chef Crabracadabra"),
	S("elefantino_frigorifero", "Elefantino Frigorifero"),
	S("orcalero_orcala", "Orcalero Orcala"),
	S("tigrullini_watermelini", "Tigrullini Watermelini"),
	-- Legendary
	S("bombardiro_crocodilo", "Bombardiro Crocodilo", true),
	S("bombardino_gusini", "Bombardino Gusini"),
	S("tralalita_tralala", "Tralalita Tralala"),
	S("chicleteira_bicicleteira", "Chicleteira Bicicleteira"),
	S("trenostruzzo_turbo_3000", "Trenostruzzo Turbo 3000"),
	S("los_orcalitos", "Los Orcalitos"),
	-- Mythic
	S("tralalero_tralala", "Tralalero Tralala", true),
	S("tung_tung_tung_sahur", "Tung Tung Tung Sahur", true),
	S("la_vaca_saturno_saturnita", "La Vaca Saturno Saturnita"),
	S("nuclearo_dinossauro", "Nuclearo Dinossauro"),
	S("los_bombinitos", "Los Bombinitos"),
	-- Secret
	S("los_tralaleritos", "Los Tralaleritos"),
	S("las_tralaleritas", "Las Tralaleritas"),
	S("la_grande_combinasion", "La Grande Combinasion"),
}

local byId: { [string]: SpeciesDef } = {}
for _, def in list do
	byId[def.id] = table.freeze(def)
end

-- Shown for disabled or removed characters: a crate in the brainrot's rarity colour.
local placeholder: SpeciesDef = table.freeze({
	id = "placeholder",
	displayName = "Mystery Brainrot",
	model = "placeholder",
	disabled = false,
})

return table.freeze({
	list = table.freeze(list),
	byId = table.freeze(byId),
	placeholder = placeholder,
})
