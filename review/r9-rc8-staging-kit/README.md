# Starfounding Knightwander — R9 RC8 Private Runtime Staging
December 19, 2026. Engineering proof, not approved game build or public release. RC5 remains validated incumbent, RC7 remains independent art candidate; SK-D01.01 is deferred.
 
## Result
Locally generated a minimal project from the exact S33 and RC7 archives, using the existing RC5 gameplay scene and existing S33 pose-driver architecture. The only inherited runtime script changes are eight literal preload bindings in two art scripts. The six legacy sprite paths now point to four original RC7 candidate PNGs. Copy allowlist contains 41 runtime files: 39 byte exact, two script path-only substitutions. 21 media files, no original S33 reference PNG path or hash (11 reference PNGs checked). The older duplicate visual overlay, unrelated QA scenes, assets and tests are not in the actual project. Project name is distinct so staging saves do not touch the incumbent namespace.

Godot exported a **323,460-byte PCK resource pack** even without executable templates. From an empty working directory, actual pack boot passed, nine full expedition routes passed (1,548 assertions), pack inventory passed 20 assertions, and three negative staging checks passed. All nine modes/aspects reached 18 stars, 3 guardians, 3 restored shrines, score 630, 2,294 simulated ticks. Actual imported pose texture paths verified against RC7 original assets; no legacy media load. An independent rebuild using the packaged builder passed full route and inventory smoke again (192 assertions); same stage manifest and byte size, different pack hashes. No bit-exact PCK reproducibility claim. 

**Not a standalone executable:** a native Linux export was attempted; Godot reported missing exact 4.7.2.stable linux_debug.x86_64 and linux_release.x86_64 templates. No emitted executable. Graphical display/audio and human acceptance remain pending. Other media and code licensing review remains open; original sprite dependency removal is proven for this isolated pack only, not an owner-approved production amendment. Pack intended for private local playtesting and is not included in the GitHub kit.

## Build your own private pack
Requires Python 3, Bash, Godot 4.7.2.stable.official.ed1daf0bf (standard binary), and exact [S33 source ZIP](https://github.com/loydwilliams2015-droid/starfounding-knightwander/blob/main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip). RC7 archive is bundled. Output directory must not exist.

```bash
bash BUILD_PRIVATE_PACK.sh "/path/to/SK_SCALE_0_3_S33_patch.zip" "$HOME/SK_RC8_private" "/path/to/Godot_v4.7.2-stable_linux.x86_64"
```

Runs minimal staging, resource import, PCK export, actual headless pack boot, inventory and one complete route from an empty directory. Inspect logs. Then play on the graphical desktop:

```bash
/path/to/Godot_v4.7.2-stable_linux.x86_64 --main-pack "$HOME/SK_RC8_private/Starfounding_Knightwander_RC8.pck"
```

No need to run from inside an editor project. No need to have S33 beside the produced PCK. Keep local pack private pending approval.
 
## Actual graphical captures / route checks
```bash
bash RUN_PACK_REVIEW.sh "$HOME/SK_RC8_private/Starfounding_Knightwander_RC8.pck" "$HOME/SK_RC8_graphical_review" "/path/to/Godot_v4.7.2-stable_linux.x86_64" capture
```
Requests 63 actual images across three aspect ratios × three tiers × seven route milestones. Refuses headless capture; graphical path not verified here. For headless traces select trace, not capture. Frame intervals and audio still require real desktop review; RC6 desktop kit remains available for incumbent profiling. Export PCK currently accepts external harness through --script without bundling the QA scripts.

## Next release gate
Explicitly approve/revise the original art, validate graphical and sound quality, complete the code/media rights inventory and license stewardship, obtain matching export templates, produce a native executable and exercise a clean-user launch. Do not publicize the pack until those gates and owner acceptance. January 2, 2027 is conditional, then a two-week campaign.
