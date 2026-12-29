# Step 1: test it in Studio

Step 1 is the map, the conveyor, buying, selling, pedestals, cash, the brainrots and their mutations. Food, loyalty and
runaways still work the old way until step 2.

## Open it
1. Pull the branch `claude/rot-shift-roblox-game-zaokoh`.
2. In the project folder run `rokit install`, then `wally install`, then `rojo serve`.
3. In Studio: **File → New → Baseplate**. Delete **Baseplate** and **SpawnLocation**. Open the Rojo plugin, press
   **Connect** and accept.
4. Press **Play**. For the two-player checks use **Test → Clients and Servers** with 2 players.

Test saves from the last round keep everything: the six stand-in brainrots turn into originals. Saves only persist in Studio if **Game Settings → Security → Enable Studio Access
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

**Brainrots**
- [ ] All 50 can come along now, each equally often. Compare them with the pictures in `assets/mockups/brainrots/` and
      note the name of any that look wrong.
- [ ] Nothing falls off, sinks into the belt or floats above it (the planes, geese and Graipuss Medussi should float).
- [ ] The groups of three (Los Bombinitos, Los Orcalitos, Los Tralaleritos, Las Tralaleritas) stay together as one.
- [ ] Bombardiro flies with its propellers turning, and Ballerina twirls.
- [ ] Bombardiro's wings clear the BUY HERE posts and the portal.

**Base and cash**
- [ ] 10 pedestals are open and 6 say how they unlock.
- [ ] Walk over your collector: the cash goes to you.
- [ ] Fill all 10, then buy a better one: it takes the worst one's place, and the Shop screen shows "1 in storage".
- [ ] With all 10 pedestals full, the game still runs smoothly, on a phone too if you have one. The new brainrots have
      more parts than the first six.

**Selling** (press **+$10M**, then buy a dozen or so first)
- [ ] Feed prompt on a brainrot: its card has an orange **SELL** button with the price. It asks before selling.
- [ ] **Storage** (left, under Shop) shows a red number when brainrots are waiting. It opens **My Brainrots**.
- [ ] Tap a few, press **+ Plain Commons**, press **Clear**. The orange button counts them and adds up the price.
- [ ] With more than 14 in storage, the grid scrolls all the way to the last row (try a phone in the emulator too).
- [ ] Pick a Gold, Rainbow, Dark or Epic one: the question has a red line naming it.
- [ ] Sell one off a pedestal: the best one in storage takes its place.
- [ ] With one brainrot left, it won't sell.

**Running out**
- [ ] With no brainrots and $100, the Food Shop won't sell you food.
- [ ] Let your only brainrot run away and be left with under $100: you get topped up to $100.

**Shop screen**
- [ ] The cards count down to when each one reaches a sign. **i** shows the odds.
- [ ] On the cards every brainrot faces you, is not cut off, and its head is clear of the rarity badge.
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
5. My Brainrots with a few picked, on a phone in the emulator.
6. Anything that looks wrong, with the **Output** window in the picture.

## Not in step 1
These places are built but say "coming soon": Gadget Shop, Leaderboards, Index, Trade Zone, Rebirth Fountain, steal pad,
shutter button and the colosseum's battles. Robux buttons do nothing until real product ids are in
`Config/Products.luau`.
