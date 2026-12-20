# SK-REC01 — Regression recovery custody, 2026-12-19

**Not a playable demo. Do not promote RC8.** This kit contains source-reference contracts, diagnostic probes and a narrow candidate patch, no substitute player or environment artwork. The 14 user-observed regressions are the release gate. SK-D01.01 remains deferred. Do not merge or replace the incumbent.

## Recovery anchor
The December 6 handoff in `provenance/R8_STAR07A_HANDOFF.md` on main records:
- `SK_R8_STAR07A_private_demo.zip`, 16,448,416 bytes, 532 entries, SHA-256 `23aaeb3546c6d286085ffe22ad035f060de3335b8d00b79f40c77a8f24c0d6ed`.
- Parent: `R8-STAR06D_private_demo.zip` (528 entries; earlier conversation says ~16.4 MB).
- Alternate earlier archive: `SK_R8_J07R1_recovered_private_demo.zip`, sourced from R7-M05E.
- Historical exact archive hashes or chat promises do **not** recover absent bytes. Full private source was never in the main repository per its handoff.
- Current local workspace, uploaded repo ZIP, Library searches, prior conversation search and current GitHub branch/history checks did not locate the private archive bytes. The searchable prior delivery was a temporary sandbox link; no attached file ID was recovered. Old S33 is QA, not production source.
- Prior handoff already protects player sprite proportions, animation, deep parallax and movement. It records earlier artistic failure; do not claim STAR07A human acceptance.

User action: upload any earlier full playable archive, ideally STAR07A or STAR06D. Do not replace it. Run `python3 inspect_archive.py /path/to/archive.zip` for read-only intake (ZIP CRC, hash, inventory, PNG dimensions, potential asset names). An exact SHA match identifies STAR07A, not approval. Any other candidate requires content and provenance review. No archive code is executed by intake.

## Source-exact regression map (R01–R14)
| ID | Requirement | What survives / current finding | Gate |
|---|---|---|---|
| R01 | Original 32x64 fantasy sprite | No exact 32x64 PNG in scanned historical S33, repo ZIP, or expanded local PNG inventory. S33 standing is 64x128 reference; RC8 binds original RC7 experimental replacement artwork, not user's incumbent. | Blocked on original source/artwork; inspect sheets too |
| R02 | Village parallax or approved equivalent | RC8 rebuild/expedition.gd hides stage.background_layers and foreground then instantiates six rebuild/stratum.gd plum strata. S25 QA town drawing is not verified original village. | Blocked on original village asset/scene and comparison |
| R03 | Crouch and visual/collision behavior | RC8 scripts/sk_demo_world.gd and sk_crouch_adapter.gd use QA controller; new synthetic OS-style Ctrl and Down tests pass. User's desktop failure remains open. | Native original game input/collision and appearance |
| R04 | Original fireball | RC8 rc3/expedition.gd queues a reconstructed star bolt, not evidence of prior fireball. K dispatch works under synthetic headless probe. | Recover original projectile behavior and effects |
| R05 | Upgraded enemies | RC8 rc3/assets/guardian.svg and guardian_dormant.svg are new guardians; original enemy sprites absent from recovered bytes. | Restore original enemy assets/behavior |
| R06 | Correct platform size | RC8 rebuild/expedition.gd adds 920x90 overlapping floors, 380x60 low arches; sk_s25_stage.gd adds 145x22 raised pads and overlapping floors. These QA dimensions are not original game specifications. | Recover and compare original dimensions |
| R07 | Intended traversable connections | Historical qa/map/r2_m01_route_generator.gd, r2_m02_physics_world.gd, R4 native chain driver survive. RC8 has no original route generator integration. | Native uninterrupted traversal of intended links |
| R08 | Nonconnections preserved | Historical qa/map/r2_m05_context_joints.gd and r2_m06_material_joints.gd survive; both make disconnection explicit; no collision bridge. | Compare original visual and physical connectivity |
| R09 | Animated ornamental connections | Historical qa/render/r4_m01_art.gd survives; R2-M03/05/06 docs specify animated anchored material-appropriate joints. RC8 rc4/surface.gd is rectangle texture and line; no inherited joint planner in its runtime. | Recover draw/animation code and inspect actual frames |
| R10 | Platform spawning safeties | qa/map/r2_m03_chain_safety.gd and r2_m04_native_gate.gd survive; RC8 rebuild/expedition_state.gd uses fixed MARKS and SHRINES, not this gate. Legacy fingerprint misses altered edges and ground; proposed narrow patch below. | Restore true game gate, fail-closed native route/placement proof |
| R11 | Unobstructed mechanical testing | RC8 first arch stops standing character; synthetic Ctrl+D can cross. This does not establish the user's ability to try each mechanic. | Human test from fresh start, open practice area only if inherited/authorized |
| R12 | Plum/gold only HUD | RC8 rebuild/stratum.gd intentionally grades world plum, rc4/surface.gd and presentation.gd add violet modulation. This violates latest correction. | Restore original colors, retain HUD scope |
| R13 | Village environmental color | Original village data needed; do not recolor a placeholder or invent a palette. | Native side-by-side approval |
| R14 | Established controls | RC8 mixes reconstructed controls and S33 QA bindings; key diagnostic covers A/D, Space, Ctrl/Down, K only. Does not prove historical mapping, jump behavior, menu closure, interaction, or actual desktop OS. | Compare original input map and actual human interaction |

