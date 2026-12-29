# Decisions

Calls made while building, with the reason. Newest at the bottom of each phase.

## Phase 0: Setup

**D1. Toolchain pinned with Rokit**, plus `scripts/install-tools.sh` that downloads the same versions straight
from GitHub releases (used by CI). Versions: Rojo 7.4.4, Wally 0.3.2, Selene 0.28.0, StyLua 2.0.2,
Lune 0.10.4, luau-lsp 1.70.1.

**D2. UI library: Fusion 0.3.** Fusion's reactive state fits a HUD full of live numbers (cash ticking,
timers, loyalty meters), it's typed and works under `--!strict`, and it's lighter than React-Lua (no
reconciler or JSX-style element trees). Easy to change until Phase 2, when the first real screens get built.

**D3. Tests: TestEZ-style specs run under Lune**, not TestEZ inside Studio. `tests/Harness.luau` has the
same `describe`/`it`/`expect(x).to.equal` API, so specs run headless in CI in under a second. Specs import
the harness explicitly rather than relying on injected globals, which keeps them type-checkable. Only pure
logic is unit-tested. Services that touch the engine get tested by playtesting.

**D4. Module requires.** Pure modules in `src/shared` use Luau require-by-string (`"./X"`, `"@self/X"`),
which works in both Roblox and Lune. Code in `server`/`client` requires shared modules by instance, because
the trees live under different services. Rule: anything we want to unit-test goes in `shared`. That's
why the save template and migrations are in `shared/Data` (no secrets in them).

**D5. Strict type-checking in CI** with `luau-lsp analyze` (Roblox definitions + Rojo sourcemap). This goes
beyond the spec's lint + test, and it catches type errors before Studio ever sees them.

**D6. ProfileStore is vendored** at `src/server/Vendor/ProfileStore.luau` (Apache-2.0, license alongside)
instead of being installed through Wally. It isn't published on the Wally index, and it's a single file
that changes rarely. `DataService` wraps it in a narrow local type, because ProfileStore's
`JSONAcceptable` intersection types don't unify with our `PlayerData` under strict mode.

**D7. Networking: plain RemoteEvents behind `shared/Remotes`.** No third-party networking library. Every
remote is declared in one file (`Remotes/init.luau`) with its payload type. Every client→server remote
carries a `Guard` (argument validator) and a token-bucket rate limit. Rejected calls count toward an abuse
threshold that kicks the player (`Config/Network.luau`). There are no RemoteFunctions yet: request/response
will be events plus a server reply, which avoids yielding on clients.

**D8. Selene std overlay** (`rotshift.yml`, `std = "rotshift+roblox"`). This lets `require` take a
string, since selene's Roblox std predates require-by-string.

**D9. Config shape.** Every module returns frozen tables. Lists that need lookup expose both
`list` (ordered) and `byId`. Rarity colours are hex strings (`Color3.fromHex` in UI), so Config stays
loadable outside the engine. Weighted rolls use an injected RNG (`Util/WeightedRandom`) for seeded
tests.

**D10. Income formula** (proposed): `BASE_INCOME_PER_SEC × species.incomeFactor × rarity.incomeMult ×
mutation.incomeMult`. The 2× Income pass multiplies this base income only, not event or wave rewards.

**D11. Values I added beyond §8, all in Config and flagged for your balance review:**
- `MAX_SLOTS = 14` (8 + three Extra Slot passes × 2).
- Rarity `carrySpeedMult` (Common 1.0 → Secret 0.7). This is the "rarity weight" part of the carry penalty.
- Mutation odds and multipliers: Golden 5% ×2, Glitched 2% ×3, Rainbow 1% ×5, Tiny 4% ×0.8 (carries
  faster), Mega 3% ×1.5 (carries slower).
- Rarity weights, shop prices, egg odds, defence stats, feral stats, wave timings, Rotter cooldowns and
  rewards.

**D12. Rot Pass premium is a dev product, not a game pass.** Game passes are owned forever, but the Rot Pass
is a 30-day season. A dev product can be bought again each season. The save will record which season
each purchase applies to (Phase 8).

