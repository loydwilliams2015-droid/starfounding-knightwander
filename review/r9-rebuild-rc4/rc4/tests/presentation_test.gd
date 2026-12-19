extends SceneTree
const SCENE:=preload("res://rc4/expedition.tscn")
const SCRIPT:=preload("res://rc4/expedition.gd")
const FX:=preload("res://rc4/presentation.gd")
const STATE:=preload("res://rc3/combat_state.gd")
var world:Node2D
var n:=0
var failures:=0
func check(ok:bool,msg:String)->void:
    n+=1
    if ok:print("PASS: ",msg)
    else:failures+=1;printerr("FAIL: ",msg)
func frames(count:int)->void:
    for i in range(count):await physics_frame
func key(code:int)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;root.push_input(e)
func place(x:float,y:=450.0)->void:
    world.stage.demo.actor.global_position=Vector2(x,y)
    world.stage.demo.actor.velocity=Vector2.ZERO
func _initialize()->void:call_deferred("run")
func run()->void:
    world=SCENE.instantiate();root.add_child(world);current_scene=world
    await frames(15)
    var fx=world.fx
    check(fx.pool.size()==4 and fx.voices.size()==4,"fixed four-light and four-voice pools")
    check(fx.pool[0].texture==fx.pool[1].texture and fx.pool[0].texture==fx.pool[3].texture,"one reused radial texture")
    check(fx.pool[0].texture.get_width()==128 and fx.pool[0].texture.get_height()==128,"bounded radial texture size")
    check(not world.stage.lights[0].enabled and not world.stage.lights[1].enabled,"inherited lights disabled only in RC4 scene")
    check(world.marker_canvas.light_mask==2 and world.combat_canvas.light_mask==2 and fx.light_mask==2,"functional glyphs isolated from cosmetic lights")
    check(fx.surface_nodes.size()>=10 and fx.material_texture.normal_texture==FX.NORMAL and fx.material_texture.diffuse_texture==FX.DIFFUSE,"shared ART06 material on actual solid faces")
    for node in fx.surface_nodes:
        var body:Node=node.get_parent()
        var shape:CollisionShape2D
        for child in body.get_children():
            if child is CollisionShape2D:shape=child;break
        check(node.bounds.size==shape.shape.size and node.bounds.position==shape.position-shape.shape.size*0.5,"material overlay matches existing collider bounds")
    check(fx.pool.all(func(l):return not l.shadow_enabled),"no unverified shadow occluder load")
    check(FX.CUES.size()==7 and fx.ambient.stream.get_length()>3.99 and fx.ambient.stream.get_length()<4.01,"seven cues and four-second ambient loop")
    check(fx.ambient.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and fx.ambient.stream.loop_end==88200,"ambient stream has exact loop interval")
    for name in FX.CUES:check(FX.CUES[name].get_length()>0.10 and FX.CUES[name].get_length()<0.7,"valid imported cue "+name)
    check(not fx.audio_available and not fx.ambient.playing and fx.play_count==0,"headless route has no false physical playback")
    var initial:Dictionary=world.state.snapshot()
    key(KEY_Q);await frames(3)
    check(fx.mode==1 and fx.light_count()<=2 and fx.material_texture.normal_texture==null,"actual Q selects economy and removes normal allocation")
    check(fx.surface_nodes.all(func(node):return node.visible),"economy retains diffuse surfaces")
    key(KEY_Q);await frames(3)
    check(fx.mode==2 and fx.light_count()==0 and fx.surface_nodes.all(func(node):return not node.visible),"flat disables cosmetic lights and overlays")
    check(world.marker_canvas.visible and world.combat_canvas.visible and world.state.snapshot()==initial,"flat preserves functional glyph visibility and ledger")
    check(not fx.set_mode(-1) and not fx.set_mode(3) and fx.mode==2,"invalid quality request rejected")
    key(KEY_Q);await frames(3)
    check(fx.mode==0 and fx.material_texture.normal_texture==FX.NORMAL,"standard restores one shared normal map")
    check(world.state.snapshot()==initial,"all visual quality changes leave gameplay snapshot exact")
    for size in [Vector2(720,540),Vector2(960,540),Vector2(1260,540)]:
        var rect:Rect2=SCRIPT.hud_rect(size)
        check(Rect2(Vector2.ZERO,size).encloses(rect) and rect.size.y/size.y<0.23,"logical HUD bounds "+str(size))
    for l in [world.title_label,world.progress,world.guide,world.clue,world.controls,world.status_label]:
        var f:Font=l.get_theme_font("font")
        check(f.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x<=l.size.x+.1,"initial HUD text fits "+l.text)
    place(320);await frames(5)
    check(fx.event_counts.mark==1 and fx.dispatch_count==1,"real star collection generates one mark cue")
    await frames(20)
    check(fx.event_counts.mark==1,"lingering contact does not replay cue")
    key(KEY_U);await frames(2)
    var prior:int=fx.dispatch_count
    place(700);Input.action_press("sk_crouch");await frames(10)
    Input.action_release("sk_crouch")
    check(fx.muted and fx.event_counts.mark==2 and fx.dispatch_count==prior,"muted real pickup observed but dispatch suppressed")
    key(KEY_U);await frames(3)
    check(not fx.muted and fx.dispatch_count==prior,"unmute does not replay backlog")
    key(KEY_M);await frames(3)
    check(world.reduced_motion and FX.cue_radius(0,true)==FX.cue_radius(1,true),"motion reduction freezes cosmetic ring expansion")
    check(FX.cue_radius(0,false)<FX.cue_radius(1,false),"standard cosmetic animation expands locally")
    key(KEY_M)
    place(1360);await frames(5)
    key(KEY_K);await frames(4)
    check(fx.event_counts.cast==1 and fx.pool[1].enabled,"actual cast triggers cue intent and reuses bolt light")
    check(fx.pool[1].global_position.distance_to(world.bolts[0].pos)<.01,"bolt light tracks authoritative center")
    key(KEY_Q);await frames(2)
    check(fx.mode==1 and fx.light_count()<=2 and fx.pool[1].enabled,"economy retains functional bolt pool")
    key(KEY_Q);await frames(2)
    check(fx.mode==2 and fx.light_count()==0 and fx.effects.is_empty() and world.bolts.size()>0,"flat removes only cosmetics, live projectile persists")
    key(KEY_Q);await frames(50)
    check(fx.event_counts.hit==1 and world.state.hp[0]==1,"hit event observed exactly once in mixed quality")
    # Intentional isolated fixture creates a valid RC3 save. Loading must not replay its rewards.
    var path:="user://sk_rc4_test_%d_%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
    world.state.guardian_hit(0)
    for i in range(6):world.state.marks[i]=true
    place(1820);key(KEY_E);key(KEY_3);key(KEY_2);key(KEY_1)
    await frames(3)
    check(fx.event_counts.dispel==1 and fx.event_counts.shrine==1,"guardian and shrine events observed from authority")
    check(world.save_game(path),"RC3-compatible ledger saved to disposable test path")
    var saved:Dictionary=world.state.snapshot()
    var event_snapshot:Dictionary=fx.event_counts.duplicate()
    var dispatch:int=fx.dispatch_count
    check(world.load_game(path),"RC4 loads RC3-format snapshot")
    await frames(5)
    check(world.state.snapshot()==saved and fx.event_counts==event_snapshot and fx.dispatch_count==dispatch,"load synchronizes observer without historical cue spam")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    place(3500);await frames(60)
    check(fx.event_counts.hurt>=1 and world.state.health<3,"guardian contact dispatches local damage cue")
    place(2300,850);await frames(12)
    check(fx.event_counts.recover==1 and world.state.health==3,"fall recovery emits single cue and restores health")
    var stable:Dictionary=fx.event_counts.duplicate()
    await frames(20)
    check(fx.event_counts==stable and fx.effects.size()<=FX.MAX_EFFECTS,"no extra event replay after recovery")
    var id:int=world.get_instance_id()
    key(KEY_R);await frames(20)
    check(current_scene.get_instance_id()!=id and current_scene.fx.event_counts.mark==0 and current_scene.fx.effects.is_empty(),"replay creates clean observer")
    print("RC4_PRESENTATION_RESULT checks=",n," failures=",failures)
    quit(0 if failures==0 else 1)
