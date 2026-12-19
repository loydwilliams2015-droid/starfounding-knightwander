# Starfounding Knightwander — R9 REBUILD RC2
**December 19, 2026 — reconstructed playable source candidate; internal testing only.**

The owner identified starfounding-knightwander-main (2).zip as the most recent available archive and authorized reconstruction. It contains 164 ZIP entries (including directories), commit dfed621262c307aae3af91a7c10e1b2acc1aa19d, documentation/QA source and an exact embedded S33 project. It does **not** contain STAR07A. We treat it as the recovery baseline, not a restoration of the old demo. This package does not bundle the unresolved S33 reference artwork. It assembles the source supplied by the owner locally, preserving all 172 S33 members. The new scene is separate; original QA remains the default project scene and is never modified by the assembler.

## Run on Linux
Extract this ZIP into a new folder. Keep the repository ZIP you already supplied. Install standard Godot 4.7.2 (ed1daf0bf) and Python 3. From this extracted folder:

```bash
bash START_RECONSTRUCTED.sh "/path/to/starfounding-knightwander-main (2).zip" /path/to/Godot_v4.7.2-stable_linux.x86_64
```

If you no longer have the repository ZIP, download the exact [SK_SCALE_0_3_S33_patch.zip](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip) (Download raw file) instead. The same command accepts it. Checksums: repository 03ceb5d00369fe4d6c2bd67bf8ac2d4d9024f0d4350b7599e064b62b62f11d3b; S33 5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283. If a repository ZIP has been regenerated and its exact hash changes, use the exact S33 archive instead. RC0 and RC1 ZIPs are not required separately.

For a local project:
```bash
python3 assemble.py "/path/to/starfounding-knightwander-main (2).zip" SK_REBUILD_work
godot --headless --editor --import --path SK_REBUILD_work
godot --path SK_REBUILD_work res://rebuild/expedition.tscn
```

## Play
- A/D or arrows: move; Ctrl/Down: crouch under arches; Space: jump.
- I: district star inventory; E: nearby shrine. Read the clue, then use 1=Sun, 2=Star, 3=Moon. Wrong sequence resets the puzzle, never removes stars. Esc closes an encounter.
- P: explicitly save; L: resume the new recovery slot from last solved shrine. The new slot does not interpret legacy STAR07A saves. R starts a fresh session without deleting the saved file. M toggles reduced parallax motion and camera anticipation.
- Collect six marks per district and restore all three constellations. Consequences and score are derived from the ledger. Backtracking is allowed. The six screen-width route is authored, not procedural. There are 18 stars; the maximum score is 480.

## Recovered and new
- Exact S33 movement, pose/scale (120px standing collider, nominal 22.2% of 540), and camera ownership retained. Original four QA parallax layers remain intact on source disk. Reconstruction scene hides those QA mattes and adds six original, repeating semantic strata, with plum chromatic treatment. The runtime retains the exact reference sprite/pose resources supplied locally; no sprite artwork is redistributed in this ZIP, and SK-D01.01 remains deferred.
- Original RC0 and RC1 source files preserved; their original scenes remain available. Three exact ART05 candidate motifs plus original RC0 mark are reused. R2 deterministic generator is included byte-exact for future use, not used for this curated route or treated as native passage certification.
- New three-district authored world, four air marks, three low arches, three constellation logic encounters, score and explicit save/resume. Fall and resume preserve marks and return to a solved shrine or start. New save JSON checks duplicate/invalid marks, sequential seals and prerequisites, and accidental checksum corruption. It uses temp/rename for ordinary local failures, not a claim of adversarial security, concurrent writer safety, or power-loss durability. No automatic save, enemy AI, fireball combat, soundtrack, procedural frontier, legacy migration or export is implemented in RC2.

## Evidence
Fresh native Godot 4.7.2: 321/321 S33 assertions, 54/54 RC0, 104/104 RC1, 60/60 reconstructed route and 34/34 recovery/negative/controls checks = 573/573 across rerun overlapping suites. Automated route used actual movement actions and inherited jump queue (not teleporting); all 18 marks and three puzzles, score 480, 2,029 physics ticks at 60 Hz (33.82 simulated seconds). Separate faults deliberately inject world/ledger state. 172/172 original S33 members, 6/6 RC0 originals, 9/9 RC1 originals, 3/3 selected ART05 source assets verified. Reproduce native tests with:
```bash
bash run_checks.sh "/path/to/starfounding-knightwander-main (2).zip" SK_REBUILD_test /path/to/Godot_v4.7.2-stable_linux.x86_64
```

No actual graphical screenshot, human acceptance, frame pacing, audio, redistribution approval of source sprites or player-ready export has been certified. The route schematic is a design/position reference, not a screenshot. This reconstruction establishes a new recoverable engineering lineage; it does not close the previous artistic failure or assert public release readiness. Main remains unchanged; review branch only.
