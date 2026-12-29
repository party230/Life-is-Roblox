# Legal review: character roster

Every character in the game, for review **before publishing** (Phase 10 checklist). This is a tracking
sheet, not legal advice: have someone qualified review it.

Context: the roster is based on popular "Italian brainrot" internet meme characters, chosen by the project
owner (DECISIONS D21 and D43, an override of SPEC §2's original-designs rule). The owner flagged that some are under
active trademark/copyright disputes, **Tung Tung Tung Sahur** especially. Rails in the code:

- Names and models live only in `src/shared/Config/Species.luau`. Logic and saves use stable ids, so any
  character can be renamed or re-modelled in one place.
- Listing an id in `DISABLED` in that file takes a character off the conveyor. Owned copies show as a mystery
  crate in their rarity's colour and keep earning. Saves are untouched, so re-enabling restores them.
- Models carry no real-world brand marks (e.g. no shoe logo on Tralalero Tralala, no national insignia on
  Bombardiro Crocodilo).

Status keys: **Model**: built (part-based) / built, waiting for the owner (never spawns until switched on in Config). **Reference**: provided in `assets/reference/` or
*missing* (built from the commonly known version). **List tier** is only where the name sits in the list:
in the game any character can be any rarity.

| # | Id | Name | List tier | Model | Reference | Review notes | Cleared? |
|---|---|---|---|---|---|---|---|
| 1 | `bobrito_bandito` | Bobrito Bandito | Common | built, waiting for the owner | *missing* | Carries a violin case instead of the meme's gun. | [ ] |
| 2 | `trulimero_trulichina` | Trulimero Trulichina | Common | built, waiting for the owner | *missing* |  | [ ] |
| 3 | `frulli_frulla` | Frulli Frulla | Common | built, waiting for the owner | *missing* |  | [ ] |
| 4 | `talpa_di_ferro` | Talpa Di Ferro | Common | built, waiting for the owner | *missing* |  | [ ] |
| 5 | `pipi_kiwi` | Pipi Kiwi | Common | built, waiting for the owner | *missing* |  | [ ] |
| 6 | `pipi_corni` | Pipi Corni | Common | built, waiting for the owner | *missing* |  | [ ] |
| 7 | `penguino_cocosino` | Penguino Cocosino | Common | built, waiting for the owner | *missing* |  | [ ] |
| 8 | `salamino_pinguino` | Salamino Pinguino | Common | built, waiting for the owner | *missing* |  | [ ] |
| 9 | `agarrini_la_palini` | Agarrini La Palini | Common | built, waiting for the owner | *missing* |  | [ ] |
| 10 | `svinino_bombondino` | Svinino Bombondino | Common | built, waiting for the owner | *missing* |  | [ ] |
| 11 | `lirili_larila` | Lirili Larila | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 12 | `boneca_ambalabu` | Boneca Ambalabu | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 13 | `burbaloni_luliloli` | Burbaloni Luliloli | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 14 | `orangutini_ananasini` | Orangutini Ananasini | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 15 | `spioniro_golubiro` | Spioniro Golubiro | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 16 | `zibra_zubra_zibralini` | Zibra Zubra Zibralini | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 17 | `bananita_dolphinita` | Bananita Dolphinita | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 18 | `tigroligre_frutonni` | Tigroligre Frutonni | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 19 | `rhino_toasterino` | Rhino Toasterino | Uncommon | built, waiting for the owner | *missing* |  | [ ] |
| 20 | `brr_brr_patapim` | Brr Brr Patapim | Rare | built | *missing* |  | [ ] |
| 21 | `trippi_troppi` | Trippi Troppi | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 22 | `chimpanzini_bananini` | Chimpanzini Bananini | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 23 | `bombombini_gusini` | Bombombini Gusini | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 24 | `cappuccino_assassino` | Cappuccino Assassino | Rare | built (provisional) | *missing* |  | [ ] |
| 25 | `frigo_camelo` | Frigo Camelo | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 26 | `glorbo_fruttodrillo` | Glorbo Fruttodrillo | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 27 | `tric_trac_baraboom` | Tric Trac Baraboom | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 28 | `cavallo_virtuoso` | Cavallo Virtuoso | Rare | built, waiting for the owner | *missing* |  | [ ] |
| 29 | `ballerina_cappuccina` | Ballerina Cappuccina | Epic | built | *missing* |  | [ ] |
| 30 | `girafa_celeste` | Girafa Celeste | Epic | built, waiting for the owner | *missing* |  | [ ] |
| 31 | `cocofanto_elefanto` | Cocofanto Elefanto | Epic | built, waiting for the owner | *missing* |  | [ ] |
| 32 | `graipuss_medussi` | Graipuss Medussi | Epic | built, waiting for the owner | *missing* |  | [ ] |
| 33 | `chef_crabracadabra` | Chef Crabracadabra | Epic | built, waiting for the owner | *missing* |  | [ ] |
| 34 | `elefantino_frigorifero` | Elefantino Frigorifero | Epic | built, waiting for the owner | *missing* |  | [ ] |
| 35 | `orcalero_orcala` | Orcalero Orcala | Epic | built, waiting for the owner | *missing* | No brand marks on the shoes. | [ ] |
| 36 | `tigrullini_watermelini` | Tigrullini Watermelini | Epic | built, waiting for the owner | *missing* |  | [ ] |
| 37 | `bombardiro_crocodilo` | Bombardiro Crocodilo | Legendary | built | *missing* |  | [ ] |
| 38 | `bombardino_gusini` | Bombardino Gusini | Legendary | built, waiting for the owner | *missing* | Our own take: the wikis treat the name as another spelling of Bombombini Gusini. | [ ] |
| 39 | `tralalita_tralala` | Tralalita Tralala | Legendary | built, waiting for the owner | *missing* | No brand marks on the shoes. | [ ] |
| 40 | `chicleteira_bicicleteira` | Chicleteira Bicicleteira | Legendary | built, waiting for the owner | *missing* |  | [ ] |
| 41 | `trenostruzzo_turbo_3000` | Trenostruzzo Turbo 3000 | Legendary | built, waiting for the owner | *missing* | Has a toilet on its roof, like the meme. | [ ] |
| 42 | `los_orcalitos` | Los Orcalitos | Legendary | built, waiting for the owner | *missing* | No brand marks on the shoes. | [ ] |
| 43 | `tralalero_tralala` | Tralalero Tralala | Mythic | built | *missing* |  | [ ] |
| 44 | `tung_tung_tung_sahur` | Tung Tung Tung Sahur | Mythic | built | *missing* | Owner flagged an active trademark/copyright dispute. | [ ] |
| 45 | `la_vaca_saturno_saturnita` | La Vaca Saturno Saturnita | Mythic | built, waiting for the owner | *missing* |  | [ ] |
| 46 | `nuclearo_dinossauro` | Nuclearo Dinossauro | Mythic | built, waiting for the owner | *missing* | No insignia on the plane. | [ ] |
| 47 | `los_bombinitos` | Los Bombinitos | Mythic | built, waiting for the owner | *missing* |  | [ ] |
| 48 | `los_tralaleritos` | Los Tralaleritos | Secret | built, waiting for the owner | *missing* | No brand marks on the shoes. | [ ] |
| 49 | `las_tralaleritas` | Las Tralaleritas | Secret | built, waiting for the owner | *missing* | No brand marks on the shoes. | [ ] |
| 50 | `la_grande_combinasion` | La Grande Combinasion | Secret | built, waiting for the owner | *missing* | Contains Tung Tung Tung Sahur's face and bat, so #44's dispute applies here too. Disable both together. | [ ] |

## Built without a reference image

These were modelled from the commonly known meme versions. The owner sent reference images as remote
links, but they couldn't be downloaded here, so they're still missing from `assets/reference/`:

- Tralalero Tralala, Tung Tung Tung Sahur, Bombardiro Crocodilo, Ballerina Cappuccina, Brr Brr Patapim,
  Cappuccino Assassino

The other 44 were modelled from written descriptions of the meme versions found by web search, not from any picture.

## Reference images

The reference images are third-party fan art and stills taken from the web. They stay in the repo **only as
modelling references** and never ship in the game. Before publishing, check that nothing in a model copies
a specific artist's work closely enough to need permission.
