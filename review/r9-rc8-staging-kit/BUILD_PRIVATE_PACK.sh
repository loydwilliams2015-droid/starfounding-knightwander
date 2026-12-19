#!/usr/bin/env bash
set -euo pipefail
[[ $# -eq 3 ]] || { echo "Usage: bash BUILD_PRIVATE_PACK.sh S33.zip /absolute/new/output-dir /path/to/Godot";exit 2; }
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$(realpath "$1")";out="$(realpath -m "$2")";godot_bin="$3"
[[ ! -e "$out" ]] || { echo 'Output must be new';exit 2; }
if [[ "$godot_bin" == */* ]];then godot_bin="$(realpath "$godot_bin")";fi
[[ "$("$godot_bin" --version)" == 4.7.2.stable.official.ed1daf0bf* ]] || { echo 'Expected exact standard Godot 4.7.2';exit 2; }
mkdir -p "$out/logs" "$out/empty"
python3 "$base/stage_private.py" "$src" "$out/stage" > "$out/logs/stage.log" 2>&1
"$godot_bin" --headless --path "$out/stage" --editor --import > "$out/logs/import.log" 2>&1
pack="$out/Starfounding_Knightwander_RC8.pck"
"$godot_bin" --headless --path "$out/stage" --export-pack "Linux Private Staging" "$pack" > "$out/logs/export.log" 2>&1
[[ -s "$pack" ]] || { echo 'No pack produced';exit 1; }
(cd "$out/empty" && "$godot_bin" --headless --main-pack "$pack" --quit-after 60) > "$out/logs/boot.log" 2>&1
(cd "$out/empty" && "$godot_bin" --headless --main-pack "$pack" --script "$base/pack_inventory_probe.gd") > "$out/logs/inventory.log" 2>&1
(cd "$out/empty" && "$godot_bin" --headless --fixed-fps 60 --main-pack "$pack" --script "$base/route_probe.gd" -- trace "$out/route_smoke" 16:9 0) > "$out/logs/route.log" 2>&1
if grep -qE 'ERROR:|WARNING:|FAIL:' "$out/logs/"*.log;then echo 'Inspect logs; warnings/errors detected';exit 1;fi
sha256sum "$pack"
echo "Private pack built and headless tested; not a standalone executable or public release."
echo "Launch from desktop: $godot_bin --main-pack \"$pack\""
