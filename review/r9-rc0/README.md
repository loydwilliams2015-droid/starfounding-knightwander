# SK R9 RC0 — Celestial route exercise
**2026-12-19 | Internal engineering review only | Not the release candidate**

A small additive native Godot experiment for the January 2 demo-release goal. It uses the exact public S33 QA prototype, NOT the unavailable private STAR07A game. It neither replaces the incumbent nor redistributes its reference sprites. The QA prototype has four parallax layers, not the canon's six-layer architecture. Reference sprite approval and provenance remain open; SK-D01.01 remains deferred.

## Setup (Linux desktop)
1. Download [SK_SCALE_0_3_S33_patch.zip](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip) using Download raw file. Expected SHA-256: `5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283`.
2. Extract this overlay ZIP into a separate directory. Do not extract over the game.
3. With Python 3 and standard Godot 4.7.2 (ed1daf0bf) on a graphical desktop, run from the extracted directory:

```bash
bash start_review.sh /path/to/SK_SCALE_0_3_S33_patch.zip /path/to/Godot_v4.7.2-stable_linux.x86_64
```

The script creates an isolated temporary project, verifies the source and imports assets before launching the review scene. Alternatively:

```bash
python3 assemble.py /path/to/SK_SCALE_0_3_S33_patch.zip RC0_route_work
godot --headless --path RC0_route_work --editor --import
godot --path RC0_route_work res://rc0/route.tscn
python3 assemble.py /path/to/SK_SCALE_0_3_S33_patch.zip RC0_route_work --verify
```

A/D move, Ctrl crouch under the low arch, Space jump, E activate the shrine nearby after collecting all eight marks, R restart. Session only: no production saves. The included route plan is a schematic, not a gameplay screenshot.

## Evidence
Godot 4.7.2 native headless: 42/42 route and state checks; 12/12 recovery/fault checks; 321/321 inherited regression checks (seven suites). Total 375/375. Continuous input traversal collected 8/8 marks and completed the shrine in 1,076 physics ticks (17.93 seconds simulated at 60 Hz). The fault suite injects positions deliberately; the route test does not teleport. All 172 original archive members remained unchanged after verification. Original player, controller, camera and parallax source remain unedited.

No graphical human playtest, target-hardware performance, packaging/export for players, or rights clearance has been obtained. The exercise is shorter than the envisioned actual demo and is not representative of its full quality, persistence or content.

## Source custody
Public snapshot: dfed621262c307aae3af91a7c10e1b2acc1aa19d. The supplied ART07B evidence kit is test tooling, not the private game. Private archive required: SK_R8_STAR07A_private_demo.zip, expected SHA-256 23aaeb3546c6d286085ffe22ad035f060de3335b8d00b79f40c77a8f24c0d6ed (16,448,416 bytes, 532 entries). Revalidate on receipt before any integration.
