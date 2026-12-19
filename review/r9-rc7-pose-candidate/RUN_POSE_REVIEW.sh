#!/usr/bin/env bash
set -euo pipefail
[[ $# == 3 ]] || { echo "Usage: bash RUN_POSE_REVIEW.sh S33.zip /absolute/new/output /path/to/Godot";exit 2; }
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$(realpath "$1")";out="$(realpath -m "$2")";godot_bin="$3"
if [[ "$godot_bin" == */* ]];then godot_bin="$(realpath "$godot_bin")";fi
[[ ! -e "$out" ]] || { echo 'Output already exists';exit 2; }
[[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]] || { echo 'Graphical display required; no fake gameplay screenshots.';exit 3; }
[[ "$("$godot_bin" --version)" == 4.7.2.stable.official.ed1daf0bf* ]] || exit 2
project="$(mktemp -d -t sk-rc7-review.XXXXXXXX)/project"
python3 "$base/assemble.py" "$src" "$project"
mkdir "$out"
"$godot_bin" --headless --path "$project" --editor --import > "$out/import.log" 2>&1
for ratio in 4:3 16:9 21:9;do
 name="route_${ratio//:/}_0"
 "$godot_bin" --audio-driver Dummy --fixed-fps 60 --path "$project" --script res://rc7/tests/route_review.gd -- capture "$out/$name" "$ratio" 0 > "$out/$name.log" 2>&1
done
python3 "$base/assemble.py" "$src" "$project" --verify
echo "Candidate review evidence: $out; assembled project: $project. Private review only."
