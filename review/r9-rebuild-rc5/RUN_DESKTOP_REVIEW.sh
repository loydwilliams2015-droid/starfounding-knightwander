#!/usr/bin/env bash
set -euo pipefail
if [[ $# -lt 3 || $# -gt 4 ]]; then
 echo 'Usage: bash RUN_DESKTOP_REVIEW.sh /path/to/S33.zip /absolute/new/evidence-directory /path/to/Godot [capture|profile|all]' >&2
 exit 2
fi
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$(realpath "$1")"; out="$(realpath -m "$2")"; godot_bin="$3"; task="${4:-all}"
if [[ "$godot_bin" == */* ]]; then godot_bin="$(realpath "$godot_bin")"; fi
[[ "$task" == capture || "$task" == profile || "$task" == all ]] || exit 2
[[ ! -e "$out" ]] || { echo "Output must not already exist: $out" >&2; exit 2; }
[[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]] || { echo 'Real graphical desktop required; no evidence fabricated.' >&2; exit 3; }
version="$("$godot_bin" --version)"
[[ "$version" == 4.7.2.stable.official.ed1daf0bf* ]] || { echo "Wrong Godot version: $version" >&2; exit 1; }
mkdir -p "$out"
project="$(mktemp -d -t sk-rc5-review.XXXXXXXX)/project"
python3 "$base/assemble.py" "$src" "$project"
"$godot_bin" --headless --path "$project" --editor --import > "$out/import.log" 2>&1
if [[ "$task" == capture || "$task" == all ]]; then
 # Three ratios plus economy and flat at 16:9 = up to 35 genuine engine images.
 for combo in "4:3 0" "16:9 0" "21:9 0" "16:9 1" "16:9 2"; do
  read -r ratio mode <<< "$combo"
  name="route_${ratio//:/}_$mode"
  "$godot_bin" --audio-driver Dummy --fixed-fps 60 --path "$project" --script res://rc5/tests/route_review.gd -- capture "$out/$name" "$ratio" "$mode" > "$out/$name.log" 2>&1
 done
fi
if [[ "$task" == profile || "$task" == all ]]; then
 for trial in 1 2 3; do
  "$godot_bin" --audio-driver Dummy --path "$project" --script res://rc5/tests/desktop_profile.gd -- profile "$out/profile_$trial" > "$out/profile_$trial.log" 2>&1
 done
fi
python3 "$base/assemble.py" "$src" "$project" --verify
echo "Desktop evidence: $out"
echo "Review scene: $project (run without Dummy audio separately for listening)"
