# Starfounding Knightwander — R9 REBUILD RC5
**December 19, 2026 — protected viewport and desktop review candidate.**

This is an additive reconstruction from validated S33 + RC0–RC4, not restored STAR07A. All 53 inherited overlay source/asset files remain exact; source sprite architecture SK-D01.01 remains deferred. The source archive is assembled locally, not bundled or redistributed. Gameplay state, physics, combat, save format, parallax tiers, material maps and audio remain RC4-compatible.

## Play
Extract this overlay into a new directory. Requires Python 3 and standard Godot 4.7.2 ed1daf0bf. Use the supplied exact S33 archive:

```bash
bash START_RECONSTRUCTED.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```

[Exact S33 ZIP](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip), SHA-256 `5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283`. The launcher accepts the exact earlier repository archive containing S33 as well (SHA-256 `03ceb5d00369fe4d6c2bd67bf8ac2d4d9024f0d4350b7599e064b62b62f11d3b`). No other overlays required. It explicitly starts RC5; the base default scene retains S33. 

A/D or arrows move; Ctrl/Down crouch; Space jump; K cast; E shrine; 1 Sun / 2 Star / 3 Moon; Esc closes; I inventory; P/L save/load; R replay; M reduced motion; Q quality; U sound. Recover six stars and dispel the district guardian before solving each shrine. Three districts, 18 stars, 3 guardians, 3 constellations, maximum score 630. The existing RC3 save slot/format is retained. Replay resets transient presentation and expedition state. 

## RC5 framing
| Requested aspect | Native requested window | Protected logical viewport |
| --- | --- | --- |
| 4:3 | 960 × 720 | 720 × 540 |
| 16:9 | 1280 × 720 | 960 × 540 |
| 21:9 | 1680 × 720 | 1260 × 540 |
| Narrow/portrait | 540 × 720 fixture | 720 × 540 protected minimum |

Window stretch uses KEEP_HEIGHT with a 720 × 540 minimum logical canvas. Wider windows expose additional horizontal world, not a different zoom. Narrower windows protect the minimum logical canvas (actual bars/display composition not yet witnessed). The 120-unit standing body is 22.22% of protected height; source sprite geometry and scale are unchanged. The compact HUD uses two control lines, separate quality/status row, cached logical text fit and max width 700. The HUD remains independent of camera, progression and quality.

## Screenshots and performance
**No genuine RC5 engine screenshots captured in the remote environment.** The X server could not start; the environment denies the local display socket, and there is no hardware GPU device. Both graphical capture and profile reject headless execution and do not create misleading PNGs or timing data. 

The separate visual evidence package provides these PNGs:
- `RC5_runtime_route_review.png`: seven native headless runtime-state diagrams, not screenshots. Geometry, camera transformation, functional marker states, light pool positions and HUD text are exported by the actual route. No reference sprite pixels, parallax, surface shading or light rendering.
- `RC5_aspect_review.png`: same constellation moment at 4:3, 16:9 and 21:9, same scale.
- `RC4_material_audio_review.png`: prior material / waveform asset sheet, not a game screenshot.

### Genuine desktop collector
Run on your graphical Linux desktop, with an absolute output path that does not yet exist:

```bash
bash RUN_DESKTOP_REVIEW.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" "$HOME/SK_RC5_desktop_evidence" "/path/to/Godot_v4.7.2-stable_linux.x86_64" capture
```

The collector runs a real input-driven route in the rendered engine: seven milestones in each of three Standard aspect ratios plus Economy and Flat at 16:9, for up to 35 actual PNGs. Each snapshot is frozen for a draw; records include checks, actual logical sizes, image dimensions, image SHA-256 and sampled color diversity. Refuses headless use. Fixed-FPS capture is not a performance test. The graphical path is prepared but not verified in this environment; it may require adjustments for window manager/renderer behavior. Capture output contains locally assembled reference sprites; keep it private until rights are cleared.

Replace `capture` with `profile` to perform three repeated 1280 × 720 Standard/Economy/Flat fixture samples, each 300 frame intervals after 60 warmup frames. These are end-to-end process/frame intervals, not isolated GPU timings. Use `all` for both. The collector uses Dummy audio to isolate evidence; launch normally for actual listening.

## Test reproducibility
```bash
bash run_checks.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" SK_RC5_test "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```

**Final source result: 2,635/2,635 passing assertions across 31 overlapping suites.** The native run contains the incumbent regression (1,031 assertions), nine RC5 ratio/tier routes (167 each), and a live resize framing suite (101). Routes are input/physics driven; trace milestones include a stop in the first crouch arch, hence 2,294 simulated ticks instead of RC4's 2,293. All three tiers preserve 18 marks, three defeated guardians, three solved shrines and score 630. The resize suite includes intentional stationary and shrine fixtures, verifies actual R replay and restores incumbent stretch policy on exit. Capture checks are extra graphical-only checks, not included in headless totals. `render_runtime_review.py` regenerates diagrams from the JSON traces using Pillow, without reference sprites.

## Public demo gate
See `RC5_RELEASE_CHECKLIST.md`. Headless and numerical text-fit success are not substitutes for graphical readability, audible sound, human enjoyment, target hardware profiling, redistribution clearance or a tested standalone export. January 2, 2027 remains a conditional demo goal; no public launch or promotional campaign certification.
