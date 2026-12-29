# Step 1: test it in Studio

Step 1 is the map, the conveyor, buying, pedestals, cash, the new brainrots and their mutations. Food, loyalty and
runaways still work the old way until step 2.

## Open it
1. Pull the branch `claude/rot-shift-roblox-game-zaokoh`.
2. In the project folder run `rokit install`, then `wally install`, then `rojo serve`.
3. In Studio: **File → New → Baseplate**. Delete **Baseplate** and **SpawnLocation**. Open the Rojo plugin, press
   **Connect** and accept.
4. Press **Play**. For the two-player checks use **Test → Clients and Servers** with 2 players.

Old test saves start again with $100. Saves only persist in Studio if **Game Settings → Security → Enable Studio Access
to API Services** is on.

## Studio-only buttons (left side)
| Button | Does |
|---|---|
| +$10M | adds cash |
| Rare spawn | puts a Mythic or Secret on the belt and rings the alarm |
| Day ⇄ Night (N) | jumps to the start of the next night or day |
| Expire my timers | your brainrots are about to run away |
| Midnight now | they run |

## Check
**Map**
- [ ] You spawn inside your own base, with your name over the gate.
- [ ] The path from your gate leads to the colosseum. You can walk in through its gates and up the seats.
- [ ] Nothing floats, flickers or blocks the way.

**Conveyor**
- [ ] A new brainrot steps out of the portal every 4 seconds and they walk smoothly round the colosseum.
- [ ] **Buy** only appears while a brainrot passes a **BUY HERE** sign and you stand by it.
- [ ] Buy one: it stands on a pedestal in your base straight away.
- [ ] **Rare spawn**: banner and flashing red lights at the portal, a message on your screen, and a sound.
- [ ] Two players press Buy on the same one: only the first gets it, the other keeps their cash.

**Base and cash**
- [ ] 10 pedestals are open and 6 say how they unlock.
- [ ] Walk over your collector: the cash goes to you.
- [ ] Fill all 10, then buy a better one: it takes the worst one's place, and the Shop screen shows "1 in storage".

**Shop screen**
- [ ] The cards count down to when each one reaches a sign. **i** shows the odds.
- [ ] Everything fits and reads well on a phone (Studio's device emulator).

**Night**
- [ ] After 10 minutes, or **N**: it gets dark, some lamps flicker and ghosts drift about. 4 minutes later it's day.
- [ ] The belt keeps running at night.

**Runaways**
- [ ] **Expire my timers**, then **Midnight now**: they run out of your gate and stop earning.
- [ ] Touch one or hit it with the Bonk Bat (press 1, click): it goes back to its pedestal.
- [ ] Let one go: it joins the belt with **ESCAPED! 40% OFF**, and anyone can buy it.

## Please send
1. Your base from the gate, with a few brainrots in it.
2. The hub by day, and again at night.
3. The Shop screen with the odds open.
4. A brainrot at a BUY HERE sign with the Buy prompt showing.
5. Anything that looks wrong, with the **Output** window in the picture.

## Not in step 1
These places are built but say "coming soon": Gadget Shop, Leaderboards, Index, Trade Zone, Rebirth Fountain, steal pad,
shutter button and the colosseum's battles. Robux buttons do nothing until real product ids are in
`Config/Products.luau`.
