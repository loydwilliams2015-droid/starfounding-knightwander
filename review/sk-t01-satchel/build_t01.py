#!/usr/bin/env python3
"""Create T01 from the owner-accepted private T00 ZIP, with no asset changes."""
import argparse
import hashlib
from pathlib import Path
import zipfile

BASE_SHA = "06f10028da2732d7cae5bf47a7cf3be9ffd7b71adbd4dc3f469061f89ccbad79"

def sha(data):
    return hashlib.sha256(data).hexdigest()

def replace_once(data, old, new):
    old, new = old.encode(), new.encode()
    if data.count(old) != 1:
        raise ValueError("Expected exactly one anchor: " + old.decode().splitlines()[0])
    return data.replace(old, new, 1)

def patch_main(data):
    data = replace_once(data, '''    inventory_open = not inventory_open
    ui_overlay.set_inventory(inventory_open)''', '''    inventory_open = not inventory_open
    if inventory_open:
        _refresh_satchel()
    ui_overlay.set_inventory(inventory_open)''')
    data = replace_once(data, '''# The combo is legible without moving the HUD or reserving an oversized panel.''', '''# T01: read-only field journal. The existing world and checkpoint own all state.
func _refresh_satchel() -> void:
    if ui_overlay == null:
        return
    var frontier := 0
    var woodland := 0
    var frontier_total := 0
    var woodland_total := 0
    for id in star_positions:
        if String(id).begins_with("0:"):
            frontier_total += 1
            if collected_ids.has(id):
                frontier += 1
        elif String(id).begins_with("1:"):
            woodland_total += 1
            if collected_ids.has(id):
                woodland += 1
    var clue := "Find the woodland lever (E)."
    if branch_discovered:
        clue = "Woodland relic discovered."
    elif branch_open:
        clue = "Collect the relic beyond the gate."
    elif branch_armed:
        clue = "Aim magic (K) at the rune."
    if ended:
        clue += "\\nClose satchel; E replays."
    ui_overlay.set_satchel_progress(frontier, frontier_total, woodland, woodland_total, checkpoint_collected.size(), clue)

# The combo is legible without moving the HUD or reserving an oversized panel.''')
    # Refresh after any existing HUD state publication, including rollback.
    data = replace_once(data, '''func _update_hud() -> void:
    if score_label != null:''', '''func _update_hud() -> void:
    if inventory_open:
        _refresh_satchel()
    if score_label != null:''')
    # A checkpoint's in-memory progress can change while the modal opens.
    data = replace_once(data, '''            checkpoint_collected = collected_ids.duplicate(true)
            checkpoint_branch_discovered''', '''            checkpoint_collected = collected_ids.duplicate(true)
            if inventory_open:
                _refresh_satchel()
            checkpoint_branch_discovered''')
    # Existing rune, relic and rollback transitions already publish visual state.
    data = replace_once(data, '''        branch_rune.modulate = Color("d9ffcf") if branch_armed else Color("7ba5af")''', '''        branch_rune.modulate = Color("d9ffcf") if branch_armed else Color("7ba5af")
    if inventory_open:
        _refresh_satchel()''')
    data = replace_once(data, '''        notice.text = "All stars collected! Press E to replay."
        notice_is_event = false''', '''        notice.text = "All stars collected! Press E to replay."
        notice_is_event = false
        if inventory_open:
            _refresh_satchel()''')
    return data

def patch_ui(data):
    data = replace_once(data, "var inventory_panel: PanelContainer\n", "var inventory_panel: PanelContainer\nvar satchel_label: Label\n")
    data = replace_once(data, '''    var label := Label.new()
    label.text = "Travel Satchel\\n\\nFind stars, follow clues,\\nand commit progress at lamps.\\nI / ESC — Close"
    label.add_theme_color_override("font_color", Color("fff1c7"))
    _medieval(label, 18)
    inventory_panel.add_child(label)''', '''    satchel_label = Label.new()
    satchel_label.text = "Travel Satchel"
    satchel_label.custom_minimum_size.x = 248
    satchel_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    satchel_label.add_theme_color_override("font_color", Color("fff1c7"))
    _medieval(satchel_label, 16)
    inventory_panel.add_child(satchel_label)

func set_satchel_progress(frontier: int, frontier_total: int, woodland: int, woodland_total: int, at_checkpoint: int, clue: String) -> void:
    satchel_label.text = "Travel Satchel\\n\\nStars\\nVillage: %d / %d\\nWoodland: %d / %d\\nAt checkpoint: %d\\n\\nWoodland clue\\n%s\\n\\nLow ledge: hold S + D.\\nHigh ledge: hold Space twice.\\n\\nI / ESC — Close" % [frontier, frontier_total, woodland, woodland_total, at_checkpoint, clue]''')
    return data

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("baseline", type=Path)
    p.add_argument("--output", type=Path, default=Path("SK_T01_satchel_private.zip"))
    a = p.parse_args()
    if sha(a.baseline.read_bytes()) != BASE_SHA:
        p.error("Expected the exact owner-accepted T00 HUD ZIP.")
    changes = {"scripts/main.gd": patch_main, "scripts/ui_overlay.gd": patch_ui}
    a.output.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(a.baseline) as src, zipfile.ZipFile(a.output, "x") as dst:
        seen = set()
        for item in src.infolist():
            relative = item.filename.split("/", 1)[-1]
            data = src.read(item)
            if relative in changes:
                data = changes[relative](data)
                seen.add(relative)
            dst.writestr(item, data)
        if seen != set(changes):
            raise RuntimeError("Missing patch targets")
    with zipfile.ZipFile(a.baseline) as src, zipfile.ZipFile(a.output) as dst:
        assert dst.testzip() is None and src.namelist() == dst.namelist()
        difference = {n.split("/", 1)[-1] for n in src.namelist() if src.read(n) != dst.read(n)}
        assert difference == set(changes), difference
    print(a.output, sha(a.output.read_bytes()))

if __name__ == "__main__":
    main()
