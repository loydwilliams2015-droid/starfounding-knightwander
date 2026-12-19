extends SceneTree
const SCENE:=preload("res://rc4/expedition.tscn")
const STATE:=preload("res://rebuild/expedition_state.gd")
var world:Node2D
var n:=0
var failures:=0
func check(ok:bool,msg:String)->void:
    n+=1
    if ok:print("PASS: ",msg)
    else:failures+=1;printerr("FAIL: ",msg)
func frames(count:int)->void:
    for i in range(count):await physics_frame
func travel(x:float,max_ticks:=600)->bool:
    Input.action_press("sk_right")
    for i in range(max_ticks):
        await physics_frame
        if world.stage.demo.actor.global_position.x>=x:
            Input.action_release("sk_right")
            await physics_frame
            return true
    Input.action_release("sk_right")
    return false
func jump_to(x:float)->bool:
    if not world.stage.demo.actor.is_on_floor():await frames(20)
    world.stage.demo.jump_queued=true
    Input.action_press("sk_right")
    await frames(5)
    var launched:bool=world.stage.demo.actor.velocity.y<0
    var reached:=await travel(x)
    await frames(60)
    return launched and reached and world.stage.demo.actor.is_on_floor()
func key(code:int,echo:=false)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;e.echo=echo
    root.push_input(e)
func guardian(id:int)->void:
    var initial:int=world.state.score()
    var fired:int=world.shots
    key(KEY_K)
    key(KEY_K,true)
    await frames(8)
    key(KEY_K)
    await frames(14)
    check(world.shots==fired+1,"guardian %d cast cooldown and echo protection"%id)
    key(KEY_K)
    await frames(65)
    check(world.shots==fired+2,"guardian %d two actual K projectiles"%id)
    check(world.state.defeated.has(id),"guardian %d dispelled by native swept casts"%id)
    check(world.state.score()==initial+50,"guardian %d reward exactly once"%id)
    check(world.state.health==3,"guardian %d defeated without contact damage"%id)
func puzzle(i:int)->void:
    check(world.state.district_count(i)==6,"district %d six stars physically collected"%i)
    check(world.state.next_shrine()==i,"district %d is next puzzle"%i)
    key(KEY_E)
    check(world.state.active==i,"E opens nearby shrine %d"%i)
    var first:int=STATE.ANSWERS[i][0]
    key(KEY_1+(first%3))
    check(world.state.step==0 and not world.state.seals.has(i),"wrong symbol resets only puzzle %d"%i)
    for a in STATE.ANSWERS[i]:key(KEY_1+a-1)
    check(world.state.seals.has(i) and world.state.active==-1,"three correct symbols solve shrine %d"%i)
    check(world.state.checkpoint()==STATE.SHRINES[i],"checkpoint follows solved shrine %d"%i)
func _initialize()->void:call_deferred("run")
func run()->void:
    world=SCENE.instantiate();root.add_child(world);current_scene=world
    await frames(15)
    var mode:=int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size()>0 else 0
    for i in range(mode):key(KEY_Q)
    if mode==2:key(KEY_U)
    check(world.fx.mode==mode,"actual Q selects requested quality mode")
    check(world.fx.muted==(mode==2),"actual U selects mute for flat route")
    check(world.stage.demo.actor.is_on_floor(),"native spawn")
    check(world.strata.size()==6 and world.stage.background_layers.size()==4,"new six strata and original four retained")
    check(world.stage.camera.get_parent()==world.stage.demo.actor,"original camera ownership")
    key(KEY_E)
    check(world.state.active==-1,"remote E refused")
    check(await travel(450),"walk first approach")
    check(world.state.marks.has(0),"first ground star")
    Input.action_press("sk_crouch");await frames(5)
    check(world.stage.demo.adapter.crouched,"crouch one")
    check(await travel(985),"first arch traversed")
    Input.action_release("sk_crouch");await frames(10)
    check(world.state.marks.has(1),"first arch star")
    check(await travel(1030),"first jump approach")
    check(not world.state.marks.has(2),"first elevated mark not gained on ground")
    check(await jump_to(1125),"jump first air star")
    check(world.state.marks.has(2),"first air star contact")
    check(await travel(1395),"first guardian casting approach")
    await guardian(0)
    check(await travel(1820),"first shrine approach")
    await puzzle(0)
    check(await travel(2360),"second jump approach")
    check(not world.state.marks.has(8),"second elevated mark not gained on ground")
    check(await jump_to(2470),"jump second air star")
    check(world.state.marks.has(8),"second air star contact")
    check(await travel(2780),"second arch approach")
    Input.action_press("sk_crouch");await frames(5)
    check(await travel(3260),"second arch traversed")
    Input.action_release("sk_crouch");await frames(10)
    check(world.state.marks.has(10),"second arch star")
    await guardian(1)
    check(await travel(3680),"cross original-to-reconstructed ground seam")
    await puzzle(1)
    check(await travel(4050),"third jump approach")
    check(not world.state.marks.has(13),"third elevated mark not gained on ground")
    check(await jump_to(4145),"jump third air star")
    check(world.state.marks.has(13),"third air star contact")
    check(await travel(4380),"third arch approach")
    Input.action_press("sk_crouch");await frames(5)
    check(await travel(4870),"third arch traversed")
    Input.action_release("sk_crouch");await frames(10)
    check(world.state.marks.has(15),"third arch star")
    check(await travel(5230),"fourth jump approach")
    check(not world.state.marks.has(17),"fourth elevated mark not gained on ground")
    check(await jump_to(5325),"jump fourth air star")
    check(world.state.marks.has(17),"fourth air star contact")
    await guardian(2)
    check(await travel(5520),"final shrine approach")
    await puzzle(2)
    check(world.state.finished() and world.state.total()==18 and world.state.score()==630,"complete three-shrine / three-guardian expedition and score")
    key(KEY_E);key(KEY_1)
    check(world.state.score()==630,"completed shrine cannot award duplicate score")
    check(world.stage.demo.art_driver.is_visual_valid() and world.stage.demo.adapter.pose_geometry_verified(),"inherited actor and pose geometry retained")
    for l in [world.title_label,world.progress,world.guide,world.clue,world.controls]:
        var font:Font=l.get_theme_font("font")
        check(font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x<=l.size.x+0.1,"terminal HUD fits: "+l.text)
    await frames(2)
    for pair in [["mark",18],["cast",6],["hit",6],["dispel",3],["shrine",3],["hurt",0],["recover",0]]:
        check(world.fx.event_counts[pair[0]]==pair[1],"gameplay observer count "+pair[0])
    check(world.fx.peak_lights<=[4,2,0][mode],"quality light budget enforced throughout traversal")
    check(world.fx.peak_effects<=(0 if mode==2 else 8),"cosmetic effect budget")
    check(world.fx.play_count==0 and not world.fx.audio_available,"headless route does not pretend to play audio")
    check(world.fx.dispatch_count==(0 if mode==2 else 36),"audible cue dispatch intent coalesced, muted route no dispatch")
    print("RC4_ROUTE_RESULT mode=",mode," peak_lights=",world.fx.peak_lights," peak_effects=",world.fx.peak_effects," dispatch=",world.fx.dispatch_count," checks=",n," failures=",failures," marks=",world.state.total()," seals=",world.state.seals.size()," guardians=",world.state.defeated.size()," score=",world.state.score()," ticks=",world.ticks," pos=",world.stage.demo.actor.global_position)
    quit(0 if failures==0 else 1)
