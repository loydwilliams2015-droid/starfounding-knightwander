# Starfounding Knightwander — R9 RC7 Original Pose Candidate
December 19, 2026. Private original-art review; RC5 is retained as the validated incumbent. RC6 remains the graphical preflight/return kit. This package does not restore STAR07A, approve SK-D01.01, or authorize public export.

## Original candidate
Four independently authored transparent pixel-art poses: 64×128 standing, 64×112 settling, 64×94 compression, 64×80 crouching. Copper-haired relicwright with plum mantle, silver armor and amber lantern. No existing sprite pixels read by the generator. Eight-tick bottom-aligned atlas, 512×128, and individual PNGs. The stable standing and crouching occupied heights are 120 and 67 px, respectively, preserving the 120/67.2 collider-height references. Brief transition images may exceed the crouch collider while the inherited animation transitions; actual visual headroom during those intervals must be reviewed. Artwork is deliberately simple and provisional, not a final walk/run/jump/cast animation set.

RC7 starts a separate scene that hides only the existing visible S23 overlay and draws the candidate on the same actor, using the inherited pose phase and facing. It does not replace the S33 source assets, controller, camera, collider, save slot, progression, quality modes or audio. The incumbent scene remains unchanged and available via the ordinary RC5 launcher.

## Play the candidate
Extract this archive. Requires exact [S33 archive](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip) (SHA-256 5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283), Python 3, Godot 4.7.2 ed1daf0bf, graphical desktop. Earlier overlay ZIPs are not required. From extracted directory:
```bash
bash START_POSE_CANDIDATE.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```
For incumbent play, use START_RECONSTRUCTED.sh instead. See RC5_INCUMBENT_README.md for controls and prior review.

For actual candidate screenshot review on a graphical workstation:
```bash
bash RUN_POSE_REVIEW.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" "$HOME/SK_RC7_review" "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```
Requests 21 real engine images across three aspect ratios at Standard quality. The collector rejects headless execution. Graphical path not verified; no screenshots generated here. The supplied review PNG is the original pixel-art contact sheet, not gameplay.

## Native testing
```bash
bash run_checks.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" SK_RC7_test "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```
**Full native result: 4,173/4,173 assertions passed across 41 overlapping suites.** All nine original-art routes finished with 18 stars, 3 guardians, 3 seals, 630 score and 2,294 simulated ticks. Includes the complete 2,635-assertion RC5 suite, nine candidate route runs, and a specific 35-assertion pose suite testing native texture sizes, occupied bounds, foot anchor, phase, flip, stationary allocation, physical crouch/headroom, camera authority and independent incumbent. All 58 inherited RC0–RC5 overlay scene/script/asset files remain exact. S33 source verified as assembled. Regenerate art with Python+Pillow via generate_knight_candidate.py; seven generated artifacts reproduced byte-for-byte.

## Rights / export blocker
The art is generated for this study; it is not approved production art or a cleared distributable build. Conservative literal path and global-class scan reports six reachable S33 reference media even in the RC7 scene. Hiding a sprite does not remove its dependencies. Owner approval and an isolated replacement/dependency migration are required to close the sprite gate. Matching Godot export templates are also missing in the remote environment. No public export or graphical/human/audio performance certification. January 2 goal remains conditional.
