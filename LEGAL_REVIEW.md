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

Status keys: **Model**: built (part-based). All 50 can appear in the game (D45). **Reference**: provided in `assets/reference/` or
*missing* (built from the commonly known version). **List tier** is only where the name sits in the list:
in the game any character can be any rarity.

| # | Id | Name | List tier | Model | Reference | Review notes | Cleared? |
|---|---|---|---|---|---|---|---|
| 1 | `bobrito_bandito` | Bobrito Bandito | Common | built | *missing* | Carries a violin case instead of the meme's gun. | [ ] |
| 2 | `trulimero_trulichina` | Trulimero Trulichina | Common | built | *missing* |  | [ ] |
| 3 | `frulli_frulla` | Frulli Frulla | Common | built | *missing* |  | [ ] |
| 4 | `talpa_di_ferro` | Talpa Di Ferro | Common | built | *missing* |  | [ ] |
| 5 | `pipi_kiwi` | Pipi Kiwi | Common | built | *missing* |  | [ ] |
| 6 | `pipi_corni` | Pipi Corni | Common | built | *missing* |  | [ ] |
| 7 | `penguino_cocosino` | Penguino Cocosino | Common | built | *missing* |  | [ ] |
| 8 | `salamino_pinguino` | Salamino Pinguino | Common | built | *missing* |  | [ ] |
| 9 | `agarrini_la_palini` | Agarrini La Palini | Common | built | *missing* |  | [ ] |
| 10 | `svinino_bombondino` | Svinino Bombondino | Common | built | *missing* |  | [ ] |
| 11 | `lirili_larila` | Lirili Larila | Uncommon | built | *missing* |  | [ ] |
| 12 | `boneca_ambalabu` | Boneca Ambalabu | Uncommon | built | *missing* |  | [ ] |
| 13 | `burbaloni_luliloli` | Burbaloni Luliloli | Uncommon | built | *missing* |  | [ ] |
| 14 | `orangutini_ananasini` | Orangutini Ananasini | Uncommon | built | *missing* |  | [ ] |
| 15 | `spioniro_golubiro` | Spioniro Golubiro | Uncommon | built | *missing* |  | [ ] |
| 16 | `zibra_zubra_zibralini` | Zibra Zubra Zibralini | Uncommon | built | *missing* |  | [ ] |
| 17 | `bananita_dolphinita` | Bananita Dolphinita | Uncommon | built | *missing* |  | [ ] |
| 18 | `tigroligre_frutonni` | Tigroligre Frutonni | Uncommon | built | *missing* |  | [ ] |
| 19 | `rhino_toasterino` | Rhino Toasterino | Uncommon | built | *missing* |  | [ ] |
| 20 | `brr_brr_patapim` | Brr Brr Patapim | Rare | built | *missing* |  | [ ] |
| 21 | `trippi_troppi` | Trippi Troppi | Rare | built | *missing* |  | [ ] |
| 22 | `chimpanzini_bananini` | Chimpanzini Bananini | Rare | built | *missing* |  | [ ] |
| 23 | `bombombini_gusini` | Bombombini Gusini | Rare | built | *missing* |  | [ ] |
| 24 | `cappuccino_assassino` | Cappuccino Assassino | Rare | built (provisional) | *missing* |  | [ ] |
| 25 | `frigo_camelo` | Frigo Camelo | Rare | built | *missing* |  | [ ] |
| 26 | `glorbo_fruttodrillo` | Glorbo Fruttodrillo | Rare | built | *missing* |  | [ ] |
| 27 | `tric_trac_baraboom` | Tric Trac Baraboom | Rare | built | *missing* |  | [ ] |
| 28 | `cavallo_virtuoso` | Cavallo Virtuoso | Rare | built | *missing* |  | [ ] |
| 29 | `ballerina_cappuccina` | Ballerina Cappuccina | Epic | built | *missing* |  | [ ] |
| 30 | `girafa_celeste` | Girafa Celeste | Epic | built | *missing* |  | [ ] |
| 31 | `cocofanto_elefanto` | Cocofanto Elefanto | Epic | built | *missing* |  | [ ] |
| 32 | `graipuss_medussi` | Graipuss Medussi | Epic | built | *missing* |  | [ ] |
| 33 | `chef_crabracadabra` | Chef Crabracadabra | Epic | built | *missing* |  | [ ] |
| 34 | `elefantino_frigorifero` | Elefantino Frigorifero | Epic | built | *missing* |  | [ ] |
| 35 | `orcalero_orcala` | Orcalero Orcala | Epic | built | *missing* | No brand marks on the shoes. | [ ] |
| 36 | `tigrullini_watermelini` | Tigrullini Watermelini | Epic | built | *missing* |  | [ ] |
| 37 | `bombardiro_crocodilo` | Bombardiro Crocodilo | Legendary | built | *missing* |  | [ ] |
| 38 | `bombardino_gusini` | Bombardino Gusini | Legendary | built | *missing* | Our own take: the wikis treat the name as another spelling of Bombombini Gusini. | [ ] |
| 39 | `tralalita_tralala` | Tralalita Tralala | Legendary | built | *missing* | No brand marks on the shoes. | [ ] |
| 40 | `chicleteira_bicicleteira` | Chicleteira Bicicleteira | Legendary | built | *missing* |  | [ ] |
| 41 | `trenostruzzo_turbo_3000` | Trenostruzzo Turbo 3000 | Legendary | built | *missing* | Has a toilet on its roof, like the meme. | [ ] |
| 42 | `los_orcalitos` | Los Orcalitos | Legendary | built | *missing* | No brand marks on the shoes. | [ ] |
| 43 | `tralalero_tralala` | Tralalero Tralala | Mythic | built | *missing* |  | [ ] |
| 44 | `tung_tung_tung_sahur` | Tung Tung Tung Sahur | Mythic | built | *missing* | Owner flagged an active trademark/copyright dispute. | [ ] |
| 45 | `la_vaca_saturno_saturnita` | La Vaca Saturno Saturnita | Mythic | built | *missing* |  | [ ] |
| 46 | `nuclearo_dinossauro` | Nuclearo Dinossauro | Mythic | built | *missing* | No insignia on the plane. | [ ] |
| 47 | `los_bombinitos` | Los Bombinitos | Mythic | built | *missing* |  | [ ] |
| 48 | `los_tralaleritos` | Los Tralaleritos | Secret | built | *missing* | No brand marks on the shoes. | [ ] |
| 49 | `las_tralaleritas` | Las Tralaleritas | Secret | built | *missing* | No brand marks on the shoes. | [ ] |
| 50 | `la_grande_combinasion` | La Grande Combinasion | Secret | built | *missing* | Contains Tung Tung Tung Sahur's face and bat, so #44's dispute applies here too. Disable both together. | [ ] |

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
