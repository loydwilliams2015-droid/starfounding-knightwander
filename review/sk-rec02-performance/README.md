# SK-REC02 — Production baseline / performance reintegration
2026-12-19. Baseline reinstated as a source-exact private input; no new playable demo or distribution certification.

## Source custody
- R7 M05E: supplied `SK_R7_M05E_private_demo_candidate.zip`, SHA-256 891e74838de075432f22d0a05ad5a46ef92de29a44de59fefe0d416681414559; 395 ZIP entries, 387 files. Primary integration candidate.
- ART36: supplied `starfounding_knightwander_ART36_PRIVATE_collision_and_stars.zip`, SHA-256 802ddbe084e2246939340c25f6415abb56e7170f3f5ebe5d8a283f1c796c8d0a; 96 ZIP entries/files. Collision/spawn historical witness.
- Both CRC passed, hashes rechecked after testing. All 96 ART36 paths survive R7: 88 identical, 8 revised scripts; 291 additions. Refer to source_custody.json. Recover by extracting the verified original ZIP, not this kit.
- STAR06D/STAR07A remain missing. R7 is earlier than those and does not establish identity with either. RC8 is frozen as regression evidence, not a base.
- No private artwork or private game source in this kit, no export/PCK. Source and media rights remain unresolved. SK-D01.01 remains deferred.

## Actual regression baseline
R01: assets/player.png is 56x76, shared exact; R7's active standing/crouch images are 64x128 with 53x124 and 64x68 opaque bounds respectively. Visually inspected the actual archived art. User's requested exact 32x64 source sprite has not been identified; do not silently rescale or change active profile.
R02/R13: ART2 frontier panorama (1620x540) visually inspected: illustrated blue-sky medieval village, green foreground, observatory and windmill. Woodland/highland profiles and near forest textures present, byte-identical between archives. Preserve all. No native screenshot in this headless environment.
R03/R04/R14: S crouch, slide, standing headroom, A/D, Space double jump, I satchel, E interaction, K fireball, Esc modal menu survive in original source. R7 suite and ordinary-input route exercise these; direct desktop acceptance pending. The fireball is the incumbent original projectile, not RC8's star bolt.
R05: enemy.gd byte-identical between archives; draws circles/eyes in code, not the user's upgraded enemy art. Original upgraded visuals still missing.
R06: R7 geometry has documented 20% increased main ledge edge gaps, original centers, 4 ground spans, 8 main ledges/region, 2 optional ledges/region plus branch. ART36 predecessor remains reference; don't roll back width amendment mechanically.
R07/R08: native routes, chain exploration and gap semantics present; R7 generated world has intentional gaps, not continuous RC8 floor. Tested route not exhaustive all paths.
R09: R7 platform_material_visual.gd has localized decorative terminating joints, no animated connecting bridge art. Original animated joint integration outstanding.
R10/R11: ART36 clear-ground pickup and seeded width protections present; R7 42-star full route completes and saves. REC01 historical complete-chain gate repair not merged; do not import a QA gate without production compatibility proof. Human independent route testing remains open.
R12: current R7 HUD uses blue-teal and warm accents; latest plum/gold HUD-only amendment not yet applied. Preserve village colors. No palette change this performance-baseline pass.

## Fresh engine evidence
Godot 4.7.2 stable, headless, disposable saves. R7 static 425/425; asset gate 89 files/58 PNGs; native 36/36. ART36 static 77/77, smoke and focused collision/star test passed (42 local unobstructed positions, 100 width envelopes).
Four inherited default/cosmic ABBA full-quality route runs: 42 live and disk-saved, score 779, checkpoint 3/relic, first collection tick 4563, first saved tick 5299, zero large displacements.
Six additional serial full-route trials at quality 2,0,1,1,0,2, original stars: identical 42 unique star IDs and disk save, score 779, tick 4563/5299, 49 fire requests, 680 crouch-request ticks, zero large displacements. Eight checks per run, 48/48. Timing includes observer and scheduling; no GPU/real FPS claim. Quality 0 had lower median loop time in these two samples; insufficient for broad performance certification. Peak engine MEMORY_STATIC is not total RSS/VRAM.
Unmodified baseline is selected; no optimization experiments or changes accepted merely for benchmark numbers.

## Reproduce on desktop
Extract the original R7 archive, open its inner project folder, run:
```bash
GODOT_BIN=/absolute/path/to/Godot_v4.7.2-stable_linux.x86_64 bash START_PRIVATE_ACCEPTANCE.sh
```
Disposable save session. To run the baseline performance checks (requires exact uploaded R7 ZIP):
```bash
python3 run_baseline_quality.py --archive /path/to/SK_R7_M05E_private_demo_candidate.zip --godot /path/to/Godot --output /path/to/new-results
```
The archive's own acceptance suite also requires Python Pillow. Native graphical/audio/hardware assessment and export templates remain outstanding. Full human acceptance of all REC01 regression requirements remains open. Keep both originals in private durable storage; this kit is not a backup of their bytes.

Next performance reintegration gates: source-exact baseline graphical run on workstation, screenshots and control check; recover missing upgraded enemy/32x64/animated connection assets; apply HUD-only plum/gold independently; then profile actual render costs and integrate small evidence-backed fixes against exact R7 hashes and route signature. No unrelated feature expansion.
