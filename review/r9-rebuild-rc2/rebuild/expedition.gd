extends Node2D
## New campaign scene. Exact inherited S33 movement, pose driver and camera code.
const STAGE:=preload("res://scenes/sk_s25_visual_reintegration.tscn")
const STATE:=preload("res://rebuild/expedition_state.gd")
const SAVE:=preload("res://rebuild/save_slot.gd")
const LAYER:=preload("res://rebuild/stratum.gd")
const MARK:=preload("res://rebuild/assets/celestial_mark.svg")
const DISCOVERY:=preload("res://rebuild/assets/seal_discovery.svg")
const CONSTELLATION:=preload("res://rebuild/assets/constellation.svg")
const OPEN:=preload("res://rebuild/assets/seal_complete.svg")
const PLUM:=Color("43375c")
const GOLD:=Color("d8b66d")
const AQUA:=Color("86d4c3")
const CREAM:=Color("f0e4cc")
const WIDTH:=5760.0
var stage:Node2D
var state=STATE.new()
var strata:Array[Parallax2D]=[]
var marker_canvas:Node2D
var hud:Panel
var title_label:Label
var progress:Label
var guide:Label
var clue:Label
var controls:Label
var notice:=""
var notice_timer:=0.0
var restart_pending:=false
var reduced_motion:=false
var inventory_visible:=false
var ticks:=0
var last_text:=""
func _ready()->void:
    stage=STAGE.instantiate()
    add_child(stage)
    stage.set_readability_mode(true)
    stage.set_surface_separation(true)
    stage.get_node("S25PresentationHUD").visible=false
    # Four inherited QA backgrounds remain unchanged on disk; this separate
    # reconstruction uses six new decorative, horizontally repeating strata.
    for p in stage.background_layers:p.hide()
    stage.foreground.hide()
    for i in range(6):
        var p:=Parallax2D.new()
        p.name="RebuildStratum%d"%i
        p.scroll_scale=Vector2([0.03,0.16,0.38,0.57,0.76,1.0][i],[0.0,0.10,0.24,0.40,0.56,1.0][i])
        p.repeat_size=Vector2(960,0)
        p.repeat_times=3
        p.z_index=-18+i if i<5 else 8
        add_child(p)
        var art:=Node2D.new();art.set_script(LAYER);art.kind=i
        p.add_child(art)
        strata.append(p)
    # The S33 floor covers x=0..3450. Extend it with overlapping colliders.
    for x in [3890.0,4790.0,5590.0]:
        stage.demo._add_platform(Vector2(x,495),Vector2(920,90),Color("433d50"))
    # Crouching headroom at the recovered 70 px specification.
    for x in [3030.0,4630.0]:
        stage.demo._add_platform(Vector2(x,350),Vector2(380,60),Color("675574"))
    stage.demo._add_platform(Vector2(-35,220),Vector2(60,1000),PLUM)
    stage.demo._add_platform(Vector2(WIDTH+35,220),Vector2(60,1000),PLUM)
    process_physics_priority=10
    marker_canvas=Node2D.new();marker_canvas.z_index=9;add_child(marker_canvas)
    marker_canvas.draw.connect(draw_markers)
    make_hud()
    refresh_hud()
func make_hud()->void:
    var layer:=CanvasLayer.new();layer.layer=10;add_child(layer)
    hud=Panel.new();layer.add_child(hud)
    var style:=StyleBoxFlat.new()
    style.bg_color=Color("21182f",0.96);style.border_color=Color("7d6a92")
    style.set_border_width_all(1);style.set_corner_radius_all(6)
    hud.add_theme_stylebox_override("panel",style);hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
    title_label=label_at(17,GOLD)
    progress=label_at(14,CREAM)
    guide=label_at(14,CREAM)
    clue=label_at(13,AQUA)
    controls=label_at(11,Color("c8bde8"))
    get_viewport().size_changed.connect(layout)
    layout()
