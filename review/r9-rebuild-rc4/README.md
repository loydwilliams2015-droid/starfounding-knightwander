# Starfounding Knightwander — R9 REBUILD RC4
**December 19, 2026 — audiovisual integration, internal engineering candidate.**

RC4 is an additive extension of RC3, not a recovery of STAR07A. All 36 inherited overlay source/asset members remain byte-identical; S33 is extracted and verified locally. SK-D01.01 (source sprite architecture) remains deferred. Do not redistribute unresolved reference sprites.

## Launch
Extract this ZIP into its own folder. You need Python 3, standard Godot 4.7.2 ed1daf0bf and your exact S33 archive. Earlier overlay ZIPs are unnecessary.

```bash
bash START_RECONSTRUCTED.sh /path/to/SK_SCALE_0_3_S33_patch.zip /path/to/Godot_v4.7.2-stable_linux.x86_64
```

[Exact S33 ZIP on GitHub](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip) — select Download raw file. SHA-256: `5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283`. The exact earlier repository archive containing S33 also works (SHA-256 `03ceb5d00369fe4d6c2bd67bf8ac2d4d9024f0d4350b7599e064b62b62f11d3b`). Launch requires a graphical desktop. For a persistent project:

```bash
python3 assemble.py /path/to/SK_SCALE_0_3_S33_patch.zip SK_RC4_work
godot --headless --path SK_RC4_work --editor --import
godot --path SK_RC4_work res://rc4/expedition.tscn
```

The project default scene remains S33; launch the RC4 scene explicitly to preserve source custody.

## Play
A/D or arrows move; Ctrl/Down crouch; Space jumps; K casts in the current facing direction; E nearby opens shrine; 1 Sun, 2 Star, 3 Moon answer; Esc closes encounter; I inventory; P/L save/load; R replay; M reduced motion; **Q cycles quality; U toggles sound.** Three districts, 18 stars, 3 guardians, 3 shrines, 630 max score. Two valid hits dispel a guardian. Six stars and its guardian are required for each shrine. RC3 save format and slot retained; resume restores checkpoint and committed progress, without replaying historical feedback. Three health; recovery preserves earned progress. Curated 5,760-unit route; no procedural extension in this pass.

## Presentation
| Tier | Local light cap | Materials | Cosmetic feedback |
|---|---:|---|---|
| Standard | 4 | Shared diffuse + normal | Bounded rings |
| Economy | 2 | Shared diffuse | Bounded rings |
| Flat | 0 | Original geometry/colors | No new rings |

The new layer uses one pooled radial light texture, exact ART06 masonry maps, smoothly changing warm/plum/aqua regional ambient colors, protected functional glyphs, and original deterministic PCM cues for mark, cast, hit, dispel, shrine, hurt and recovery, plus a four-second ambient loop. Four cue voices and one ambient voice are bounded. Reduced motion removes expanding rings and flash; mute stops sound independently of graphics tier. No dynamic shadows yet. The nominal character framing and gameplay authority are inherited, not re-tuned. The asset review PNG is a material/waveform sheet, **not a gameplay screenshot**.

## Evidence and scope
Native Godot route: 89 assertions per tier, 267 in total; same 18/18 stars, 3 guardians, 3 shrines, 630 score and 2,293 simulated ticks in all three tiers. Peak new lights 4/2/0; peak rings 3/3/0 (cap 8). Standard and Economy produced 36 cue dispatch intents each; Flat was intentionally muted for its route test. Intent is not audible playback. Headless/dummy audio does not physically play. Presentation contract: 65 assertions. Inherited 699 overlapping assertions were rerun: **1,031/1,031 assertions passing** across overlapping suites. Source custody: 36/36 overlay members exact, 172 S33 source members verified; 2/2 ART06 maps exact; 8/8 original PCM files reproduced. Run:

```bash
bash run_checks.sh /path/to/SK_SCALE_0_3_S33_patch.zip SK_RC4_test /path/to/Godot_v4.7.2-stable_linux.x86_64
```

### Graphical capture and frame interval sampling
Use a graphical desktop and the assembled project. Outputs must be new absolute directories. The capture fixture requests 4:3, 16:9 and 21:9 at three tiers (nine screenshots); actual sizes recorded. Profile collects 300 end-to-end frame intervals per tier after 60 warmup frames, not GPU-only timing. Run at least three times with new paths.

```bash
godot --path SK_RC4_work --audio-driver Dummy --script res://rc4/tests/desktop_review.gd -- capture /absolute/new/captures
godot --path SK_RC4_work --audio-driver Dummy --script res://rc4/tests/desktop_review.gd -- profile /absolute/new/profile
```

Headless rejection verified, graphical path and actual listening unverified. There is no claim of GPU speedup, screenshot quality, or public export readiness. Graphical human play, frame pacing, sound mix, aspect-ratio readability, sprite rights and native export remain release gates. Keep the January 2 demo target conditional; campaign follows only after acceptance.
