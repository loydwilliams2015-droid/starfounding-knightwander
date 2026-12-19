# Starfounding Knightwander — R9 REBUILD RC3
**December 19, 2026 — reconstructed celestial expedition, internal engineering candidate.**

RC3 extends the exact RC2 source with a separate combat scene. It does not restore STAR07A. The repository ZIP previously supplied by the owner contains the exact S33 QA anchor; the unresolved S33 reference sprites are assembled locally, never bundled here. SK-D01.01 remains deferred. All 27 RC0/RC1/RC2 source and asset members remain byte-identical.

## Linux play

Extract this ZIP into its own directory. You need only your exact previously supplied repository archive and standard Godot 4.7.2 ed1daf0bf, plus Python 3. From this extracted folder:

```bash
bash START_RECONSTRUCTED.sh "/path/to/starfounding-knightwander-main (2).zip" /path/to/Godot_v4.7.2-stable_linux.x86_64
```

If the exact repository ZIP is missing, use [SK_SCALE_0_3_S33_patch.zip](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip) (Download raw file). The launcher accepts either. Exact repository SHA-256: 03ceb5d00369fe4d6c2bd67bf8ac2d4d9024f0d4350b7599e064b62b62f11d3b; nested S33: 5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283. Earlier RC ZIPs are not needed separately. For a persistent local assembly:

```bash
python3 assemble.py "/path/to/starfounding-knightwander-main (2).zip" SK_RC3_work
godot --headless --path SK_RC3_work --editor --import
godot --path SK_RC3_work res://rc3/expedition.tscn
```

The default project scene remains S33; the launcher explicitly starts RC3 so the source can remain exact.

## Gameplay
- A/D (or arrows): move; Ctrl/Down crouch; Space jump. **K: cast the star bolt in the current facing direction.** Two valid hits dispel each guardian. Bolts travel up to 460 units, 510 units/s at native physics cadence, cooldown 18 ticks at 60 Hz; maximum four live bolts. Solids block a centerline cast. Guardians patrol within ±36 units of their fixed anchors; their AABBs cause contact damage but are not traversal blockers.
- Three health; 54-tick contact immunity. Third hit returns to last solved shrine (or start) with full health. Marks, completed shrines, and dispelled guardians retained. Living guardian partial HP and bolts reset on recovery. Guard HP point indicators, contrasting active/completed shapes and textual HUD cues are independent of color.
- Six stars and each district guardian required before its shrine. E nearby: solve three-symbol constellation, using 1 Sun / 2 Star / 3 Moon. Escape closes encounter; I shows inventory.
- P saves; L loads; R replays; M reduces decorative motion and camera anticipation while functional patrols continue. RC3 uses a separate new save namespace; RC2 and STAR07A saves aren't interpreted. Save preserves marks, sequential seals, dispelled guardians, derived score. Resume restores checkpoint with full player health, living guardian HP reset, and no active bolt/puzzle. It does not promise power-loss or concurrent-writer durability.
- Completion: three districts, six nominal 960-unit screen widths, 18 stars, 3 guardians and 3 seals; 630 max score. The 5,760-unit route is curated rather than generated.

## Evidence
Native Godot 4.7.2: inherited S33 321; RC0 54; RC1 104; RC2 94; RC3 route 76; RC3 fault suite 42; RC3 real save/load key 8; total 699 passing assertions across rerun overlapping suites. Route test completed all 18 physical marks, all 3 guardians by actual K input (six valid cast hits), all 3 puzzles, 630 score, health 3/3, 2,291 simulated physics ticks (38.18 s at 60Hz). Separate tests inject position/collision fixtures deliberately for failure paths: solid occlusion, left-facing cast, cooldown and range, damage/immunity, recovery, reward idempotency, malformed saves, and isolated real P/L keys. Rerun:
```bash
bash run_checks.sh "/path/to/starfounding-knightwander-main (2).zip" SK_RC3_test /path/to/Godot_v4.7.2-stable_linux.x86_64
```
The P/L input test runs under a unique temporary XDG data directory and refuses a nonisolated path. All evidence logs are included under evidence/. The PNG review sheet renders the original newly authored vector assets and schematic locations; it is not a gameplay screenshot.

## Scope and gates
Original QA/S33 movement, pose architecture, collision, camera and RC2 six-stratum decorative implementation retained. New combat is simple sentinel patrols, not a recovered STAR07A enemy swarm or advanced AI. No auto-save, complex projectile shape, elaborate enemy animation/AI, soundtrack, export, target GPU or human graphical certification. Human and redistribution acceptance remain outstanding; use local source assets only. The January 2 demo release target is conditional on those gates. No main/older review branch changes.