func label_at(size:int,color:Color)->Label:
    var l:=Label.new();hud.add_child(l)
    l.mouse_filter=Control.MOUSE_FILTER_IGNORE;l.clip_text=true
    l.add_theme_font_size_override("font_size",size);l.add_theme_color_override("font_color",color)
    return l
func layout()->void:
    var w:=get_viewport_rect().size.x
    hud.position=Vector2(12,10);hud.size=Vector2(minf(620,w-24),120)
    for i in range(5):
        var l:Label=[title_label,progress,guide,clue,controls][i]
        l.position=Vector2(12,[7.0,30.0,51.0,73.0,98.0][i])
        l.size=Vector2(hud.size.x-24,[23.0,21.0,21.0,21.0,16.0][i])
func body_rect()->Rect2:
    var c:CollisionShape2D=stage.demo.adapter.collider
    return Rect2(stage.demo.actor.global_position+c.position-c.shape.size*0.5,c.shape.size)
func _physics_process(dt:float)->void:
    if stage==null:return
    ticks+=1
    var actor:CharacterBody2D=stage.demo.actor
    if actor.global_position.y>720:
        actor.global_position=state.recover();actor.velocity=Vector2.ZERO
        tell("Checkpoint restored. Stars and seals retained.")
    if state.active>=0 and state.near(actor.global_position)!=state.active:
        state.cancel();tell("Constellation closed. Return to its shrine.")
    var n:int=state.collect_contact(body_rect())
    if n>0:
        tell("Star recovered.");marker_canvas.queue_redraw()
    if notice_timer>0:notice_timer=maxf(0,notice_timer-dt)
    refresh_hud()
func tell(msg:String)->void:
    notice=msg;notice_timer=3.0
func interaction()->String:
    var code:String=state.interact(stage.demo.actor.global_position)
    match code:
        "FAR":tell("Find a shrine before pressing E.")
        "PREVIOUS":tell("Resolve the earlier shrine first.")
        "MARKS":tell("Recover all six stars in this district.")
        "OPEN":tell("This constellation is already restored.")
        "PUZZLE":tell("Read the clue. Enter three symbols.")
    refresh_hud();return code
func symbol(key:int)->String:
    var code:String=state.press_symbol(key,stage.demo.actor.global_position)
    match code:
        "WRONG":tell("Incorrect order. Try the clue again.")
        "CORRECT":tell("Aligned symbol.")
        "SEALED":tell("Constellation restored. Checkpoint set.")
        "FINISHED":tell("Expedition complete! Thank you for testing.")
    marker_canvas.queue_redraw();refresh_hud()
    return code
func save_game(path:String=SAVE.PATH)->bool:
    var ok:=SAVE.save_data(state.snapshot(),path)
    tell("Expedition saved." if ok else "Save failed; current session retained.")
    return ok
func load_game(path:String=SAVE.PATH)->bool:
    if not state.restore(SAVE.load_data(path)):
        tell("No valid recovery save found.");return false
    stage.demo.actor.global_position=state.checkpoint();stage.demo.actor.velocity=Vector2.ZERO
    marker_canvas.queue_redraw()
    tell("Expedition resumed.");return true
func _input(event:InputEvent)->void:
    if not event is InputEventKey or not event.pressed or event.echo:return
    var code:int=event.keycode if event.keycode!=0 else event.physical_keycode
    match code:
        KEY_E:interaction()
        KEY_1,KEY_2,KEY_3:symbol(code-KEY_1+1)
        KEY_ESCAPE:state.cancel();inventory_visible=false;tell("Constellation closed.")
        KEY_I:inventory_visible=not inventory_visible
        KEY_P:save_game()
        KEY_L:load_game()
        KEY_M:
            reduced_motion=not reduced_motion
            # Disable only camera anticipation and decorative parallax offsets.
            stage.set_s32_auto_camera_tracking(not reduced_motion)
            if reduced_motion:stage.camera.offset=Vector2.ZERO
            for i in range(strata.size()):
                strata[i].scroll_scale=(Vector2.ONE if i==5 else Vector2.ZERO) if reduced_motion else Vector2([0.03,0.16,0.38,0.57,0.76,1.0][i],[0.0,0.10,0.24,0.40,0.56,1.0][i])
            tell("Reduced motion: %s"%("on" if reduced_motion else "off"))
        KEY_R:
            if not restart_pending:
                restart_pending=true
                get_tree().reload_current_scene.call_deferred()
        _:return
    get_viewport().set_input_as_handled()
