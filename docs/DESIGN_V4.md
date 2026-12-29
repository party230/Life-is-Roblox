# v4 rebuild: design (approved; step 1 of 6 built)

Source: the owner's "Rot Shift game design doc" (v1) and the request "rebuild the game with these features but keep
the world building style the same".

**How that was read:** every feature in the doc goes in. The world stays the bright, studded, blocky meadow with
black neon bases. The doc's Haunted Mall is a setting ("decides the map's look, building names and night mood, not
the rules"), so it is left out and its places keep their job under their current look: the elevator is the portal, the
Snack Bar is the Food Shop, the Security Desk is the Gadget Shop, the mall directory is the Index board.

**Status:** the owner said "Build step 1" without answering the questions below, so the build follows the images and the
defaults here. Step 1 is built (D41; test it with `docs/checklists/step-1.md`). Steps 2 to 6 are not.

## Images (`assets/mockups/v4/`)

| Image | Shows |
|---|---|
| `design-map-topdown.png` | 12 bases, hub, spokes, escape lanes |
| `design-hub.png`, `design-night.png` | the new hub by day and night (lamps, drifting ghosts) |
| `design-conveyor.png` | the belt round the colosseum, a buy point, an escaped brainrot at 40% off |
| `design-colosseum.png` | a battle, the crowd, the hanging big screen |
| `design-boss-bloodmoon.png` | the boss fight, under a Blood Moon sky |
| `design-base.png`, `design-base-owner-view.png` | 16 pedestals (10 open), steal pad, loyalty bars only the owner sees |
| `design-steal.png`, `design-shutter.png` | a steal in progress; a locked base |
| `design-index.png`, `design-champion-statue.png` | the Index board; the weekly #1 statue |
| `design-roster.png`, `design-mutations.png` | the six stand-in brainrots, since replaced by the originals (D43); Gold, Rainbow and Dark |
| `ui-sell-*.png` | selling (D42): **built** |
| other `ui-*.png` | 13 phone screens: battle, crowd, challenge, forced, feed, food, steal, scanner, trade, index, rebirth, ladder, shop |

Rebuild them with `bash tools/preview/design/v4render.sh` and `node tools/mockups/v4/render.mjs`.

## What changes from the current game

| Now (v3) | v4 |
|---|---|
| Hub: small carpet loop, shops, event stage | A colosseum in the middle, a bigger belt round it, shops around the edge |
| Conveyor: featured spawns, buy anywhere | One every 4 s, 12 on the belt, 2 buy points |
| 6 meme brainrots, each with a fixed rarity | 6 original brainrots, any of them at any rarity |
| Normal, Rainbow, Evil | Normal, Gold, Rainbow, Dark. Dark uses the approved Evil look |
| Loyalty changes income (×0.5 to ×2) and a separate runaway timer | One loyalty bar, 0 to 100%. Income is always full |
| Runaways at midnight | Escapes and run-backs at dawn |
| 18 foods + premium bundles | 7 foods (one per rarity) + Golden Feast |
| 14 pedestals + nursery | 10 open pedestals, up to 16. No nursery |
| Stealing was planned | Steal, bonk, shutter, scanner |
| Battles were planned | Battles, crowd picks, ladder, boss, evolutions, trading, index, rebirth |

**Removed, because the doc doesn't have them:** nursery, eggs, incubators, Baby/Teen/Adult growth, Bond Collar, the
night event stage. (The meme brainrots were on this list too; all 50 are back, D43 and D45.)

**Kept from earlier feedback:** the long bar (green, yellow at 25%, red at 10%, no number), runaways that pathfind
round walls, no income while running, catching your own runaway by touch or bonk, cash packs that scale with progress.

## Numbers that needed a fix

1. **High-rarity battles never end.** In the doc's formula the defender's DEF and HP both grow with rarity and level.
   A simulation (4,000 fights per row, typed attacks plus one special) gives 3 turns for two level 1 Commons, 15 for
   two level 25 Legendaries, and no knockout within 20 turns for two level 50 Secrets.
   *Proposal:* DEF stays at 15 for everyone, and ×0.5 becomes ×0.3. Every even fight then takes about 5 turns, which
   also leaves time for crowd picks before turn 3. The battle mockup uses these numbers.
2. **45 s is too short to steal from the far side.** At 60% speed a thief covers 432 studs. Going round the hub, the
   three farthest bases are 444 (two of them) and 477 studs away, gate to gate. *Proposal:* 60 s.
3. **Levelling is close to impossible.** The loser gives up the brainrot, so a brainrot only levels by winning every
   time. The doc doesn't set XP per level. *Proposal:* 100 XP a level (one win), plus a no-stake friendly battle that
   gives half XP and no rating.

## Defaults where the doc is silent (all in `Config`)

- **Battle turns:** both players pick at the same time, then the faster brainrot moves first.
- **One arena:** one battle at a time. Others wait in a queue shown on the big screen.
- **Split specials:** the 90 power is shared (2 × 45 for Burnt Orbit, 3 × 30 for Static Storm).
- **Forced battle:** the target picks first, then the challenger stakes the same rarity or higher. No answer in 20 s
  means the target's lowest-rarity brainrot fights. Robux is only charged if the challenger owns a valid stake.
- **Scanner levels:** High is 85% or more (it would run home), Medium 50 to 84%, Low under 50%.
- **Blood Moon "escapes ×2":** brainrots at 10% loyalty or less escape too, not only those at 0%.
- **Rebirth:** food, index, cosmetics, passes and rating are kept.
- **Index:** the +5% comes from the Normal tab. Gold, Rainbow and Dark have their own tabs for collectors.
- **Ladder:** Elo rating, with smaller gains for fighting the same player again.
- **Old test saves:** start fresh, since the brainrots in them no longer exist.

## Questions for the owner

1. **World:** keep the meadow as drawn, or build the Haunted Mall in this same blocky style?
2. **Roster:** answered, the owner's original list stays (D43). Those characters belong to other people, so
   `LEGAL_REVIEW.md` has to be worked through before publishing.
3. **Timing:** escapes and run-backs at dawn (as drawn), or the moment night starts?
4. **Removals:** is it right to delete the nursery, eggs and growth?
5. **Roblox rules:** Roblox bans gambling with items of value. A battle where the winner takes the loser's brainrot,
   and a R$99 product that forces one, may fall under that. The official page could not be opened from the build
   environment, so this is **unconfirmed**. Read
   [the Community Standards](https://about.roblox.com/community-standards) or ask Roblox before battles are built.
   A safe fallback is that the loser keeps the brainrot and the winner gets cash, XP and rating.
6. **Paid shutter and scans:** an earlier rule said nothing sold may stop stealing or reveal loyalty. The doc sells
   both. The doc was followed. Still wanted?

## Build order (doc §16)

1. Map, conveyor, buying, pedestals, cash, selling, the brainrots and mutations: **built**
2. Loyalty, food shop, escapes
3. Stealing, bonk, shutters, scanner
4. Battles, types, specials, colosseum, spectating
5. Rebirth, index, evolutions (their looks get a design image first), trading, ladder, boss
6. Robux products, cosmetics, Blood Moon, phone UI pass

Each step ends with tests, real-code renders and a Studio checklist, then stops for feedback.
