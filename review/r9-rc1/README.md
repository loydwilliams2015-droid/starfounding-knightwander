# SK R9 RC1 — Celestial feedback and progression review
**December 19, 2026 | Internal native QA exercise, not a release candidate or production patch.**

RC1 is an additive extension of RC0 on the exact public S33 QA prototype. It includes the unchanged six RC0 source/asset members and three original ART05 candidate textures (discovery seal, completion seal, constellation). They were verified against the supplied ART05 manifest, not redesigned. The dark plum HUD and #43375C shrine, reserved gold/aqua accents, compact HUD and state-accurate iconography support readability without changes to movement, camera, parallax, or collision. Three descriptive journey phases and a direction-sensitive cue point to the first missing mark, including the arch and airborne marks. No additional rewards, gates, routes, or persistence are introduced. Shrine art switches sealed/ready/open only according to the RC0 state ledger. R reloads a clean session; E is proximity-gated before completion.

## Linux desktop play
1. Download [SK_SCALE_0_3_S33_patch.zip](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip). Choose Download raw file. SHA-256: `5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283`.
2. Extract this RC1 overlay into its own directory. It supersedes RC0 **for review**; the RC0 and ART05 ZIPs are not necessary for running RC1.
3. With Python 3 and standard Godot 4.7.2 (ed1daf0bf), run:
```bash
bash start_review.sh /path/to/SK_SCALE_0_3_S33_patch.zip /path/to/Godot_v4.7.2-stable_linux.x86_64
```
A/D move, Ctrl crouch, Space jump, E shrine interaction, R replay. Uses a disposable temporary project; no production saves.

Alternatively, assemble your own new project folder:
```bash
python3 assemble.py /path/to/SK_SCALE_0_3_S33_patch.zip RC1_work
godot --headless --path RC1_work --editor --import
godot --path RC1_work res://rc1/route.tscn
```

## Native evidence (Godot 4.7.2)
| Suite | Result |
|---|---:|
| ART05 supplied standalone lab (rerun) | 39/39 |
| Inherited S33 seven suites | 321/321 |
| Unchanged RC0 route and fault suites | 54/54 |
| RC1 route and fault suites | 54/54 |
| RC1 presentation and actual E/R input checks | 50/50 |
| Total across these suites (overlap deliberately rerun) | 518/518 |

RC1 continuous traversal: 8/8 marks, shrine completed, 1,076 physics ticks at 60 Hz, or 17.93 simulated seconds. This does not measure human playtime. Fault and presentation cases deliberately inject scene state to isolate error paths. 172/172 inherited S33 archive members, 6/6 unchanged RC0 files, and 3/3 exact selected ART05 SVGs confirmed. The numerical HUD bounds use logical 720x540, 960x540 and 1260x540; actual headless viewport 960x540. Physical window sizing, visual legibility, player-relative projection and target GPU performance remain unverified. No gameplay screenshot was produced in this environment. Source sprite selection remains deferred (SK-D01.01).

## Local graphical review (optional)
With an assembled project on a graphical desktop, run the following with a new absolute output directory. The script proposes nine presentation fixtures: three requested window aspect ratios and three shrine states. Actual window/image/viewport dimensions are written to review.json; if the desktop constrains window sizing, compare actual values. The fixtures intentionally inject position and ledger state and are **not** human playtest evidence.
```bash
godot --path RC1_work --script res://rc1/tests/capture_review.gd -- /absolute/path/new_rc1_captures
```
The headless rejection path was tested; the actual graphical path is pending. Keep reference-sprite captures private until rights/approval are resolved.

## Source and release gate
The supplied ART05 artifact is review-only candidate SVGs, not private game source. See ART05_CUSTODY.json. The public S33 QA archive remains the only executable source used; it has four layers, not the planned six, and unresolved reference-sprite rights. Source-only review files are isolated from the exact private STAR07A project. Required archive: SK_R8_STAR07A_private_demo.zip (16,448,416 bytes; 532 entries; SHA-256 23aaeb3546c6d286085ffe22ad035f060de3335b8d00b79f40c77a8f24c0d6ed). January 2, 2027 release target remains conditional on source recovery, actual art approval, human completion, responsive performance, export and rights clearance. No campaign or production release authorized.