func draw_markers()->void:
    for i in range(STATE.MARKS.size()):
        if state.marks.has(i):continue
        var p:Vector2=STATE.MARKS[i]
        marker_canvas.draw_texture_rect(MARK,Rect2(p-Vector2(18,18),Vector2(36,36)),false)
    for i in range(STATE.SHRINES.size()):
        var p:Vector2=STATE.SHRINES[i]
        var restored:bool=state.seals.has(i)
        var ready:bool=state.district_count(i)==6 and state.next_shrine()==i
        var rim:=AQUA if restored else GOLD if ready else Color("b9a8d2")
        marker_canvas.draw_rect(Rect2(p-Vector2(42,110),Vector2(84,110)),PLUM)
        marker_canvas.draw_rect(Rect2(p-Vector2(42,110),Vector2(84,110)),rim,false,2)
        marker_canvas.draw_texture_rect(OPEN if restored else CONSTELLATION if ready else DISCOVERY,Rect2(p-Vector2(31,98),Vector2(62,62)),false)
        var t:="OPEN" if restored else "READY · E" if ready else "SEALED"
        marker_canvas.draw_string(ThemeDB.fallback_font,p-Vector2(29,19),t,HORIZONTAL_ALIGNMENT_LEFT,-1,12,rim)
        marker_canvas.draw_string(ThemeDB.fallback_font,p-Vector2(55,124),STATE.NAMES[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14,rim)
func refresh_hud()->void:
    if hud==null:return
    var d:int=state.next_shrine()
    var title_text:String="EXPEDITION COMPLETE" if d<0 else STATE.NAMES[d].to_upper()
    var stats:String="Stars %d / 18   |   Constellations %d / 3   |   Score %d"%[state.total(),state.seals.size(),state.score()]
    var hint:String=""
    var prompt:String=""
    if state.finished():
        hint="All constellations restored. R replay, P save."
    elif state.active>=0:
        hint="%s    (%d / 3)"%[STATE.CLUES[state.active],state.step]
        prompt="1 Sun    2 Star    3 Moon    •    Esc close"
        if notice_timer>0 and notice=="Incorrect order. Try the clue again.":prompt+="   |   Wrong: reset"
        elif notice_timer>0 and notice=="Aligned symbol.":prompt+="   |   Aligned"
    else:
        var next:=state.next_mark()
        var target:Vector2=STATE.SHRINES[d] if state.district_count(d)==6 else STATE.MARKS[next]
        var dir:="left" if target.x<stage.demo.actor.global_position.x-50 else "right" if target.x>stage.demo.actor.global_position.x+50 else "nearby"
        if state.district_count(d)==6:hint="Shrine %s • E interact"%dir
        elif next in [1,10,15]:hint="Low arch %s • hold Ctrl to crouch"%dir
        elif next in [2,8,13,17]:hint="High star %s • Space jump"%dir
        else:hint="Next star %s"%dir
    if prompt.is_empty() and inventory_visible:
        prompt="Inventory  •  Gate %d/6   Court %d/6   Observatory %d/6"%[state.district_count(0),state.district_count(1),state.district_count(2)]
    if prompt.is_empty():prompt=notice if notice_timer>0 else "Recover six stars in each district to restore its constellation."
    var controls_text:="A/D move   Ctrl crouch   Space jump   E shrine   I items   P save   L load   M motion   R replay"
    var sig:="|".join([title_text,stats,hint,prompt,controls_text])
    if sig==last_text:return
    last_text=sig;title_label.text=title_text;progress.text=stats;guide.text=hint;clue.text=prompt;controls.text=controls_text
