#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
 echo "Usage: bash run_checks.sh /path/to/S33.zip /new/output/directory [/path/to/godot]" >&2
 exit 2
fi
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$(realpath "$1")"
out="$(realpath -m "$2")"
godot_bin="${3:-godot}"
if [[ "$godot_bin" == *"/"* ]]; then godot_bin="$(realpath "$godot_bin")"; fi
version="$("$godot_bin" --version)"
[[ "$version" == "4.7.2.stable.official.ed1daf0bf"* ]] || { echo "Expected Godot 4.7.2 ed1daf0bf" >&2; exit 1; }
python3 "$base/assemble.py" "$src" "$out"
"$godot_bin" --headless --path "$out" --editor --import
for suite in s23_input_art_test s27_motion_test s28_input_camera_test s29_traversal_test s30_vertical_camera_test s31_transition_repeat_test s32_camera_ownership_test; do
 "$godot_bin" --headless --fixed-fps 60 --path "$out" --script "res://tests/$suite.gd"
done
for scope in rc0 rc1; do
 for suite in route_test route_fault_test; do
  "$godot_bin" --headless --fixed-fps 60 --path "$out" --script "res://$scope/tests/$suite.gd"
 done
done
"$godot_bin" --headless --fixed-fps 60 --path "$out" --script res://rc1/tests/presentation_test.gd
for suite in expedition_test recovery_test; do
 "$godot_bin" --headless --fixed-fps 60 --path "$out" --script "res://rebuild/tests/$suite.gd"
done
for suite in combat_route_test combat_fault_test; do
 "$godot_bin" --headless --fixed-fps 60 --path "$out" --script "res://rc3/tests/$suite.gd"
done
save_test_dir="$(mktemp -d -t sk-rc3-save-test.XXXXXXXX)"
trap 'rm -rf -- "$save_test_dir"' EXIT
XDG_DATA_HOME="$save_test_dir" SK_RC3_TEST_DATA_HOME="$save_test_dir" "$godot_bin" --headless --fixed-fps 60 --path "$out" --script res://rc3/tests/save_input_test.gd
python3 "$base/assemble.py" "$src" "$out" --verify
