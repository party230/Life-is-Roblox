# Brainrot model contract

Game logic never touches a character's parts. It only sees a `Model` that follows this contract, so a
character can switch from the part-built kit to an imported MeshPart model by changing **one row** in
`src/shared/Config/Species.luau` (its `model` key).

## Model keys (Config/Species)

| Key | Source |
|---|---|
| `"<id>"` | Part builder at `src/shared/World/Models/Characters/<id>.luau` (uses `Kit`) |
| `"mesh:<name>"` | Imported model at `ReplicatedStorage.Assets.Brainrots.<name>`, run through `Kit.adopt` |
| disabled / removed | A mystery crate in the brainrot's rarity colour (`Models/Placeholder.luau`) |

`Models.build(speciesId, rarity)` resolves the key. If a `mesh:` asset is missing, the placeholder is used, so a typo
never breaks a save or the belt.

## What every model has

- **`PrimaryPart` = `Root`**: anchored, invisible, non-colliding, facing -Z. Its `PivotOffset` puts the
  pivot at the feet (ground contact), so `model:PivotTo(groundCFrame)` stands the model on the ground.
  (Roblox ignores `Model.WorldPivot` once a PrimaryPart is set.) The server moves only this part.
- **Attachments on Root**: `Nameplate` (above the head), `Vfx` (centre of the body), `TrailA` / `TrailB`
  (for the Rainbow trail).
- **Motor6D `Anim`** from Root to `Body`. The client idles/walks the model by setting `Anim.Transform`.
- Every other part is **welded to Body** (or to a part welded to it), unanchored, `CanCollide = false`,
  `Massless = true`.
- **Optional Motor6Ds named `Spinner`** (propellers, wheels). The client spins them.
- **Per-part attributes**: `Role` (`skin`, `eye`, `pupil`, `detail`, `glow`) drives the variant recolour,
  and `BaseColor` stores the Normal colour so variants can be re-applied.
- **Model attributes**: `Hover` (studs above the ground, for flyers), `Idle` (`bob`, `sway`, `fly`,
  `twirl`).

- **Size:** at most 10.8 studs wide (5.4 each side), 11.4 long, 8 tall and 130 parts, so it fits the belt, the BUY
  HERE posts and the pedestals.

`tests/Models.spec.luau` checks all of this for every brainrot on the list (also those Config hasn't switched on yet),
plus `Kit.adopt` on a plain model.

`World/Models/Shapes.luau` holds pieces several characters share (animal heads, melons, shoes, wheels, the shark, the
orca and the jet goose). `k:within(frame, scale, build)` builds a small or turned copy, as in the groups of three.

## Swapping in a MeshPart version

1. Build or import the character in Studio as a `Model` of MeshParts (no scripts). Name the eye parts
   `Eye…` and pupils `Pupil…` so Dark gets glowing red eyes. The largest part becomes `Body`. Mark other parts
   with a `Role` attribute if you want to control how variants recolour them.
2. Right-click → **Save to File** as `assets/models/<name>.rbxm`. Rojo syncs it to
   `ReplicatedStorage.Assets.Brainrots.<name>`.
3. In `Config/Species.luau`, change that character's model key to `"mesh:<name>"`. Optionally set the
   `Hover` / `Idle` attributes on the saved model.
4. Run `scripts/check.sh`. The contract test covers the part-built keys; check the mesh one in Studio.

Nothing else changes: nameplates, variants, belt walking, pedestals, saves and income all go through the
contract. No Creator Store models are inserted without the owner's say-so (D20 §4).
