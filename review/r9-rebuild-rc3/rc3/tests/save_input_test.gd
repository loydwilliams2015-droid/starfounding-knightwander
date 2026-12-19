extends SceneTree
const SCENE:=preload("res://rc3/expedition.tscn")
const STATE:=preload("res://rc3/combat_state.gd")
const SAVE:=preload("res://rebuild/save_slot.gd")
var checks:=0
var fails:=0
func check(ok:bool,msg:String)->void:
    checks+=1
    if ok:print("PASS: ",msg)
    else:fails+=1;printerr("FAIL: ",msg)
func frame(n:int)->void:
    for i in range(n):await physics_frame
func key(code:int)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;root.push_input(e)
func _initialize()->void:call_deferred("run")
func run()->void:
    # The harness MUST provide a fresh isolated XDG_DATA_HOME.
    var expected:=OS.get_environment("SK_RC3_TEST_DATA_HOME")
    var actual:=ProjectSettings.globalize_path("user://")
    if expected.is_empty() or not actual.begins_with(expected.path_join("")):
        printerr("Save-input test refused nonisolated user directory: ",actual)
        quit(2);return
    var world=SCENE.instantiate();root.add_child(world);current_scene=world
    await frame(12)
    check(not FileAccess.file_exists(world.RC3_SLOT) and not FileAccess.file_exists(SAVE.PATH),"fresh private test data directory")
    world.state.guardian_hit(0);world.state.guardian_hit(0)
    for i in range(6):world.state.marks[i]=true
    world.stage.demo.actor.global_position=STATE.SHRINES[0]
    key(KEY_E);key(KEY_3);key(KEY_2);key(KEY_1)
    check(world.state.seals.has(0),"valid fixture for P/L input")
    var snapshot:Dictionary=world.state.snapshot()
    key(KEY_P);await frame(3)
    check(FileAccess.file_exists(world.RC3_SLOT),"actual P writes RC3 namespace")
    check(not FileAccess.file_exists(SAVE.PATH),"actual P leaves RC2 namespace untouched")
    key(KEY_R);await frame(12)
    world=current_scene
    check(world.state.defeated.is_empty(),"actual R discards in-session progress")
    key(KEY_L);await frame(12)
    check(world.state.snapshot()==snapshot and world.state.health==3,"actual L restores validated combat ledger")
    check(world.stage.demo.actor.global_position.distance_to(STATE.SHRINES[0])<2.0,"actual L returns solved checkpoint")
    check(not FileAccess.file_exists(SAVE.PATH),"actual L never creates RC2 slot")
    print("RC3_SAVE_INPUT_RESULT checks=",checks," failures=",fails," directory=",actual)
    quit(0 if fails==0 else 1)
