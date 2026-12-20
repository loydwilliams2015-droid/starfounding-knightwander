extends SceneTree
# Actual input for opening and collecting. Fixture state for read-only presentation cases.
var world
var checks := 0
var failures := 0

func _initialize():
    call_deferred("run")

func frames(n):
    for i in range(n): await physics_frame

func key(code, down):
    var ev := InputEventKey.new()
    ev.physical_keycode = code
    ev.keycode = code
    ev.pressed = down
    Input.parse_input_event(ev)

func tap(code):
    key(code,true)
    await frames(2)
    key(code,false)
    await frames(3)

func check(ok,label):
    checks += 1
    if not ok: failures += 1
    print("PASS " if ok else "FAIL ",label)

func text_now():
    return world.ui_overlay.satchel_label.text

func model():
    return [world.score, world.collected_ids.duplicate(true), world.checkpoint_collected.duplicate(true),
        world.branch_armed,world.branch_open,world.branch_discovered,world.ended,world.star_nodes.size()]

func run():
    world = load("res://scenes/main.tscn").instantiate()
    root.add_child(world)
    await frames(36)
    var before = model()
    check(not world.ui_overlay.inventory_panel.visible,"satchel hidden during play")
    await tap(KEY_I)
    check(world.inventory_open and world.ui_overlay.inventory_panel.visible,"I opens actual satchel")
    check(world.player.controls_locked,"modal locks gameplay")
    check("Village: 0 / 21" in text_now() and "Woodland: 0 / 21" in text_now(),"initial regional counts")
    check("At checkpoint: 0" in text_now(),"initial checkpoint count")
    check("Find the woodland lever (E)." in text_now(),"initial clue")
    check(model()==before,"opening does not mutate progression")
    var panel: Control = world.ui_overlay.inventory_panel
    check(panel.position.x+panel.size.x <= 960.0 and panel.position.y+panel.size.y <= 540.0,"initial logical viewport bounds")
    await tap(KEY_ESCAPE)
    check(not world.inventory_open and not world.ui_overlay.inventory_panel.visible,"Escape restores playing view")
    await frames(8)
    key(KEY_S,true)
    key(KEY_D,true)
    await frames(210)
    key(KEY_S,false)
    key(KEY_D,false)
    await frames(15)
    check(world.collected_ids.size()>0,"physical crouch route picks up star")
    await tap(KEY_I)
    check("Village: %d / 21" % world.collected_ids.size() in text_now(),"collected count on real input")
    check("At checkpoint: %d" % world.checkpoint_collected.size() in text_now(),"checkpoint count separate")
    await tap(KEY_I)
    check(not world.inventory_open,"I closes")
    # The following are presenter fixtures, not gameplay completion evidence.
    world.branch_armed = true
    world._refresh_satchel()
    check("Aim magic (K) at the rune." in text_now(),"armed clue")
    world.branch_open = true
    world._refresh_satchel()
    check("Collect the relic beyond the gate." in text_now(),"open clue")
    world.branch_discovered = true
    world._refresh_satchel()
    check("Woodland relic discovered." in text_now(),"discovered clue")
    for id in world.star_positions:
        world.collected_ids[id] = true
    world.ended = true
    world._refresh_satchel()
    check("Village: 21 / 21" in text_now() and "Woodland: 21 / 21" in text_now(),"complete regional counts")
    check("Close satchel; E replays." in text_now(),"completion cue")
    await tap(KEY_I)
    await process_frame
    check(panel.position.x+panel.size.x <= 960.0 and panel.position.y+panel.size.y <= 540.0,"longest tested logical viewport bounds")
    await tap(KEY_ESCAPE)
    world._restore_checkpoint("Probe restore")
    await frames(4)
    await tap(KEY_I)
    check("Find the woodland lever (E)." in text_now() and not "Close satchel; E replays." in text_now(),"checkpoint rollback resets clue")
    check("Village: %d / 21" % world.collected_ids.size() in text_now(),"rollback count")
    print("T01_SATCHEL checks=",checks," failures=",failures)
    quit(int(failures>0))
