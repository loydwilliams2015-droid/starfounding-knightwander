extends SceneTree
const SCENE:=preload("res://rc5/expedition.tscn")
var world:Node2D
var checks:=0
var failures:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
    checks+=1
    if ok:print("PASS: ",msg)
    else:failures+=1;printerr("FAIL: ",msg)
func frames(n:int)->void:
    for i in range(n):await physics_frame
func key(code:int)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;root.push_input(e)
func audit_view(requested:Vector2i,expected:Vector2)->void:
    var ledger:Dictionary=world.state.snapshot()
    var actor:Vector2=world.stage.demo.actor.global_position
    var pose:Rect2=world.body_rect()
    var tex:Texture2D=world.stage.demo.art_driver.overlay.texture
    root.size=requested
    await frames(4)
    world.stage.camera.force_update_scroll()
    var view:Vector2=root.get_visible_rect().size
    check(view.is_equal_approx(expected),"window %s gives logical %s"%[requested,view])
    check(world.state.snapshot()==ledger,"resize leaves committed state unchanged")
    check(world.stage.demo.actor.global_position.distance_to(actor)<0.1 and world.body_rect().size==pose.size,"resize leaves actor and collider unchanged")
    check(world.stage.demo.art_driver.overlay.texture==tex and world.stage.demo.art_driver.is_visual_valid(),"resize leaves validated sprite texture and scale unchanged")
    check(world.stage.camera.get_parent()==world.stage.demo.actor and world.stage.camera.zoom==Vector2.ONE,"camera ownership and zoom protected")
    check(is_equal_approx(world.stage.demo.adapter.standing_height/view.y,120.0/540.0),"standing body nominal scale 22.22 percent")
    var hud:=Rect2(world.hud.position,world.hud.size)
    check(Rect2(Vector2.ZERO,view).encloses(hud),"HUD inside protected view")
    var transform:Transform2D=root.get_canvas_transform()
    var sprite:Sprite2D=world.stage.demo.art_driver.overlay
    var local:Rect2=sprite.get_rect()
    var projected:=Rect2(transform*(sprite.global_transform*local.position),local.size)
    check(Rect2(Vector2.ZERO,view).encloses(projected) and not hud.intersects(projected),"full source sprite bounds clear of HUD (no pixel art extracted)")
    for l in [world.title_label,world.progress,world.guide,world.clue,world.controls,world.secondary_controls,world.status_label]:
        var font:Font=l.get_theme_font("font")
        var size:int=l.get_theme_font_size("font_size")
        check(font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=l.size.x+.1 and font.get_height(size)<=l.size.y+1.0,"fit width + height: "+l.text)
func run()->void:
    var old_scale:=root.content_scale_size
    var old_aspect:=root.content_scale_aspect
    var old_mode:=root.content_scale_mode
    root.size=Vector2i(1280,720)
    world=SCENE.instantiate();root.add_child(world);current_scene=world
    await frames(20)
    check(root.content_scale_aspect==Window.CONTENT_SCALE_ASPECT_KEEP_HEIGHT and root.content_scale_size==Vector2i(720,540),"RC5 selects protected-height stretch")
    var fit_before:int=world.fit_recomputations
    await frames(12)
    check(world.fit_recomputations==fit_before,"unchanged HUD does not repeat font measurement")
    await audit_view(Vector2i(960,720),Vector2(720,540))
    check(world.fit_recomputations>fit_before,"layout width change invalidates font-fit cache")
    await audit_view(Vector2i(1280,720),Vector2(960,540))
    await audit_view(Vector2i(1680,720),Vector2(1260,540))
    await audit_view(Vector2i(540,720),Vector2(720,540))
    key(KEY_Q);key(KEY_U);key(KEY_M)
    await frames(4)
    await audit_view(Vector2i(1680,720),Vector2(1260,540))
    check(world.fx.mode==1 and world.fx.muted and world.reduced_motion,"resize preserves quality, mute and motion controls")
    for i in range(6):world.state.marks[i]=true
    world.state.guardian_hit(0);world.state.guardian_hit(0)
    world.stage.demo.actor.global_position=Vector2(1820,450)
    await frames(5)
    key(KEY_E);key(KEY_3)
    check(world.state.active==0 and world.state.step==1,"fixture opens puzzle with first correct symbol")
    await audit_view(Vector2i(960,720),Vector2(720,540))
    check(world.state.active==0 and world.state.step==1,"resize preserves active puzzle and symbol progress")
    key(KEY_2);key(KEY_1)
    check(world.state.seals.has(0),"puzzle completes after resizing")
    var previous:=world.get_instance_id()
    key(KEY_R);await frames(10)
    world=current_scene
    check(is_instance_valid(world) and world.get_instance_id()!=previous,"actual R reloads RC5 scene")
    check(world.state.total()==0 and world.state.seals.is_empty() and world.fx.mode==0,"replay resets expedition and presentation")
    check(root.get_visible_rect().size.is_equal_approx(Vector2(720,540)) and root.content_scale_aspect==Window.CONTENT_SCALE_ASPECT_KEEP_HEIGHT,"replay keeps protected viewport")
    current_scene=null;world.free();await process_frame
    check(root.content_scale_size==old_scale and root.content_scale_aspect==old_aspect and root.content_scale_mode==old_mode,"exit restores incumbent window scale settings")
    print("RC5_FRAMING_RESULT checks=",checks," failures=",failures)
    quit(0 if failures==0 else 1)
