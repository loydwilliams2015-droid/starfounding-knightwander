extends SceneTree
const SCENE:=preload("res://rebuild/expedition.tscn")
const STATE:=preload("res://rebuild/expedition_state.gd")
const SAVE:=preload("res://rebuild/save_slot.gd")
var check_count:=0
var fails:=0
func check(ok:bool,msg:String)->void:
    check_count+=1
    if ok:print("PASS: ",msg)
    else:fails+=1;printerr("FAIL: ",msg)
func wait_frames(n:int)->void:
    for i in range(n):await physics_frame
func key(code:int,echo:=false)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;e.echo=echo;root.push_input(e)
func _initialize()->void:call_deferred("run")
func run()->void:
    var path:="user://sk_rc2_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
    var world=SCENE.instantiate();root.add_child(world);current_scene=world
    await wait_frames(15)
    check(not FileAccess.file_exists(path),"fresh isolated save namespace")
    check(world.state.interact(STATE.SHRINES[1])=="PREVIOUS","later puzzle cannot skip earlier")
    check(world.state.interact(STATE.SHRINES[0])=="MARKS","incomplete district rejected")
    check(world.state.press_symbol(1,STATE.SHRINES[0])=="INACTIVE","symbol without active puzzle refused")
    key(KEY_I);await wait_frames(2)
    check(world.inventory_visible and world.clue.text.contains("Gate 0/6"),"actual I displays district inventory")
    key(KEY_I);await wait_frames(2)
    check(not world.inventory_visible,"actual I hides inventory")
    # All following state injections are deliberate isolated fault cases.
    for i in range(6):world.state.marks[i]=true
    world.stage.demo.actor.global_position=STATE.SHRINES[0]
    key(KEY_E)
    check(world.state.active==0,"nearby eligible puzzle starts")
    key(KEY_3,true)
    check(world.state.step==0,"echo symbol ignored")
    key(KEY_3)
    check(world.state.step==1,"correct symbol advances")
    world.stage.demo.actor.global_position=Vector2(2100,450)
    await wait_frames(4)
    check(world.state.active==-1 and world.state.step==0,"move away cancels incomplete puzzle")
    world.stage.demo.actor.global_position=STATE.SHRINES[0]
    key(KEY_E);key(KEY_3);key(KEY_ESCAPE)
    check(world.state.active==-1 and world.state.step==0,"escape closes puzzle")
    key(KEY_E)
    for a in STATE.ANSWERS[0]:key(KEY_1+a-1)
    check(world.state.seals.size()==1 and world.state.score()==160,"first seal authority and derived score")
    world.stage.demo.actor.global_position=Vector2(2230,450)
    await wait_frames(8)
    check(world.state.marks.has(7),"native collider collects next-district star")
    var score:int=world.state.score()
    check(world.save_game(path) and FileAccess.file_exists(path),"explicit save writes new isolated slot")
    var data:=SAVE.load_data(path)
    var witness=STATE.new()
    check(witness.restore(data) and witness.snapshot()==world.state.snapshot(),"saved payload validates SHA and normalized exact ledger")
    world.stage.demo.actor.global_position=Vector2(2300,850)
    await wait_frames(12)
    check(world.state.recovery==1 and world.stage.demo.actor.is_on_floor(),"fall recovery executes once on actual floor")
    check(world.stage.demo.actor.global_position.distance_to(STATE.SHRINES[0])<2.0,"safe shrine checkpoint used")
    check(world.state.score()==score,"checkpoint retains consequences")
    var orig:Dictionary=world.state.snapshot()
    var invalid:=orig.duplicate(true);invalid["seals"]=[0,2]
    check(not world.state.restore(invalid) and world.state.snapshot()==orig,"noncontiguous shrine state rejected transactionally")
    invalid=orig.duplicate(true);invalid["marks"]=[0,0,1,2,3,4,5]
    check(not world.state.restore(invalid) and world.state.snapshot()==orig,"duplicate marks rejected")
    invalid=orig.duplicate(true);invalid["marks"]=[0,1,2,3,4]
    check(not world.state.restore(invalid) and world.state.snapshot()==orig,"seal missing prerequisite marks rejected")
    invalid=orig.duplicate(true);invalid["marks"]=[0.5]
    check(not world.state.restore(invalid) and world.state.snapshot()==orig,"fractional ID rejected")
    invalid=orig.duplicate(true);invalid["marks"]=[18]
    check(not world.state.restore(invalid) and world.state.snapshot()==orig,"out of range ID rejected")
    invalid=orig.duplicate(true);invalid["format"]="STAR07A"
    check(not world.state.restore(invalid) and world.state.snapshot()==orig,"legacy save format not interpreted")
    key(KEY_M)
    check(world.reduced_motion and world.strata[0].scroll_scale==Vector2.ZERO and world.strata[5].scroll_scale==Vector2.ONE,"motion toggle freezes distant parallax only")
    check(not world.stage.s29_lookahead_enabled and not world.stage.s30_vertical_enabled,"reduced motion removes anticipation")
    key(KEY_M)
    check(not world.reduced_motion and world.stage.s29_lookahead_enabled and world.stage.s30_vertical_enabled,"motion toggle restores camera anticipation")
    var id:int=world.get_instance_id()
    key(KEY_R);await wait_frames(20)
    var next=current_scene
    check(next!=null and next.get_instance_id()!=id and next.state.marks.is_empty(),"actual R restarts session cleanly")
    check(next.load_game(path),"fresh scene loads validated explicit slot")
    await wait_frames(8)
    check(next.state.score()==score and next.state.snapshot()==orig and next.state.active==-1,"resume restores exact marks/seals but not partial puzzle")
    check(next.stage.demo.actor.global_position.distance_to(STATE.SHRINES[0])<2.0 and next.stage.demo.actor.is_on_floor(),"resume uses safe checkpoint")
    check(next.save_game(path),"replacement save succeeds")
    var f:=FileAccess.open(path,FileAccess.WRITE);f.store_string('{"payload":"broken","sha256":"bad"}');f.close()
    check(not next.load_game(path) and next.state.snapshot()==orig,"corrupt file fails closed without mutating session")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    check(not FileAccess.file_exists(path),"disposable fixture removed")
    print("REBUILD_RECOVERY_RESULT checks=",check_count," failures=",fails)
    quit(0 if fails==0 else 1)
