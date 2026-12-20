# SK T01 — Travel Satchel progress journal

20 Dec 2026. Owner reported the recovered T00 HUD build enjoyable and supplied a completion screenshot showing score 767, zero stars remaining and relic discovered. Record native human acceptance of that build and use its exact ZIP as the incumbent. Other resolutions, detailed human control checks and performance on target hardware are not separately certified.

T01 makes the existing I-key satchel useful during the star-collection and woodland puzzle sequence. It presents per-region star counts, the last in-memory checkpoint count (not a disk-save receipt), the current lever/rune/relic clue, low-ledge and high-ledge guidance, and a completion cue. Information is derived read-only from the existing authoritative state. The satchel stays closed by default. All assets, world geometry, world palette, knight presentation, input mappings, scoring, enemy behavior and persistence schema are unchanged.

## Rebuild on Linux

Download build_t01.py from this directory. Use the exact recovered T00 archive, produced by recover_T00.sh.

```bash
python3 build_t01.py "$HOME/Downloads/SK_T00_recovered/SK_T00_R7_HUD_private.zip" --output "$HOME/Downloads/SK_T01_satchel_private.zip"
```

The builder rejects other source archives and existing output paths. Unpack the ZIP to a new folder, find project.godot, and run START_PRIVATE_ACCEPTANCE.sh beside it with GODOT_BIN set to your Godot 4.7.2 stable executable. Its save data is disposable.

## Review

1. Confirm normal screenshot and motion still match accepted T00. No new art is included.
2. Press I. Village and woodland counts should begin at 0/21. Escape or I closes the panel.
3. Collect a star using the held crouch route or held double jump. Check the count again. The checkpoint count may lag the live count.
4. After E at the lever, K at the rune, relic collection and checkpoint rollback/load, inspect the clue. Finish the 42-star route, inspect the replay cue, close the panel and press E to replay.
5. Check the satchel at the common aspect ratios and with reduced motion and low quality. Normal gameplay framing and palette must stay the same.
6. If a new candidate regresses, retain the accepted T00 ZIP. T01 is pending owner review.

No production integration of historical placement QA, geometry changes, animated joint art, new enemy art or swarm mechanics in this pass. Those remain separate subsequent tasks. SK-D01.01 remains deferred.
