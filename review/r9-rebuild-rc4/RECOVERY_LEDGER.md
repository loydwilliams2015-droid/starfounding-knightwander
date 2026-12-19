# Append-only reconstruction ledger — Dec 19, 2026
## Decision
User-provided repository ZIP is the recovery anchor. Preserve it exactly. Lost STAR07A source is not required to continue constructing the replacement, but must not be described as restored. Should it reappear, preserve it as historical and evaluate migration explicitly.

| Responsibility | Recovered / reconstructed | Remaining gate |
|---|---|---|
| Controller and sprite architecture | S33 byte-exact movement / pose; reference art from local S33 only | SK-D01.01 deferred; asset rights and human review |
| Camera | Original actor-owned camera, nominal 120/540 scale | Graphical 4:3, 16:9, 21:9 verification |
| Parallax | Four inherited QA strata retained in source, six new repeating semantic matte nodes in rebuilt scene | Human visual and GPU review |
| Map | 5,760 world units, six nominal screens, three authored districts | Authentic generated frontier, connectivity certificates for future routes |
| Celestial progression | 18 actual contact marks, 3 logical shrines, exactly-once ledger | Richer trials, rhythmic exploration, actual human playtime |
| Checkpoints / persistence | 3 shrine safe anchors, explicit isolated P/L save/load | Durable autosave, multi-writer and power-loss validation |
| Combat | Not restored | Fireball/enemy interaction acceptance |
| Materials, lighting, atmosphere | Reused S33 local pools; new plum strata and 3 ART05 seals | Measured dynamic light and surface review |
| UI and accessibility | Guidance, inventory, distinct text/shape states; M motion; E/R actual input | Actual aspect-ratio and player comprehension |
| Publication | One reconstruction overlay ZIP plus supplied base; no unresolved QA art bundled | Rights approval, standalone export, tester documentation, public demo |

## January 2 target
Next: RC3 focused on one repeatable combat or environmental challenge, richer audiovisual feedback, and graphical review. Then integrate measured performance and human acceptance. Freeze on schedule only if criteria pass. Campaign remains conditional on a publicly distributable and genuinely enjoyable demo, not the headless test count.

## Append-only RC3 amendment — Dec 19, 2026
Completed bounded guardian combat in a separate RC3 scene inheriting the RC2 expedition. All 27 RC0/RC1/RC2 source/asset members remain exact, and all 172 S33 source members remain exact. Three guardians with two-hit health and deterministic bounded patrols precede the shrines; K casts directional star bolts, finite distance and cooldown with a swept horizontal centerline against real collision geometry. Contact health, timed invulnerability, checkpoint recovery, score and guarded puzzle eligibility are authoritative in the new combat ledger. Defeated guardian IDs persist in a separate RC3 save slot; partial guardian HP, player health and in-flight bolts are transient and reset on recovery/resume. RC2 saves are deliberately not interpreted by RC3. Original guardian, completed sigil and bolt artwork are prepared. No player reference artwork is redistributed or revised. This is a reconstruction, not STAR07A restoration or a full enemy simulation.

RC3 acceptance: 76/76 continuous route, 42/42 fault/recovery, 8/8 actual save/load key assertions. Complete automated route: 18 marks, 3 guardians, 3 shrines, 630 score and 3/3 remaining health, 2,291 physics ticks, 38.18 simulated seconds. Headless suite overlaps previously accepted functionality deliberately. Actual graphical acceptance, animation/lighting/audio quality, distribution rights, target GPU, human controls, procedural frontier and standalone export remain pending. Next RC4: measured surface/lighting/presentation, capture on a graphical desktop, preserve protected sprite source and avoid mission creep. January 2 target still conditional.

## Append-only RC4 amendment — Dec 19, 2026
Reconstructed audiovisual presentation as a distinct RC4 scene extending RC3. All 36 prior overlay source/asset members and 172 S33 archive members remain unchanged. Exact uploaded S33 and RC0 ZIPs verified, including CRC. RC3 gameplay authority and save format/slot preserved. The new presentation observes committed events; loading resynchronizes and suppresses past events. Four pooled lights, shared radial texture, consequence-sensitive local light positions, smooth plum-centered regional palette, two exact ART06 material maps, bounded rings, reduced-motion and mute controls. Original generated audio: seven cues and one ambient loop, four simultaneous cue voices plus ambient. No new shadow rendering; source sprite architecture deferred.

Native regression passed 1,031/1,031 overlapping assertions: 699 inherited, 267 three-tier route, 65 presentation. The same route finished all stars, guardians and shrines, score 630, 2,293 simulated physics ticks in all three modes; peak light allocation 4/2/0, peak new rings 3/3/0. Flat was intentionally muted in the route test. Cue intents verified; audible playback and graphical appearance not verified. Eight audio inputs reproduced exactly. Desktop capture and profiling harness provided; rejects headless execution rather than creating false evidence. RC5: graphical human quality and input review, frame timing and aspect evidence, actual sound mix, export/asset-rights clearance. The January 2 public demo and subsequent two-week campaign remain conditional.
