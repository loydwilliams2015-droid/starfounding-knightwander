extends SceneTree
const SCENE:=preload("res://rc3/expedition.tscn")
const STATE:=preload("res://rc3/combat_state.gd")
const OLD:=preload("res://rebuild/expedition_state.gd")
const SAVE:=preload("res://rebuild/save_slot.gd")
var world:Node2D
var n:=0
var failures:=0
func check(ok:bool,msg:String)->void:
    n+=1
    if ok:print("PASS: ",msg)
    else:failures+=1;printerr("FAIL: ",msg)
func frames(count:int)->void:
    for i in range(count):await physics_frame
func key(code:int,echo:=false)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;e.echo=echo;root.push_input(e)
func place(x:float,y:=450.0,left:=false)->void:
    world.stage.demo.actor.global_position=Vector2(x,y)
    world.stage.demo.actor.velocity=Vector2.ZERO
    world.stage.demo.adapter.visual.set_facing_left(left)
func _initialize()->void:call_deferred("run")
func run()->void:
    var path:="user://sk_rc3_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
    world=SCENE.instantiate();root.add_child(world);current_scene=world
    await frames(15)
    check(world.state.health==3 and world.state.defeated.is_empty(),"clean combat ledger and life")
    check(world.RC3_SLOT!=SAVE.PATH,"RC3 default slot distinct from RC2")
    check(world.state.guardian_hit(-1)=="IGNORED" and world.state.guardian_hit(3)=="IGNORED","out-of-range guardian IDs rejected")
    for i in range(145):
        key(KEY_K)
        await frames(1)
        if world.bolts.size()>world.MAX_BOLTS:
            check(false,"projectile cap exceeded")
            break
    check(world.bolts.size()<=world.MAX_BOLTS and world.shots<=9,"rapid press cannot exceed bounded cadence or live cap")
    await frames(70)
    check(world.bolts.is_empty() and world.expires>0,"unobstructed finite-range bolts expire")
    check(world.state.defeated.is_empty() and world.state.score()==0,"empty cast gives no reward")
    # The rest are deliberate position/ledger or collision-fixture injections.
    place(70,450,true);await frames(5)
    var blocks:int=world.solid_blocks
    key(KEY_K);await frames(30)
    check(world.solid_blocks==blocks+1,"left-facing projectile stops at actual boundary")
    # Inject a real temporary collision body between the cast and guardian.
    place(1400);await frames(5)
    world.stage.demo._add_platform(Vector2(1510,420),Vector2(24,60),Color("43375c"))
    var barrier:Node=world.stage.demo.get_child(world.stage.demo.get_child_count()-1)
    await frames(5)
    blocks=world.solid_blocks
    var hits:int=world.hits
    key(KEY_K);await frames(60)
    check(world.solid_blocks==blocks+1 and world.hits==hits,"real intervening solid absorbs cast before guardian")
    check(world.state.hp[0]==2,"occluded guardian not damaged")
    barrier.queue_free();await frames(5)
    # Facing left from the other side verifies bidirectional combat.
    place(1750,450,true);await frames(5)
    var prior_score:int=world.state.score()
    key(KEY_K);await frames(38)
    check(world.state.hp[0]==1,"left-facing unoccluded cast hits guardian")
    key(KEY_K);await frames(45)
    check(world.state.defeated.has(0) and world.state.score()==prior_score+50,"left-facing second cast dispels exactly once")
    check(world.state.guardian_hit(0)=="IGNORED" and world.state.score()==prior_score+50,"defeated guardian cannot be re-awarded")
    for i in range(6):world.state.marks[i]=true
    place(1820);key(KEY_E)
    check(world.state.active==0,"dispelled shrine permits puzzle when stars complete")
    var shots:int=world.shots
    key(KEY_K);await frames(20)
    check(world.shots==shots,"casting disabled during active puzzle")
    key(KEY_3);key(KEY_2);key(KEY_1)
    check(world.state.seals.has(0) and world.state.score()==210,"first shrine and guardian rewards exact")
    for i in range(6,12):world.state.marks[i]=true
    place(3680);key(KEY_E)
    check(world.state.active==-1 and world.notice.contains("guardian"),"six stars alone do not unlock guarded shrine")
    check(world.state.press_symbol(1,STATE.SHRINES[1])=="INACTIVE","guardian gate rejects puzzle bypass")
    # Demonstrate real contact damage, bounded invulnerability and actual recovery.
    place(3500);await frames(3)
    check(world.state.health==2 and world.state.hurt_ticks>0,"actual guardian contact damages one health")
    await frames(20)
    check(world.state.health==2,"persistent overlap cannot drain during immunity")
    await frames(40)
    check(world.state.health==1,"contact damages again only after immunity")
    await frames(55)
    check(world.state.recovery==1 and world.state.health==3,"third contact recovers at full health")
    check(world.stage.demo.actor.global_position.distance_to(STATE.SHRINES[0])<2.0 and world.stage.demo.actor.is_on_floor(),"recovery uses actual solved shrine floor")
    check(world.state.defeated.has(0) and world.state.marks.size()==12 and world.state.seals.size()==1 and world.state.score()==270,"recovery retains all consequences")
    # An alive guardian's partial HP and player injury are not saved.
    check(world.state.guardian_hit(1)=="HIT" and world.state.hp[1]==1,"partial guardian damage fixture")
    world.state.health=1
    check(world.save_game(path) and FileAccess.file_exists(path),"new isolated save slot written")
    var original:Dictionary=world.state.snapshot()
    var witness=STATE.new()
    check(witness.restore(SAVE.load_data(path)) and witness.snapshot()==original,"save contains exact validated combat ledger")
    check(witness.hp[1]==2 and witness.health==3,"save restores transient HP at safe defaults")
    var bad:=original.duplicate(true);bad["guardians"]=[]
    check(not world.state.restore(bad) and world.state.snapshot()==original,"sealed shrine without defeated guardian rejected transactionally")
    bad=original.duplicate(true);bad["guardians"]=[0,0]
    check(not world.state.restore(bad) and world.state.snapshot()==original,"duplicate guardian IDs rejected")
    bad=original.duplicate(true);bad["guardians"]=[0,3]
    check(not world.state.restore(bad) and world.state.snapshot()==original,"out-of-range guardian IDs rejected")
    bad=original.duplicate(true);bad["guardians"]=[0,1.5]
    check(not world.state.restore(bad) and world.state.snapshot()==original,"fractional guardian IDs rejected")
    check(not world.state.restore(OLD.new().snapshot()) and world.state.snapshot()==original,"RC2 data never interpreted as RC3")
    # Real input restart and then explicit test-file resume.
    var id:int=world.get_instance_id()
    key(KEY_R);await frames(20)
    world=current_scene
    check(world.get_instance_id()!=id and world.state.defeated.is_empty() and world.state.marks.is_empty(),"R starts clean combat session")
    key(KEY_K);await frames(4)
    check(world.bolts.size()==1,"before resume projectile exists")
    check(world.load_game(path) and world.state.snapshot()==original,"fresh scene resumes full saved ledger")
    check(world.bolts.is_empty() and world.cooldown==0 and world.state.health==3,"resume clears transient casts and restores health")
    await frames(8)
    check(world.stage.demo.actor.global_position.distance_to(STATE.SHRINES[0])<2.0,"resume restores safe checkpoint")
    check(world.state.hp[1]==2 and world.state.hp[0]==0,"resumed living guardian refreshed, dispelled one remains")
    # M toggles decorative motion, not functional patrol bounds.
    key(KEY_M);await frames(3)
    var p:Vector2=world.guardian_position(1)
    await frames(8)
    check(world.reduced_motion and world.guardian_position(1)!=p,"reduced motion retains consequential patrol")
    check(absf(world.guardian_position(1).x-STATE.ANCHORS[1].x)<=world.PATROL_RADIUS+0.01,"patrol bounded in reduced motion")
    key(KEY_M)
    var f:=FileAccess.open(path,FileAccess.WRITE);f.store_string('{"payload":"broken","sha256":"bad"}');f.close()
    check(not world.load_game(path) and world.state.snapshot()==original,"corrupt save refuses mutation")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    check(not FileAccess.file_exists(path),"test slot removed")
    print("RC3_FAULT_RESULT checks=",n," failures=",failures)
    quit(0 if failures==0 else 1)
