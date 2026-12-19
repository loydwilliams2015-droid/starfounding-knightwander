# Starfounding Knightwander — RC6 desktop acceptance kit
December 19, 2026. Release evidence and handoff pass, not a new gameplay build.
The bundled RC5 overlay is byte-identical (SHA-256 c6b78819f9e4a8432bff7cf39f3ed6112b57aa3b3d7364ee35660c66f12e5de5). Source S33 continues to be supplied by the owner locally. SK-D01.01 remains deferred. No private source art in this kit.

## What the graphics server needs
- A real logged-in graphical Linux desktop (X11 or Wayland) with accessible display socket and session authorization. Start the commands from your normal desktop terminal, not sudo or a detached headless shell.
- The exact Godot 4.7.2 standard binary and working OpenGL compatibility driver. A GPU is desirable for performance data; a working software rasterizer can be used for graphical capture, but does not certify target-GPU performance.
- A screen that can accommodate 1680×720 for the 21:9 test. Your 1920×1080 monitor and RTX 3060 Ti are suitable in principle, provided the desktop/driver is operational.
- Real audio device for listening testing (capture/profile intentionally use Dummy audio).
- Python 3, Bash, coreutils/timeout; no external screenshot utility, export templates, or new game art required for desktop capture.

Remote preflight: DISPLAY and WAYLAND_DISPLAY unset; /dev/dri missing; previous Xorg attempts failed at local socket creation, and normal local socket bind returned operation not permitted. Installing another X server or transferring art cannot fix that workspace restriction by itself. Godot headless uses dummy rendering only. The same binary can run native logic checks.

## Step 1 — verify your graphical session
From the extracted kit folder, on your local graphical desktop:
```bash
bash CHECK_GRAPHICS.sh "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```
Success prints RC6_GRAPHICS_PROBE, graphics adapter and four matching framebuffer color samples. If no active display or readback fails, send the terminal output only (no secrets). The probe uses original plain color rectangles only; no reference artwork. In this environment headless rejection was tested; the actual graphical path remains untested.

## Step 2 — collect real screenshots and profiles
Download the exact [S33 ZIP](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip) (SHA-256 5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283). RC5 is already included inside this kit. Run:
```bash
bash RUN_RC6_DESKTOP.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" "$HOME/SK_RC6_evidence" "/path/to/Godot_v4.7.2-stable_linux.x86_64" all
```
Use capture or profile instead of all to run only one part. Output must be a new directory. First verifies actual desktop readback, then the exact incumbent ZIP, then runs RC5 collector. Capture: 7 milestones each at 4:3, 16:9, 21:9 Standard and 16:9 Economy/Flat (35 possible PNGs). Profile: 3 trials × 3 quality modes, 300 intervals per mode. Graphics pathway prepared but not exercised in this workspace. Failure stops; retain logs. Output validation checks required metadata, format, CRC, SHA, ratio, count, quality caps, route success and profile percentile ordering. The validator cannot attest provenance, verify all decoded pixels, decide whether screenshots look good, measure GPU-only time, or certify human play.

### Return evidence privately
Zip the resulting directory, send it back here. It may contain local reference sprites; keep private pending rights. No public post, sharing, or donation links yet. No synthetic fixture output is bundled or represented as gameplay. For an independent verification of returned files:
```bash
python3 verify_desktop_evidence.py "$HOME/SK_RC6_evidence" all
```
Use the same task selection as the original collector. To play manually, extract the bundled RC5 ZIP and run its START_RECONSTRUCTED.sh with the S33 archive and exact Godot (normal audio).

## Release tasks and open decisions
- Asset ledger contains paths and hashes for 11 S33 and 21 overlay media assets, no S33 art bytes. Confirm authorship/distribution or replace unresolved references before public export. SK-D01.01 remains deferred.
- Export templates not installed here; native editor is available. Standalone export requires matching Godot templates, export preset, rights clearance and clean-user launch test.
- PLAYTEST_CARD.md supplies neutral tester tasks and feedback fields. Keep measurements separate from enjoyment. No identifying data necessary.
- January 2, 2027 conditional target. Jan 2 public demo only if graphical, audio, human, rights and export gates close; two-week campaign follows.