All 14 remain OPEN for production acceptance; do not convert source presence or synthetic passes into acceptance.

## Executed checks
- Local S33, original uploaded repository ZIP and RC8 playtest ZIP CRC clean. None is the full anchor. See intake JSON and hashes.
- Main remote hashes: 11 checked, 11 exact matches (see evidence/remote_custody.json); historical source survives. Bundled QA map files are copied unchanged (except proposed patch in separate directory).
- Native engine 4.7.2 headless historical generator: 1503/1503 assertions, 300 seeds. No production physics/visual assertion.
- RC8 exact PCK SHA-256 `ae3744d5b68e269bb8133a2aef793dd1f2cd65782f7496911a756f51ce838143`: 12/12 synthetic Input.parse_input_event checks, including actual mapped D/A, Space, Ctrl/Down, K and Ctrl+D. No action_press, teleport or saves. Does not refute user-reported failure, nor certify original fireball, animations, desktop input, graphics or hardware. Earlier RC8 route probe bypassed some mappings using action_press.
- Original historical chain contract fixture: 10/12. Failed: directed-edge and ground-collider changes reuse old certificate. Synthetic witnesses only, not native traversal.
- Proposed patch in patches/r2_m04_native_gate_REC01.gd: hash full route with versioned namespace, so old certificates must be reissued. Rerun same fixture: 12/12. Still internal QA attestation, not a security signature or gameplay integration; actor physics and actual collision configuration also need binding when integrating original project. No original gameplay files changed.

## Reproduction (no playable scene)
From this directory, with local Godot 4.7.2:
```bash
GODOT=/path/to/Godot_v4.7.2-stable_linux.x86_64
"$GODOT" --headless --path . --script qa/map/r2_m01_generation_test.gd
"$GODOT" --headless --path . --script chain_contract_probe.gd   # expected exit 1: two historical defects
"$GODOT" --headless --path . --script chain_patch_probe.gd      # expected exit 0
"$GODOT" --headless --main-pack /path/to/original_RC8.pck --script "$PWD/rc8_keyboard_probe.gd" --fixed-fps 60
```
Read the logs, not just exit codes. The RC8 PCK is NOT included. No source sprite or background asset is included or created. No screenshots: this environment has no graphical display. No public redistribution approval requested or implied.

Next: acquire exact original archive; inventory original art and control/spawn/connection source; compare to protected V01–V10 and SK-D01 and R01–14; run original project in an isolated copy; restore only demonstrated missing pieces. No new demo until every requirement can be meaningfully tested.
