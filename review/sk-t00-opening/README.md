# T00 opening traversal and Linux launch review — 20 Dec 2026

R7-M05E is the visual and production baseline. ART36 is the separate mechanical reference. Dot's historical placement QA is retained as evidence only. This kit contains tests, diagnostics and a reproducible HUD-only patch. It includes no private game artwork or full game.

## Rebuild and launch

Download the original private R7-M05E archive from your own files. Preserve it unchanged. In a terminal inside the extracted review kit:

```bash
export GODOT_BIN="/absolute/path/to/Godot_v4.7.2-stable_linux.x86_64"
archive="/absolute/path/to/SK_R7_M05E_private_demo_candidate.zip"
python3 review.py "$archive" --mode pack --output rebuilt
python3 review.py "$archive" --mode original
python3 review.py "$archive" --mode play
```

The rebuild checks the exact original archive SHA-256. It generates SK_T00_R7_HUD_private.zip. For the Linux window issue, extract that game ZIP and run the following command, using its actual project folder.

```bash
bash sk_linux_launch_probe.sh "/path/to/extracted/game" "$GODOT_BIN"
```

This records the engine version, import, 60-frame headless launch and desktop process result in a new logs folder. A visible window must still be observed by a person. The source and normal saves stay untouched.

## Reproduce opening collision tests

```bash
python3 run_opening.py "$archive" --art36 "/path/to/ART36.zip" --output opening-evidence
python3 review.py "$archive" --mode check --output paired-controls
python3 review.py "$archive" --mode capture --output desktop-pictures
```

ART36 is optional. Choose fresh output directory names each time. Capture mode requires a graphical session and requests 10 sample frames each at 960×540, 960×720 and 1260×540. Review motion and framing with a human playtest; the headless checks cannot show graphical continuity.

## First ledge: physical evidence

Ground top y=482; ledge top y=404 and bottom y=426. The 56-unit clearance is smaller than the standing collider height of 67. Crouching reduces that collider to 37.52 units. At 60 physics ticks per second, holding S+D from spawn yields a collision-free underpass and one collected star. A held double jump (Space held 20 ticks, released 2, then held 19) clears the ledge starting at all four trial delays (0, 8, 16, 24 ticks). Short double jumps and all tested single jumps stop on the left face. The original and HUD candidate show identical movement. ART36 reproduces the same crossing pattern with a slightly wider first ledge.

This is a deliberate route-choice question to review. The original design permits a low-clearance route and an elevated route, but the controls need to be discoverable and the opening should not feel jammed. First test the two routes manually. If both are visually readable and comfortable, explain them in a concise contextual cue. If the requirement is an ordinary single-jump opening, test a local ledge height or approach change in a separate comparison after visual approval. Preserve jump timing, art, all later platforms and collectible constraints pending evidence.

## Visual continuity gate

Confirm original village panorama and near forest, original knight standing/crouch/cast poses, world colors, platform silhouettes and HUD-only plum/gold. Compare actual same-scene frames and traversal. Active knight reference PNGs are 64×128; no literal 32×64 PNG was found in the R7 assets. SK-D01.01 remains deferred. Do not rescale or generate substitutes. The enemy and animated joint upgrades are outstanding. Check their sources after visual approval. No production integration of the historical placement patch at this stage.