**D13. Save layout.** `pedestals` is a map keyed by slot string (`"1"`..`"N"`), because DataStore JSON can't
hold sparse arrays. Brainrots are a map by GUID. `grantedReceipts` is a bounded list of receipt ids for
idempotent `ProcessReceipt`. The store is named `PlayerData_v1`. Schema changes go through
`shared/Data/Migrations.luau`. The store is never renamed except for a deliberate wipe.

**D14. Placeholder species** (12 original names in `Config/Species.luau`) so systems have data to work on.
The Phase 1 concept sheet replaces the names and looks after your feedback.

## Phase 1: Mockups

**D15. Mockups are generated, not hand-drawn.** They're SVG built in code and rendered to PNG, so feedback
rounds are quick edits, and the creature shapes can serve as a reference when the 3D models get built.

**D16. Proposed species (replace the Phase 0 placeholders once approved):** Mugpup, Toasturtle and Sockodile
(Common); Lampingo and Brollybun (Uncommon); Fridgehog and Kettlephant (Rare); Cartshark and Owlarm (Epic);
Pianoceros (Legendary); Spinwhale (Mythic); Tellama (Secret). Each one is an everyday object + an animal + a
face. Before launch, the names still need a trademark/store search.

**D17. Secret rarity colour.** Flat black (#141414) disappears on night UI. Proposal: a black chip with a
rainbow rim. This needs `Config/Rarities.luau` to carry a style flag, not just a hex.

**D18. Loyalty readability.** 5 hearts that fill in proportion. Under 30 they turn purple-grey, crack and
shake. Stolen brainrots wear a mask icon. Uneasy brainrots sweat, glance sideways, and think of a little
house. Rogue ones get red eyes and a purple aura.

**D19. HUD button budget (max 6).** Day: Shop, Eggs, Base, Trade, Store, Menu. Night: Shop, Defend, Base,
Store, Menu, BONK. Roblox's own controls aren't counted.

## Direction change (after Phase 1): real 3D Roblox game + meme roster

Requested by the owner. Each item below overrides the noted part of SPEC.md or an earlier decision.

**D20. Presentation: a normal 3D Roblox experience** (overrides the isometric look of the Phase 1 mockups).
Players are their own R15 avatars with default controls, animations and camera (free orbit, zoom-out cap
kept from Q2). The world is classic Roblox: studded Plastic surfaces, bright saturated blocks, Future
lighting with a sky, atmosphere, bloom and sun rays (set in `default.project.json`, since scripts can't set
`Lighting.Technology`). The mockups stay the reference for HUD/screen layouts only
(`assets/mockups/README.md`).

**D21. Character roster: 50 Italian-brainrot meme characters** (overrides SPEC §2's "original designs only"
IP rule; replaces D14/D16). Each is modelled to look like its well-known meme version. Legal rails, per the
owner's §6:
- Names, rarities and model keys live only in `Config/Species.luau`. Logic and saves use stable snake_case
  ids, so a character can be renamed or swapped in one place.
- A `disabled` flag (per row, or the `DISABLED` set) removes a character from carpets, eggs and drops.
  Owned copies resolve to a per-rarity "Mystery" placeholder at runtime (`Logic/Catalog.resolve`), keep
  their rarity's income, and come back if re-enabled. Saves are never rewritten.
- `LEGAL_REVIEW.md` lists all 50, and Phase 10 has a review item. Models avoid real-world brand marks.

**D22. Variants replace mutations**: Normal ×1, Gold ×1.5, Diamond ×2, Rainbow ×4, Dark ×6 (odds and
multipliers in `Config/Variants.luau`; carpet price scales with the variant too). Tiny/Mega are gone.
Saves migrate v1 → v2 (`mutation` → `variant`: Golden→Gold, Rainbow→Rainbow, others→Normal). Old
original-species ids resolve to placeholders, nothing lost.

**D23. Rogue must not look like Dark.** Dark = recoloured (black/purple palette), glowing red eyes, smoke,
a slow leaning idle. Rogue (Phase 4) = violent shaking + an angry icon on the nameplate + a red outline,
with **no colour change**. The shake is already in the client animator, keyed off the `Rogue` attribute.

**D24. Buying is physical: the red carpet.** Each base has a spawn portal at the back. A brainrot steps
out every `CARPET_SPAWN_SECONDS` and walks the carpet over `CARPET_WALK_SECONDS` with its price on the
nameplate. Buy it with its ProximityPrompt and it walks to your first free pedestal. Unbought ones vanish
at the end. This replaces the rotating 5-item belt. The Shop panel stays as a list of what's on your
carpet right now (same buy action). Carpets stop at night (Q1).

**D25. Part-based rigged models** (first pass; mesh pipeline proposed in `docs/MESH_PIPELINE.md`, decision
pending). Every model follows one rig (`World/Models/Kit.luau`):
- an anchored invisible Root (PrimaryPart) with Nameplate/Vfx/Trail attachments
- a Motor6D `Anim` to the Body
- everything else welded to the Body; propellers get their own Motor6D

The server moves only the anchored Root (TweenService), so replication is one CFrame per brainrot. All
idle/walk motion, propeller spin, rainbow hue cycling and the trail run client-side by driving
`Motor6D.Transform` (`BrainrotAnimator`). Phase 10 note: move carpet walking client-side too if many
carpets run at once.

**D26. Vertical slice mode** (`Config.Game.VERTICAL_SLICE = true`):
- builds one plot plus the plaza and stall
- auto-claims the plot on join (no picker)
- freezes the cycle at midday
- spawns only modelled characters (`REQUIRE_BUILT_MODELS`), with boosted variant odds so every variant
  shows up quickly

Flip both flags off after approval.

**D27. Studio uses its own DataStore** (`PlayerData_studio_v1`) and tops cash up to `STUDIO_DEV_CASH`, so
playtesting can buy Mythics without touching live data.

**D28. Day/Night dev toggle**: Studio-only `DevSetPhase` remote (ignored on live servers), on the **N** key
or a small dev button. It switches the server phase, so lighting replicates and night closures actually
apply.

**D29. Headless model preview** (`tools/preview`): Lune builds every character with `@lune/roblox` and a
tiny software renderer draws contact sheets (`assets/previews/`). This catches builder errors and bad
silhouettes without Studio. It also found that Lune's `CFrame.lookAt` disagrees with Roblox, so limbs use
an explicit basis (`CFrame.fromMatrix`) that's correct in both.

**D30. Plaza Egg Stall** is the first physical shop: a ProximityPrompt with attribute `Opens = "Eggs"`
opens the Eggs screen. Future stalls use the same attribute.

**D31. Phase 2 work done ahead of the change** (server economy, income/collection, offline income, eggs,
plaza drop, HUD/shop UI) is kept and powers the slice. Phase 2 itself resumes only after the slice is
approved.

## Style reference pass (owner's reference images)

**D32. The slice matches the owner's style reference** (`assets/reference/style.png`):
- a blue studded baseplate
- a 10-stud red studded carpet with no trim
- dark-grey buildings with neon strips and windows
- a blue/white-awning stall on a stone platform with a green "Egg Shop" label
- a portal screen ("NEW BRAINROTS EVERY FEW SECONDS!")
- voxel trees around the ring
- a vivid purple, starry night

Nameplates are world-scaled (they shrink with distance, like the reference), FredokaOne with a thick black
stroke. Each line is colour-coded: variant, name (white), rarity (rarity colour; a rainbow gradient for
Secret), $/s (yellow) and price (green). The camera is unchanged: the default Roblox camera with the zoom
cap already matched.

**D33. Starter Bonk Bat.** The reference shows players holding a bat, so every player gets a "Bonk Bat"
Tool in StarterPack. For now it only swings, rate-limited by `Defences.BONK_COOLDOWN`. Hits come with
night defence (Phase 5).

**D34. Mesh-ready kit; mesh pipeline on hold.** Per the owner: stay part-built through the slice and
Phase 2. A model key of `"mesh:<name>"` loads an imported model from `ReplicatedStorage.Assets.Brainrots`.
`Kit.adopt` then fits it to the same rig contract, so any character can be swapped without touching game
logic (`docs/MODEL_CONTRACT.md`, enforced by `tests/Models.spec.luau`).

**D35. Character reference images.** The six character references arrived as remote URLs. This
environment can't reach those hosts, so they weren't saved, and the per-character comparison waits until
the images are attached or committed as `assets/reference/<id>.png`. Cappuccino Assassino was added as
the 6th slice character, built **provisionally** from the commonly known version. It gets rebuilt from
its reference once that arrives.

## Variant redesign (owner feedback on the mockup)

**D36. Variants: Normal, Rainbow, Evil** (overrides D22's five variants and D23's "Dark").
- **Gold and Diamond are removed.** Their odds went to Normal (weight 82 + 11 + 5 = 98). Rainbow keeps
  ×4 (weight 1.6) and Evil ×6 (weight 0.4). The nameplate says "Evil".
- **Rainbow:** parts are split top-to-bottom into 7 bright bands (`RAINBOW_BANDS`), and the client scrolls
  them upward. A character made of one big part shows one colour at a time, because a part has one colour.
- **Evil:** near-black body (`EVIL_PALETTE`), Neon red eyes, a steady red PointLight, and red lightning that
  re-strikes every 0.08–0.22 s around the model. The lightning is client-only: pooled Neon parts placed by
  the pure `World/EvilBolts` generator, so nothing replicates. Rogue stays distinct (shake, angry icon, red
  outline, no colour change).
- **Saves migrate v2 → v3:** Gold/Diamond → Normal, Dark → Evil. The brainrot itself is kept.

## v3 update: bigger map, shared conveyor, nursery + loyalty, food shop (owner request; design pending)

**D37. Owner-requested feature changes.** The proposed numbers are in `docs/DESIGN_V3.md`, awaiting
feedback. Overrides:
- **Map** (overrides SPEC §2/§4 map and the 8-base ring, D26 slice layout): 12 bases in a ring around a central
  hub, gates facing it, gate-to-carpet walk 10–15 s. The hub replaces the plaza: hangout, leaderboards, trading,
  event stage, Egg Shop and Food Shop stalls.
- **Shared conveyor** (overrides D24's per-base carpet and Q3's per-player belt): one central portal and a
  carpet loop for everyone, first to buy. Rare+ spawns keep the server-wide announcement.
- **Escape lanes** (overrides the per-base lane): lanes between neighbouring bases. Crossing the hub stays
  allowed under the Q8 rule.
- **Loyalty** (rework of SPEC §4.4; overrides Q5/Q6 and D18's always-visible hearts and the probabilistic
  defection formula):
  - 0–100 toward the current owner; income ×0.5 → ×2.
  - Raised mainly by feeding.
  - **Owner-only:** the server never sends another player's loyalty or timers.
- **Runaway timer** (new): starts at 2 in-game days, food stacks it up to MAX_TIMER_DAYS (60). It ticks only
  while the owner is online. At 0 the brainrot runs to the conveyor at mid-night, and the owner can catch it.
- **Stolen brainrots** (replaces defection): high loyalty to the original owner (≥ RETURN_HOME_THRESHOLD) → it
  runs home at mid-night. Otherwise it stays, at low loyalty to the new owner.
- **Nursery + growth** (new):
  - Walled area in each base, locked by default (cash unlock or Robux skip).
  - Incubators hatch Egg Shop eggs into Babies; feeding grows them Baby → Teen → Adult.
- **Food shop** (new): 18 foods (`Config/Food.luau`), cash and Robux. Replaces Treat Packs.
- **Bond Collar** (overrides its old effect): pauses the runaway timer on up to 2 brainrots; no loyalty growth
  while paused.

**D38. v3 map and shared conveyor (built).** Implements D37's map and conveyor with the approved design numbers
(`Config/Layout`):
- 12 bases at 30° steps, gates 230 studs from the hub. Gate to carpet edge = 191 studs ≈ 12 s at WalkSpeed 16
  (checked by a test).
- Base 64 × 84 with a 14-pedestal grid 12 studs apart.
- The map builder is split into `World/Builder` (ground, spokes, bases, lanes, nurseries), `World/Hub` (plaza,
  carpet, stalls, features), `World/Decor` (props, six landmark types) and `World/Blocks` (helpers).
- **Shared conveyor:** one central portal, a path of ramp → 330° loop → exit vortex, walking at 5 studs/s
  (~44 s).
  - Anyone can buy, first wins. Buying from the Shop panel needs you within 16 studs of the item; the prompt
    works too.
  - The plaza drop is now a **featured spawn**: a guaranteed Rare+ on the carpet every 3 minutes of Day.
  - Every Rare+ gets the portal banner and a server toast.
  - The carpet closes at night; runaways can still walk it and be bought.
- **Nameplates** are 5.6 studs wide with 0.72-stud lines and hidden beyond 60 studs. The owner's client raises
  that for their own brainrots.

**D39. v3 food, loyalty, runaways, nursery, monetisation (built).** Implements D37 with the owner's answers:
- **Robux x5 bundles** are 10% off (one dev product per bundle).
- **Nursery unlock price scales with progress:** 300 s of the best-ever income/s (`stats.peakIncome`, so
  removing brainrots can't make it cheaper), clamped to $25K–$5M. The Robux skip is 99 R$.
- **Growth** also comes passively: +1 growth point per in-game hour while you're online.
- **Nonna's Secret Recipe** makes the brainrot an Adult wherever it is, pedestal included.
- **"Best for you"** marks the priciest cash food costing at most 600 s of your income.

Implementation choices:
- **In-game time:** 1 in-game day = one Day+Dusk+Night+Vote cycle (`Cycle.length()`, 770 s). Timers only
  advance for players in the server. In slice mode the clock is frozen, but timers still tick in real time so
  they can be tested. Midnight comes 4 s after switching to Night, and Studio dev buttons can expire timers or
  trigger midnight.
- **Leaving tonight:** a brainrot whose timer runs out fidgets; feeding it before midnight saves it. At
  midnight it jumps off its pedestal and runs (RUN_SPEED 14) to the carpet point nearest its spoke.
  - **Pathfinding (owner fix before testing):** it lands on the floor between pedestal rows, then follows a
    `PathfindingService` path (agent radius 2, height 5, no jumping) round pedestals and walls, out of the gate,
    to just outside the carpet, and steps on. A run home ends at the old owner's gate. If no path is found it
    falls back to the straight route (aisle, gate, spoke) and warns in Output.
  - **No income while running (owner fix):** `Brainrot.running` makes `Income.effective` 0 from the moment
    the run starts. Catching it clears the flag, so it earns again; reaching the carpet or home removes it.
    The flag is also cleared on load, in case a save was written mid-run.
  - **Caught** by the owner's touch or bat: it goes home with -10 loyalty and a 2-day timer.
  - **Reached the carpet:** it's removed from the owner's save and becomes a carpet listing anyone can buy,
    even at night (normal listings stop at night). The buyer gets it with the starting loyalty and a 2-day
    timer.
  - If the owner leaves mid-run, the run is called off and the brainrot stays theirs.
- **Stolen-return rule:**
  - At midnight a stolen brainrot with old loyalty ≥ 70 runs home, but only if its original owner is in the
    server and has a base. The thief can catch it the same way.
  - Its old loyalty fades by 10 a night (`OLD_LOYALTY_DECAY_PER_NIGHT`).
  - The steal action itself (pickup and escape) is still Phase 3. `Loyalty.steal` is the hand-off it will call.
- **Loyalty over time:** while fed within the last in-game day, +6 per in-game day; once neglected, −3 per day.
  The Bond Collar pauses the timer and stops gains (not decay).
- **Bought brainrots** are Adults (growth 140). **Hatched** ones are Babies in the pen; the pen holds 10.
  Eggs need an unlocked nursery, and incubators are 3 + Extra Incubator passes (99/149/199 R$).
- **The Food Shop is open at night** (feeding is how you save a leaving brainrot). Buying needs you at the
  stall; feeding works anywhere (prompt or card).
- **Owner privacy:** loyalty, timers and the collar only travel in the owner's own DataSnapshot / HatchResult
  (`Data/Public`). The overlay rows are created on the owner's client inside the replicated nameplate
  (`World/OwnerStatus`), so they never replicate. The stage line (Baby/Teen) and the fidgeting are public by
  design.
- **Monetisation (subset of Phase 8):**
  - Pass ownership feeds Entitlements.
  - ProcessReceipt is idempotent (`grantedReceipts`) and grants the Nursery Unlock skip and food bundles.
  - Treat Packs are gone; saves turn treats into Pizza Slices (migration v3→v4).
- **Bat:** each player's own copy is hooked (connections don't clone from the StarterPack template; the old
  swing never ran). A swing catches your runner within 8 studs in front of you.

## v4 rebuild from the owner's design doc (design pending)

**D40. v4 proposal (not built).** Images and plan are in `docs/DESIGN_V4.md`, awaiting feedback.
- **Request:** "rebuild the game with these features but keep the world building style the same", with a design doc.
- **Reading:** all of the doc's features, in the current meadow and studded-block style. The Haunted Mall setting is
  left out. This is question 1 back to the owner.
- **Overrides of earlier decisions, if approved:**
  - Gold returns, and Evil is renamed Dark with the same look (was: Normal, Rainbow and Evil only).
  - Six original brainrots replace the meme roster, and any brainrot can roll any rarity.
  - The nursery, eggs, growth stages, Bond Collar, loyalty-based income and separate runaway timer are removed
    (D38/D39).
  - Paid shutters and paid scans are allowed (was: nothing sold may stop stealing or reveal loyalty).
- **Changes proposed to the doc's numbers:** DEF fixed at 15 with a ×0.3 damage factor, a 60 s steal timer, 100 XP a
  level with friendly battles. Reasons and figures are in `docs/DESIGN_V4.md`.
- **Unconfirmed:** whether winner-takes-the-brainrot battles are allowed under Roblox's gambling rules.
- **Status:** images and plan only. No game code changes until the owner approves.

**D41. v4 step 1 built.** The owner said "Build step 1" and left the questions in `docs/DESIGN_V4.md` open, so the build
follows the approved images and that file's defaults.
- **Assumed from the images:** the meadow (not the Haunted Mall), the six original brainrots, and no nursery, eggs or
  growth.
- **Overrides:** D36 (Gold is back, Evil is called Dark), D21 (the meme roster is gone), D38/D39 (nursery, eggs, growth,
  featured spawns, buying anywhere on the carpet), and the Rotter, waves and defences from the first spec.
- **Two phases only.** Dusk and the dawn vote aren't in the doc. Day is 600 s and night 240 s, on a real clock. The slice
  mode that froze it is gone.
- **The belt runs at night.** The doc doesn't close it.
- **Buying:** a prompt on the brainrot itself, live only in front of a buy point. The server checks the window (0.5 s of
  grace for lag), the distance and the cash, in that order of arrival.
- **Full pedestals (the doc doesn't say):** the best earners always stand on the pedestals, chosen automatically. A
  better one replaces the weakest, which goes to storage (50 places, earns nothing, never gets hungry). A brainrot that
  is running away is never replaced. When everything is full, buying is refused. The doc has no selling, so a full
  storage couldn't be emptied at first; selling (D42) fixes that.
- **Escaped brainrots** join the belt in a gap between two others and use up one of its 12 places. One that nobody buys
  is gone after its lap.
- **The client moves the belt.** The server sends where and when each brainrot stepped on, plus rough 10 Hz positions;
  each client walks them smoothly from that (`Logic/Belt`, `WorldAnimator`).
- **Kept until step 2:** the Bond Collar, income from loyalty (x0.5 to x2), the runaway timer, midnight runs and the 18
  foods (without growth).
- **Save v5** wipes brainrots, food and cash, because the old brainrots no longer exist. It keeps settings, the base
  name, the streak and receipts.
- **Remotes:** each call is checked and rate-limited once, however many services listen. It used to be once per
  listener, which dropped calls.
- **Testing:** `tests/FakeEngine.luau` runs the real server and client in Lune on a virtual clock. It doesn't cover
  physics, rendering, pathfinding round walls or DataStores, so those still need Studio.

**D42. Selling brainrots.** The owner asked for selling after step 1, approved the images
(`assets/mockups/v4/ui-sell-card.png`, `ui-sell-storage.png`, `ui-sell-confirm.png`) and had it built as drawn.
- **Price:** half the full price, mutation included, whatever was paid (`Shop.SELL_MULT`). It has to stay under 60%,
  because escaped brainrots are resold at 60% and could otherwise be bought and sold for profit; `Config/Validate`
  refuses anything else. The cash goes straight to the player, not the collector.
- **Where:** a SELL button on the brainrot card, and a Storage button under Shop for the My Brainrots screen, where
  several can be picked at once. Every sale asks first.
- **Not for sale:** one that's running away, your last one, and (from step 3) a stolen one before dawn, matching the
  doc's trading rule. The server checks all of them and sells everything asked for or nothing.
- **Small things the images didn't settle:** long names shrink to fit. With more than five picked, the question shows
  the four most valuable and "+N". Picks clear when you change tab or close the screen, so nothing hidden gets sold.
- **The stuck player:** a player with no brainrots and less than $100 couldn't buy or earn anything (food bought with
  the first $100, or the only brainrot running away). Now the game tops them up to a Common's price, counting what's in
  their collector, and food can't be bought without a brainrot, so the top-up can't become free food.

**D43. The original brainrots are back (overrides the roster in the design doc §3 and D40/D41).** The owner wants the
original list kept, not the six designed for v4.
- The 50 names from D21 are in `Config/Species.luau` again. Only the six with models can appear; the other 44 wait for
  the owner's go-ahead (standing rule: "Don't build the other 44 until I approve").
- Kept from the doc: rarity is rolled for every brainrot separately, so a Tung Tung Tung Sahur can be Common or Secret.
  The list's old tiers are only headings now. With six models and none of them in the old Common, Uncommon or Secret
  tiers, tying rarity to the character would leave most of the belt empty.
- Types and special attacks: the doc only gives them for the six it named. New ones for the originals get proposed with
  battles (step 4); until then the config has none.
- Save v5 -> v6 turns each stand-in into one of the six originals, so nobody loses a brainrot.
- The legal risk from D21 is back with them: LEGAL_REVIEW.md lists all 50 again.

**D44. All 50 brainrots have a model; the 44 new ones wait for the owner's OK.** Asked for with "Model the other 44".
- The builders are in `World/Models/Characters` and tested, but `Config/Species` still marks only the first six as
  built, so none of the 44 can spawn. The owner sees the pictures first (`assets/mockups/brainrots/`). Switching one on
  is adding `true` to its row.
- Looks come from written descriptions found by web search (no picture could be downloaded). Where sources disagreed,
  the most common version won: Pipi Kiwi is a raccoon with a kiwi body, Nuclearo Dinossauro a T-rex bomber plane.
- Our own choices: Bombardino Gusini (the wikis treat the name as another spelling of Bombombini Gusini) is a
  propeller-plane goose with a pilot's goggles, and Bobrito Bandito carries a violin case instead of a gun.
- Shared pieces (animal heads, melons, shoes, the shark and the orca) live in `World/Models/Shapes.luau`, and
  `Kit.within` builds small copies for the groups of three. Tralalero and Bombardiro use them too and look the same.
- Limits, tested for all 50: 130 parts, 10.8 wide, 11.4 long, 8 tall, so they fit the belt and the pedestals.
- La Grande Combinasion includes Tung Tung Tung Sahur's face, so taking one off for legal reasons means taking off both.

**D45. All 50 brainrots are in the game.** The owner saw the pictures of the 44 and said "Add all 44".
- Each one is equally likely to come out of the portal, so any given brainrot is 1 in 50. Rarity and mutation odds are
  the same as before.
- Card pictures get their camera from `World/Framing.luau`, which fits the brainrot's real outline. The old camera
  looked at every brainrot from behind, and would have cut off the groups of three.
- `tools/preview` now draws the cards through that same camera. It used to paste in separate cut-outs, which is why the
  back view went unnoticed.
