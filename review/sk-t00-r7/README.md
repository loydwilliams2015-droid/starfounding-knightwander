# Starfounding Knightwander · T00 private comparison

Graphical continuity is still awaiting owner review. Keep R7-M05E intact and ART36 as a separate mechanical reference. The candidate changes only the score and notice panel backgrounds and borders in scripts/main.gd. No artwork, input map, world materials, movement, platform logic or save code changed. All 395 ZIP entries were compared after unpacking.

## Recover the private build

Use Python 3.9+ on Linux from this directory. Substitute the path to your original private archive. The tool checks its SHA-256 before extraction. No download or GitHub access is needed during the run.

```bash
archive="$HOME/Downloads/SK_R7_M05E_private_demo_candidate.zip"
python3 review.py "$archive" --mode pack --output rebuilt
export GODOT_BIN="$HOME/Downloads/Godot_v4.7.2-stable_linux.x86_64"
python3 review.py "$archive" --mode original
python3 review.py "$archive" --mode play
python3 review.py "$archive" --mode check --output checks
python3 review.py "$archive" --mode capture --output pictures
```

Set GODOT_BIN to the actual executable. Each session uses disposable save folders. Close each game to continue. Choose fresh output paths on repeat runs. Pack works without Godot. If using the prebuilt private ZIP instead, extract it and run `bash START_PRIVATE_ACCEPTANCE.sh` beside project.godot with GODOT_BIN set.

## Evidence from Godot 4.7.2 stable, headless

- Static and asset checks passed. The candidate passed 36 of 36 inherited native tests.
- Four 6,000-tick runs in default, pilot, pilot, default order each collected 42 stars by tick 4563, saved 42 by tick 5299, scored 779 and recorded zero resets. These are simulation results. Rendering performance remains unmeasured.
- Both builds passed 22 scripted checks each. The ten sampled positions and sprite paths matched. Input events exercised A/D, S crouch with foot alignment and slide, K projectile travel, E notice, I satchel, Escape, two jumps, landing and pickup. The test checks the frontier resource and mix at spawn. It cannot establish visual quality.
- Reproduce an opening friction point on the original by shortening the two Space holds in the probe from 20 and 19 ticks to 5 and 3 with 7 ticks between presses. After the slide the knight stopped around x=124 and missed the first pickup. Longer holds with a two-tick gap cleared it. Review both approaches by hand before proposing geometry changes.

## Visual decision still open

Capture mode is prepared but unverified here. It requests ten frames per version at each of 960×540, 960×720 and 1260×540. Compare the live games in motion as well. Inspect knight proportions and poses, village depth and scrolling, HUD cropping, fireball readability, pickup visibility and the boundaries of the first platform. Reject any world recolor or art regression. The 64×128 active pose assets remain intact. The exact 32×64 source is unresolved. Enemy presentation, animated joints, connection rules and spawn safety remain separate open checks. No phase advancement or public release. Keep the star route central and review swarm or puzzle interruptions only after continuity passes.
