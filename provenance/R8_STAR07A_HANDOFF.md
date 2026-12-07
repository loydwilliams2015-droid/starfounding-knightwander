# R8-STAR07A — private candidate handoff / R9 art amendment

Recorded 2026-12-06. The next human recording is planned for 2026-12-07; it has not yet occurred.

## Verified local recovery anchor

- Archive: `SK_R8_STAR07A_private_demo.zip`
- SHA-256: `23aaeb3546c6d286085ffe22ad035f060de3335b8d00b79f40c77a8f24c0d6ed`
- 16,448,416 bytes; 532 entries. ZIP integrity and checksum independently rechecked at handoff.
- Parent candidate: STAR06D. 526 of 528 prior entries preserved; 107 media entries checked unchanged.
- **This manifest does not constitute a repository copy of the archive.** The public repository's earlier S30 QA source remains separate. Full private source and unresolved-rights artwork have not been uploaded.

## Prior acceptance evidence (reported by STAR07A closeout, not rerun at this handoff)

613/613 static checks, 53/53 native scripts, 84/84 new stress assertions, 95/95 Python checks. Fixed-timestep unrestricted route: 6,000 ticks, 42/42 stars collected and saved, score 779, checkpoint 3, collection tick 4563, autosave tick 5299. Controlled swarm completion is not human combat acceptance. Software OpenGL and dummy audio are not hardware or listening certification. Earlier human assessment of an older build: 4/5 overall, 25/32 functional checks passed; do not transfer that score to STAR07A.

## Human assessment and freeze

The owner reports graphical/artistic failure for STAR07A; engineering acceptance does not override that verdict. Preserve the exact playable candidate for the recording. No feature expansion or art replacement before review. Record timecodes, distinguish mechanical defects from artistic concerns, and mark P / F / uncertain / not tested. No new human result is assumed.

## R9 art-direction amendment

Protected incumbents: player sprite proportions, player animation sequences, deep parallax, movement physics. Preserve their assets and relevant behavior byte-for-byte wherever applicable; do not redesign without explicit owner approval. ART03 (foreground work) is low priority; ART04 (player animation) is protected. Review HUD, score drums, pop-ups, roll-ups, barks, star motifs, jars and architecture, puzzle interface, enemy graphics, foreground surfaces and lighting. Retain the requested selective gaudy scoring aesthetic, but prioritize coherent materiality, depth, readability and craftsmanship. Compare candidate art against protected player/parallax before integration. Human artistic approval is a separate gate.

Sequence: ART01 recorded visual audit; ART02 art bible; ART05 interface and environmental objects; ART06 lighting/materiality as needed; ART07 comparative human acceptance. ART03/04 remain deferred/protected.

## Playtest entry points

Standard Godot 4.7.2. Run `bash START_PRIVATE_ACCEPTANCE.sh` for unrestricted traversal; `bash START_PRIVATE_ACCEPTANCE.sh --jar-trial` for the disposable 20s jar trial; append `swift` (15s) or `siege` (30s) for alternatives. Dedicated persistent trial slots use `--jar-trial-persistent`; avoid destructive testing on personal saves. See `STAR07_HUMAN_ACCEPTANCE.md` in the local archive (22 objective and 12 experiential checks).

Open gates: full source backup, human playtest, art acceptance, physical audio/hardware, soundtrack restoration, final asset provenance/licensing, bundled MedievalSharp, standalone export. No public release certification.
