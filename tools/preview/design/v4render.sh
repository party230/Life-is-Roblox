#!/usr/bin/env bash
# Rebuilds every v4 design render (three browsers in parallel). Usage: bash tools/preview/design/v4render.sh [shot-name ...]
set -euo pipefail
cd "$(dirname "$0")/../../.."
export PATH="$PWD/.tools/bin:$PATH"
D=tools/preview/design
mkdir -p build/shots
lune run $D/v4map.luau battle > build/v4.json & battle=$!
lune run $D/v4map.luau boss > build/v4boss.json & boss=$!
lune run $D/v4map.luau idle > build/v4idle.json & idle=$!
wait "$battle"
wait "$boss"
wait "$idle"
node -e '
const fs = require("fs");
const [names, D] = [process.argv.slice(2), process.argv[1]];
const pick = (f) => JSON.parse(fs.readFileSync(f)).filter((s) => !names.length || names.includes(s.name));
const all = pick(D + "/v4-shots.json");
const ui = pick(D + "/v4-ui-shots.json");
for (let k = 0; k < 3; k++) fs.writeFileSync(`build/shots/${k}.json`, JSON.stringify(all.filter((_, i) => i % 3 === k)));
fs.writeFileSync("build/shots/ui.json", JSON.stringify(ui));
fs.writeFileSync("build/shots/boss.json", JSON.stringify(pick(D + "/v4-boss-shots.json")));
' "$D" "$@"
pids=()
for k in 0 1 2; do node tools/preview/world.mjs build/v4.json assets/mockups/v4 build/shots/$k.json & pids+=($!); done
node tools/preview/world.mjs build/v4idle.json tools/mockups/v4/art build/shots/ui.json & pids+=($!)
node tools/preview/world.mjs build/v4boss.json assets/mockups/v4 build/shots/boss.json & pids+=($!)
for p in "${pids[@]}"; do wait "$p"; done
