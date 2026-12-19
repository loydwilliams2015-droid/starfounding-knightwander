#!/usr/bin/env bash
set -euo pipefail
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
godot_bin="${1:-godot}"
if [[ "$godot_bin" == */* ]]; then godot_bin="$(realpath "$godot_bin")"; fi
command -v "$godot_bin" >/dev/null || { echo 'BLOCKED: Godot executable missing'; exit 2; }
version="$("$godot_bin" --version)"
echo "Godot: $version"
[[ "$version" == 4.7.2.stable.official.ed1daf0bf* ]] || { echo 'BLOCKED: expected exact standard Godot 4.7.2';exit 2; }
echo "X11 DISPLAY set: $([[ -n ${DISPLAY:-} ]] && echo yes || echo no)"
echo "Wayland WAYLAND_DISPLAY set: $([[ -n ${WAYLAND_DISPLAY:-} ]] && echo yes || echo no)"
[[ -d /dev/dri ]] && echo 'DRI device directory present' || echo 'DRI device directory absent (software rendering may still work)'
if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
 echo 'BLOCKED: run from a terminal in an active, authorized graphical desktop session.'
 exit 3
fi
command -v timeout >/dev/null || { echo 'BLOCKED: timeout command unavailable';exit 2; }
p="$(mktemp -d -t sk-rc6-probe.XXXXXXXX)"
trap 'rm -rf -- "$p"' EXIT
cp "$base/probe/"{project.godot,probe.gd} "$p/"
# Actual rendered color readback, with a bounded wait; no fake screenshots.
timeout 25s "$godot_bin" --path "$p" --rendering-method gl_compatibility --audio-driver Dummy --script res://probe.gd
echo 'PASS: Godot desktop framebuffer readback. This is not game visual certification.'
