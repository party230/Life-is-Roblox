# Legal review: character roster

Every character in the game, for review **before publishing** (Phase 10 checklist). This is a tracking sheet, not legal
advice: have someone qualified review it.

The roster is six characters designed for this game (D40, D41). They replace the internet meme characters used before,
which belonged to other people; none of those names or models are left in the game.

- Names and models live only in `src/shared/Config/Species.luau` and `src/shared/World/Models/Characters/`. Logic and
  saves use stable ids, so any character can be renamed or re-modelled in one place.
- Adding an id to `DISABLED` in `Config/Species.luau` takes a character off the conveyor. Owned copies show as a
  mystery crate and keep earning. Saves are untouched, so enabling it again restores them.

| Id | Name | What it is | Type | Special | Name searched? | Cleared? |
|---|---|---|---|---|---|---|
| `toastronaut` | Toastronaut | A slice of toast in a space suit | Electric | Burnt Orbit | [ ] | [ ] |
| `pickelbo` | Pickelbo | A boxing pickle in its jar | Water | Brine Tsunami | [ ] | [ ] |
| `mushmallow` | Mushmallow | A marshmallow with a mushroom cap | Nature | Spore Bomb | [ ] | [ ] |
| `lampion` | Lampion | A lion made from a paper lantern | Fire | Blinding Roar | [ ] | [ ] |
| `teapotamus` | Teapotamus | A hippo that is a teapot | Water | Boiling Geyser | [ ] | [ ] |
| `thunderpuff` | Thunderpuff | An angry storm cloud | Electric | Static Storm | [ ] | [ ] |

Nobody has searched for these names yet. "Toastronaut" and "Teapotamus" are obvious puns, so other people have probably
used them for something: check those two first.

`assets/reference/style.png` is a style reference only and never ships in the game.
