#!/usr/bin/env bash
# Starfounding Knightwander: diagnostic for an extracted Godot project.
# Does not modify the selected project or the player's existing save data.
set -euo pipefail
usage() { echo 'Usage: bash sk_linux_launch_probe.sh PROJECT_FOLDER GODOT_EXECUTABLE [--headless-only]' >&2; exit 64; }
(( $# == 2 || $# == 3 )) || usage
mode=${3:-}
[[ -z "$mode" || "$mode" == --headless-only ]] || usage
[[ -d "$1" ]] || { echo 'Select an extracted project folder, not a ZIP.' >&2; exit 66; }
root=$(realpath -- "$1")
godot=$(command -v -- "$2") || { echo 'Godot executable not found or not executable.' >&2; exit 69; }
godot=$(realpath -- "$godot")
mapfile -d '' -t projects < <(find "$root" -maxdepth 4 -name .godot -prune -o -type f -name project.godot -print0)
(( ${#projects[@]} == 1 )) || { echo "Expected exactly one project.godot; found ${#projects[@]}. Select the game folder itself." >&2; exit 66; }
root=$(dirname -- "${projects[0]}")
logdir=$(mktemp -d "$PWD/sk-launch-logs.XXXXXXXX")
tempdir=$(mktemp -d)
trap 'rm -rf -- "$tempdir"' EXIT
printf 'Logs: %s\n' "$logdir"
run() {
  local name=$1; shift
  local rc=0
  "$@" > "$logdir/$name.log" 2>&1 || rc=$?
  printf '%s=%s\n' "$name" "$rc" | tee -a "$logdir/result.txt"
  return "$rc"
}
mkdir "$tempdir/project"
cp -a -- "$root/." "$tempdir/project/"
rm -rf -- "$tempdir/project/.godot"
export XDG_CACHE_HOME="$tempdir/cache" XDG_DATA_HOME="$tempdir/data" XDG_CONFIG_HOME="$tempdir/config" XDG_STATE_HOME="$tempdir/state"
mkdir -p "$XDG_CACHE_HOME" "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_STATE_HOME"
run version timeout 15 "$godot" --version || exit $?
grep -q '^4\.7\.2\.stable\.' "$logdir/version.log" || { echo 'T00 reference engine is Godot 4.7.2 stable. See version.log.' >&2; exit 65; }
run import timeout 120 "$godot" --headless --path "$tempdir/project" --editor --import || exit $?
if grep -Eq '^((SCRIPT |PARSE )?ERROR:|Failed to load)' "$logdir/import.log"; then echo 'Import error. See import.log.' >&2; exit 65; fi
run headless timeout 30 "$godot" --headless --path "$tempdir/project" --quit-after 60 || exit $?
if grep -Eq '^((SCRIPT |PARSE )?ERROR:|Failed to load)' "$logdir/headless.log"; then echo 'Scene error. See headless.log.' >&2; exit 65; fi
[[ "$mode" != --headless-only ]] || exit 0
if [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
  echo 'desktop=not_tested_no_display' | tee -a "$logdir/result.txt"
  exit 69
fi
echo 'A game window should open. Close it to finish the probe.'
run desktop "$godot" --path "$tempdir/project" || exit $?
if grep -Eq '^((SCRIPT |PARSE )?ERROR:|Failed to load)' "$logdir/desktop.log"; then echo 'Desktop launch error. See desktop.log.' >&2; exit 65; fi
echo 'Process exited cleanly. Visible gameplay requires your observation.'
