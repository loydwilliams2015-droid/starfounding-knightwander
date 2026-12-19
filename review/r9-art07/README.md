# Starfounding Knightwander — R9 ART07 review suite
**Review candidate only. Native engineering PASS; graphical, human and hardware gates OPEN.** This suite collects the two isolated original Godot review fixtures without modifying either project archive. It is not the private game incumbent and is not a production build.

## Quick start
1. Keep both ZIPs, both PNG inspection sheets and review.py in the same folder. The ZIPs can also be extracted independently. Open each extracted project's project.godot in standard Godot 4.7.2 (official ed1daf0bf).
2. Install Python 3 with Pillow, NumPy and DejaVu fonts if you want to run the asset-reproducibility tests.
3. On your Linux workstation, run the combined check from this folder:

       python3 review.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64

   Alternatively use godot on PATH if it is the qualified executable. Each run creates a unique output directory with extracted projects, logs, and result.json. Inputs are pinned by SHA-256; all manifest members are checked before import. Nothing writes to the original ZIPs.

4. On a graphical desktop, run:

       python3 review.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 --graphics

   This attempts 13 real captures (6 reel, 7 lighting), then runs each fixture's prospective pixel tests. No graphical claims are made from native tests. A display guard refuses headless graphical tests.

5. To also collect the lighting lab profile, run:

       python3 review.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 --profile

   Nine measured runs, three repetitions each of standard/economy/shadow_off; 60 warmups and 300 samples per run. Compare median-of-runs P50/P95/P99/max intervals. A measured result is NOT GPU-only timing or full game certification. Actual display/driver may enforce frame pacing. Inspect all captures and complete ART07_REVIEW.csv.

## Review order
- Mechanical reels: Space +1, G +15, C −1, E reset, M reduced motion, Esc dismiss. Examine the 009999 → 010000 carry, reversal and interrupt.
- Lighting: L economy, S candidate shadow, R region, O pier, M reduced motion. Both panels are shared normal-mapped materials; left reference unshadowed, right candidate shadowed.
- Compare 4:3, 16:9 and 21:9 protected review framing; actual gameplay framing, private incumbent and 22% nominal character scale remain distinct.
- Assess surface richness, interface clarity and consequence-sensitive light allocation. Plum #43375C, aged gold #D8B66D; no new game rules or geography canon.

## Verified here
436/436 across fresh native replay: reels 176 new + 46 inherited + 24 asset checks, lighting 128 new + 39 inherited + 23 asset checks. 103 manifest members verified across the two archives (excluding manifest files). Both main scenes completed five-frame smoke tests. The two inspection sheets are CPU/contact-sheet evidence, not newly rendered gameplay. ART07 runner has 14/14 independent positive and negative checks; graphical gate recheck returned exit 1 after native 436/436, correctly blocking the requested captures without a display. native_result.json reflects the actual native-only execution.
No display server or target hardware profile available here. Production integration is blocked until the private STAR07A incumbent is retrieved, source-exact adapters are reviewed, and human acceptance recorded. SK-D01.01 remains deferred. Candidate times and fixture light caps are experimental; they do not constitute final game-wide budgets.

## Pinned archive identities
- SK_R9_ART056_reel_lab.zip: 64995392330b53e1ee360e757447b779205527be794299654f5e1c9c972821f8
- SK_R9_ART0634_shadow_region_lab.zip: ea120a147eeaa251de266f6961d60668a082b9ed434fa6a1e6b0d1dbef93bf9f

These are original, byte-identical candidate archives. Public review branch must not be merged as a production update solely on this evidence. Review artifacts have no private STAR07A source or production executable.
