extends SceneTree
const ROUTE := preload("res://rc1/route.tscn")
const SCRIPT := preload("res://rc1/route.gd")
const STATE := preload("res://rc0/route_state.gd")
var checks := 0
var fails := 0
func check(ok: bool, msg: String) -> void:
    checks += 1
    if ok: print("PASS: ",msg)
    else:
        fails += 1
        printerr("FAIL: ",msg)
func frames(n:int)->void:
    for i in range(n): await physics_frame
func key(code:int,echo:=false)->void:
    var ev := InputEventKey.new()
    ev.keycode = code
    ev.pressed = true
    ev.echo = echo
    root.push_input(ev)
func hud_fits(route: Node2D, stage_name: String)->void:
    var frame:Rect2 = Rect2(Vector2.ZERO,route.compact_panel.size)
    for l in [route.phase_label,route.progress_label,route.guidance_label,route.feedback_label,route.control_label]:
        var font:Font=l.get_theme_font("font")
        var fs:int=l.get_theme_font_size("font_size")
        var width:=font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
        check(width<=l.size.x+0.1 and frame.grow(0.1).encloses(l.get_rect()),"%s: fitting label %s"%[stage_name,l.text])
func _initialize()->void: call_deferred("run")
func run()->void:
    var route = ROUTE.instantiate()
    root.add_child(route)
    current_scene = route
    await frames(15)
    print("Logical viewport: ",root.get_visible_rect().size)
    for sz in [Vector2(720,540),Vector2(960,540),Vector2(1260,540)]:
        var r:Rect2 = SCRIPT.layout_for(sz)
        check(Rect2(Vector2.ZERO,sz).encloses(r),"safe HUD bounds at %s"%sz)
        check(r.size.y/sz.y<0.23,"HUD height under 23 percent at %s"%sz)
    print("HUD panel rect: ",route.compact_panel.get_rect()," visibility: ",route.compact_panel.visible)
    check(route.compact_panel.visible and route.compact_panel.size.x<=500.1,"compact HUD replaces RC0 banner")
    check(route.icon.texture==SCRIPT.DISCOVERY and route.shrine_status()=="SEALED","discovery icon and sealed shrine")
    check(SCRIPT.DISCOVERY.get_width()==256 and SCRIPT.COMPLETION.get_width()==256 and SCRIPT.CONSTELLATION.get_width()==256,"verified ART05 source texture sizes")
    check(route.next_mark()==0 and route.phase_index()==0 and route.guidance().contains("right"),"initial directional onboarding")
    hud_fits(route,"start")
    var idle_count:int=route.refresh_count
    await frames(20)
    check(route.refresh_count==idle_count,"idle presentation avoids repeated label assignment")
    key(KEY_E)
    check(route.notice.begins_with("Move closer") and route.feedback_label.text.contains("nearby"),"actual E event yields proximity feedback")
    key(KEY_E,true)
    check(route.state.collected.is_empty(),"echo cannot grant marks")
    # Deliberate state injection tests UI authority separately from continuous traversal.
    route.state.collect(0)
    route.refresh_hud()
    check(route.guidance().contains("Ctrl") and route.next_mark()==1,"crouch hint tied to missing mark")
    hud_fits(route,"arch")
    route.state.collect(1)
    route.refresh_hud()
    check(route.phase_index()==1 and route.guidance().contains("Space"),"phase two and jump hint tied to actual state")
    hud_fits(route,"jump")
    route.state.collect(3)
    route.state.collect(4)
    route.state.collect(5)
    route.refresh_hud()
    check(route.next_mark()==2 and route.phase_index()==1,"out-of-order pickup does not skip missing mark")
    route.stage.demo.actor.global_position=Vector2(1500,450)
    route.refresh_hud()
    check(route.guidance().contains("left"),"backtracking cue for missed airborne mark")
    route.state.collect(2)
    route.refresh_hud()
    check(route.phase_index()==2 and route.next_mark()==6,"last phase entered only when preceding marks found")
    for i in [6,7]: route.state.collect(i)
    route.refresh_hud()
    check(route.next_mark()==-1 and route.shrine_status()=="READY  ·  E" and not route.state.completed,"all marks readiness separated from completion")
    check(route.icon.texture==SCRIPT.DISCOVERY,"completion art not awarded prematurely")
    key(KEY_E)
    check(not route.state.completed,"E remains position-gated after all marks")
    route.stage.demo.actor.global_position=STATE.SHRINE
    key(KEY_E)
    check(route.state.completed and route.shrine_status()=="OPEN","actual E interaction opens shrine")
    check(route.icon.texture==SCRIPT.COMPLETION and route.phase_label.text=="Journey complete","completion texture and text redundant")
    var done_count:int=route.refresh_count
    key(KEY_E)
    check(route.refresh_count==done_count and route.state.collected.size()==8,"repeat E causes no duplicate presentation or marks")
    hud_fits(route,"complete")
    check(route.stage.camera.get_parent()==route.stage.demo.actor and route.stage.background_layers.size()==4,"inherited camera and parallax preserved")
    # Real SceneTree reload triggered by R, not a manual replacement.
    var old_id:int=route.get_instance_id()
    key(KEY_R)
    await frames(20)
    var next=current_scene
    check(next!=null and next.get_instance_id()!=old_id,"actual R event reloads scene exactly once")
    if next!=null and next.get_instance_id()!=old_id:
        check(next.state.collected.is_empty() and not next.state.completed and next.state.checkpoint_index==0,"replay resets session ledger")
        check(next.stage.demo.actor.global_position.distance_to(Vector2(190,450))<1.0,"replay restores spawn")
        check(next.icon.texture==SCRIPT.DISCOVERY and next.shrine_status()=="SEALED","replay restores visual initial state")
        var new_id:int=next.get_instance_id()
        key(KEY_R,true)
        await frames(5)
        check(current_scene.get_instance_id()==new_id,"echo restart ignored")
    print("RC1_PRESENTATION_RESULT checks=",checks," failures=",fails)
    quit(0 if fails==0 else 1)
