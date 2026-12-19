#!/usr/bin/env bash
set -euo pipefail
[[ $# -eq 4 ]] || { echo "Usage: bash RUN_PACK_REVIEW.sh /path/to/pack.pck /absolute/new/output /path/to/Godot trace|capture";exit 2; }
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pack="$(realpath "$1")";out="$(realpath -m "$2")";godot_bin="$3";task="$4"
if [[ "$godot_bin" == */* ]];then godot_bin="$(realpath "$godot_bin")";fi
[[ "$task" == trace || "$task" == capture ]] || exit 2
[[ ! -e "$out" ]] || { echo 'Output must be new';exit 2; }
if [[ "$task" == capture && -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]];then echo 'Graphical desktop required; no fake screenshots';exit 3;fi
[[ "$("$godot_bin" --version)" == 4.7.2.stable.official.ed1daf0bf* ]] || exit 2
mkdir -p "$out/empty"
args=();[[ "$task" == trace ]] && args+=(--headless)
for ratio in 4:3 16:9 21:9;do
 for mode in 0 1 2;do
  name="route_${ratio//:/}_$mode"
  (cd "$out/empty" && "$godot_bin" "${args[@]}" --audio-driver Dummy --fixed-fps 60 --main-pack "$pack" --script "$base/route_probe.gd" -- "$task" "$out/$name" "$ratio" "$mode") > "$out/$name.log" 2>&1
 done
done
echo "Private $task evidence at $out"
