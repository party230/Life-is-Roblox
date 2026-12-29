# Rot Shift (working title)

Buy brainrots off a shared conveyor and grow your base. A Roblox game in strict Luau, built in the six steps of
`docs/DESIGN_V4.md`. Step 1 is built: `docs/checklists/step-1.md` says how to play and test it in Studio.

## Setup

1. Install [Rokit](https://github.com/rojo-rbx/rokit), then run `rokit install` in this folder
   (or `scripts/install-tools.sh`, which drops the same pinned tools into `.tools/bin`).
2. `wally install`: fetches packages into `Packages/` (Fusion).
3. `rojo serve`, then connect from the Rojo plugin in Studio. Or build a place file:
   `rojo build -o build/RotShift.rbxl`.

## Checks

```
scripts/check.sh        # StyLua check, Selene, Rojo build, luau-lsp strict type-check, unit tests
scripts/check.sh --fix  # same, but formats with StyLua first
```

CI (`.github/workflows/ci.yml`) runs the same script on every push.

`tests/Server.spec.luau` and `tests/Client.spec.luau` run the real server and the real client (Fusion screens included)
on a small stand-in for the engine (`tests/FakeEngine.luau`). They cover the rules and the screens, not physics,
rendering or DataStores.

## Previews

Pictures made from the game's own code, without Studio (`npm ci` in `tools/preview` once):

```
lune run tools/preview/world.luau > build/world.json && node tools/preview/world.mjs build/world.json assets/previews

lune run tools/preview/ui.luau > build/ui.json
lune run tools/preview/portraits.luau > build/portraits.json
node tools/preview/world.mjs build/portraits.json build/portraits build/portraits-shots.json
node tools/preview/ui.mjs build/ui.json assets/previews
```

## Layout

```
src/
  server/   init.server.luau (bootstrap), Services/, Vendor/ProfileStore
  client/   init.client.luau (bootstrap), Controllers/, UI/
  shared/   Config/ (all tunables), Types/, Util/, Remotes/, Data/ (save template + migrations)
assets/     mockups/ (approved designs), previews/ (pictures of the built game)
tests/      *.spec.luau, run under Lune (`lune run tests/run.luau`, or `lune run tests/run.luau World` for one)
tools/      preview and mockup renderers
```

## Conventions

- `--!strict` in every file.
- Every balance number lives in `src/shared/Config/`. `Config/Validate.luau` checks it at boot and in tests.
- The server decides everything. Clients only send intents through `Remotes`. Every client→server remote
  declares an argument Guard and a rate limit.
- Pure logic goes in `src/shared` with string requires (`require("./X")`) so the tests can load it.
  Server and client code require shared modules by instance (`require(ReplicatedStorage.Shared.Config)`).

See `DECISIONS.md` for the reasoning behind these choices and `CHANGELOG.md` for progress.
