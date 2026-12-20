# REC01 held-out placement-gate checks

This is isolated QA for SK-REG-D01 R10, not a production patch or a playtest. From the root of the extracted REC01 recovery kit, place `heldout_gate_probe.gd` beside `project.godot` and run `godot --headless --path . --script heldout_gate_probe.gd` with Godot 4.7.2 stable. Two runs on seeds 1000–1015 at 4, 5 and 6 screens produced identical output: 384/384 assertions, 48 routes each. Evidence is synthetic, not based on native traversal. No game or artwork is included or changed.
