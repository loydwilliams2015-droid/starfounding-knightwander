#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
 echo "Usage: bash START_RECONSTRUCTED.sh /path/to/repository.zip [/path/to/Godot]" >&2; exit 2
fi
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$(realpath "$1")"
godot_bin="${2:-godot}"
if [[ "$godot_bin" == *"/"* ]]; then godot_bin="$(realpath "$godot_bin")"; fi
version="$("$godot_bin" --version)"
[[ "$version" == "4.7.2.stable.official.ed1daf0bf"* ]] || { echo "Expected standard Godot 4.7.2 ed1daf0bf; got $version" >&2; exit 1; }
if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then echo "Graphical desktop required for play." >&2; exit 3; fi
project="$(mktemp -d -t sk-rebuild-rc2.XXXXXXXX)/project"
python3 "$base/assemble.py" "$src" "$project"
"$godot_bin" --headless --path "$project" --editor --import
echo "Reconstructed expedition project: $project"
"$godot_bin" --path "$project" res://rebuild/expedition.tscn
python3 "$base/assemble.py" "$src" "$project" --verify
