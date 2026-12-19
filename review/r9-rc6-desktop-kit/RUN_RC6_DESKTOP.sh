#!/usr/bin/env bash
set -euo pipefail
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ $# -ge 3 && $# -le 4 ]] || { echo 'Usage: bash RUN_RC6_DESKTOP.sh S33.zip /absolute/new/evidence-directory /path/to/Godot [capture|profile|all]';exit 2; }
src="$(realpath "$1")";out="$(realpath -m "$2")";godot_bin="$3";task="${4:-all}"
[[ ! -e "$out" ]] || { echo 'Output directory must not exist';exit 2; }
[[ "$task" == capture || "$task" == profile || "$task" == all ]] || exit 2
if [[ "$godot_bin" == */* ]]; then godot_bin="$(realpath "$godot_bin")"; fi
bash "$base/CHECK_GRAPHICS.sh" "$godot_bin"
work="$(mktemp -d -t sk-rc6-overlay.XXXXXXXX)"
trap 'rm -rf -- "$work"' EXIT
python3 "$base/verify_incumbent.py" "$base/SK_R9_REBUILD_RC5.zip" "$work/rc5"
bash "$work/rc5/RUN_DESKTOP_REVIEW.sh" "$src" "$out" "$godot_bin" "$task"
python3 "$base/verify_desktop_evidence.py" "$out" "$task"
echo 'Return the evidence folder privately; it may contain reference sprite imagery.'
