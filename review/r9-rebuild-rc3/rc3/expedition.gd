extends "res://rebuild/expedition.gd"
## RC3 combat is a bounded additive scene, keeping all RC2 source files intact.
const CSTATE:=preload("res://rc3/combat_state.gd")
const GUARDIAN:=preload("res://rc3/assets/guardian.svg")
const DORMANT:=preload("res://rc3/assets/guardian_dormant.svg")
const BOLT:=preload("res://rc3/assets/star_bolt.svg")
const RC3_SLOT:="user://sk_reconstructed_rc3_slot.json"
const COOLDOWN:=18
const MAX_BOLTS:=4
const BOLT_SPEED:=510.0
const BOLT_RANGE:=460.0
const PATROL_RADIUS:=36.0
const GUARD_SIZE:=Vector2(52,56)
var combat_canvas:Node2D
var bolts:Array[Dictionary]=[]
var cast_queued:=false
var cooldown:=0
var shots:=0
var solid_blocks:=0
var hits:=0
var expires:=0

func _ready()->void:
    state=CSTATE.new()
    super._ready()
    combat_canvas=Node2D.new()
    combat_canvas.z_index=10
    combat_canvas.draw.connect(draw_combat)
    add_child(combat_canvas)
    tell("K casts a star bolt. Dispel each guardian before its shrine.")
    refresh_hud()

func guardian_position(id:int)->Vector2:
    var anchor:Vector2=CSTATE.ANCHORS[id]
    var phase:=float((ticks+id*53)%240)/240.0
    var wave:=1.0-4.0*absf(phase-0.5)
    return anchor+Vector2(wave*PATROL_RADIUS,-28)

func guardian_bounds(id:int)->Rect2:
    return Rect2(guardian_position(id)-GUARD_SIZE*0.5,GUARD_SIZE)

func _input(event:InputEvent)->void:
    if not event is InputEventKey or not event.pressed or event.echo:return
    var code:int=event.keycode if event.keycode!=0 else event.physical_keycode
    match code:
        KEY_K:
            if state.active>=0:tell("Close the constellation before casting.")
            elif not state.finished():cast_queued=true
        KEY_P:save_game(RC3_SLOT)
        KEY_L:load_game(RC3_SLOT)
        _:
            super._input(event);return
    get_viewport().set_input_as_handled()

func interaction()->String:
    var result:String=super.interaction()
    if result=="GUARDIAN":tell("Dispel this district guardian with K first.")
    refresh_hud()
    return result

func queue_cast()->bool:
    # One bounded request, serviced exclusively on the next physics tick.
    if cooldown>0 or state.active>=0 or state.finished() or bolts.size()>=MAX_BOLTS:return false
    var feet:Vector2=stage.demo.actor.global_position
    var direction:float=-1.0 if stage.demo.adapter.visual.facing_left else 1.0
    var pos:=feet+Vector2(0,-36 if stage.demo.adapter.crouched else -44)
    bolts.append({"pos":pos,"dir":direction,"remaining":BOLT_RANGE})
    cooldown=COOLDOWN;shots+=1
    return true

func clear_transient()->void:
    bolts.clear();cast_queued=false;cooldown=0
    combat_canvas.queue_redraw()

func save_game(path:String=RC3_SLOT)->bool:
    return super.save_game(path)

func load_game(path:String=RC3_SLOT)->bool:
    var ok:=super.load_game(path)
    if ok:clear_transient()
    return ok

func _physics_process(dt:float)->void:
    var recoveries:int=state.recovery
    super._physics_process(dt)
    if state.recovery!=recoveries:clear_transient()
    state.step_hurt()
    cooldown=maxi(0,cooldown-1)
    if cast_queued:
        cast_queued=false
        queue_cast()
    # Consume transient projectiles exactly once. Collision with solids wins ties.
    var live:Array[Dictionary]=[]
    for b in bolts:
        var start:Vector2=b["pos"]
        var travel:float=minf(BOLT_SPEED*dt,float(b["remaining"]))
        var end:=start+Vector2(float(b["dir"])*travel,0)
        var target:=first_guardian(start,end)
        var wall:=wall_distance(start,end)
        if wall<=travel+0.0001 and wall<=float(target["distance"])+0.0001:
            solid_blocks+=1
            continue
        if int(target["id"])>=0:
            var outcome:String=state.guardian_hit(target["id"])
            if outcome!="IGNORED":
                hits+=1
                tell("Guardian dispelled. +50 score." if outcome=="DISPELLED" else "Guardian hit. Cast again.")
                marker_canvas.queue_redraw()
            continue
        b["pos"]=end;b["remaining"]=float(b["remaining"])-travel
        if float(b["remaining"])>0.0001:live.append(b)
        else:expires+=1
    bolts=live
    if not state.finished():
        for i in range(CSTATE.ANCHORS.size()):
            if not state.defeated.has(i) and guardian_bounds(i).intersects(body_rect()):
                var result:String=state.hurt()
                if result=="HURT":tell("Guardian contact! Move away and cast K.")
                if result=="RECOVER":
                    stage.demo.actor.global_position=state.recover()
                    stage.demo.actor.velocity=Vector2.ZERO
                    clear_transient()
                    tell("Recovered at checkpoint. Stars, seals and dispelled guardians retained.")
                    break
    refresh_hud()
    if is_instance_valid(combat_canvas):combat_canvas.queue_redraw()

func first_guardian(start:Vector2,end:Vector2)->Dictionary:
    # Horizontal segment/rectangle test; cosmetic orb width is not collision geometry.
    var best:=-1
    var distance:=INF
    for i in range(CSTATE.ANCHORS.size()):
        if state.defeated.has(i):continue
        var rect:=guardian_bounds(i)
        if start.y<rect.position.y or start.y>rect.end.y:continue
        if maxf(start.x,end.x)<rect.position.x or minf(start.x,end.x)>rect.end.x:continue
        var x:float=clampf(start.x,rect.position.x,rect.end.x)
        var ds:=absf(x-start.x)
        if ds<distance:
            best=i;distance=ds
    return {"id":best,"distance":distance}

func wall_distance(start:Vector2,end:Vector2)->float:
    var query:=PhysicsRayQueryParameters2D.create(start,end,1,[stage.demo.actor.get_rid()])
    query.hit_from_inside=true
    var hit:=get_world_2d().direct_space_state.intersect_ray(query)
    return INF if hit.is_empty() else start.distance_to(hit["position"])

func draw_combat()->void:
    for i in range(CSTATE.ANCHORS.size()):
        var done:bool=state.defeated.has(i)
        var pos:Vector2=CSTATE.ANCHORS[i]-Vector2(0,28) if done else guardian_position(i)
        combat_canvas.draw_texture_rect(DORMANT if done else GUARDIAN,Rect2(pos-Vector2(36,36),Vector2(72,72)),false)
        if not done:
            # Shape/count cues remain legible independently of color.
            for heart in range(CSTATE.GUARDIAN_HP):
                var r:=Rect2(pos+Vector2(-14+heart*16,-46),Vector2(12,6))
                combat_canvas.draw_rect(r,Color("d8b66d") if heart<state.hp[i] else Color("32263f"))
                combat_canvas.draw_rect(r,Color("ead4ac"),false,1)
    for b in bolts:
        var pos:Vector2=b["pos"]
        var rect:=Rect2(pos-Vector2(19,9),Vector2(38,18))
        if float(b["dir"])<0:
            combat_canvas.draw_set_transform(pos,0,Vector2(-1,1))
            combat_canvas.draw_texture_rect(BOLT,Rect2(Vector2(-19,-9),Vector2(38,18)),false)
            combat_canvas.draw_set_transform(Vector2.ZERO)
        else:combat_canvas.draw_texture_rect(BOLT,rect,false)

func draw_markers()->void:
    for i in range(STATE.MARKS.size()):
        if state.marks.has(i):continue
        var p:Vector2=STATE.MARKS[i]
        marker_canvas.draw_texture_rect(MARK,Rect2(p-Vector2(18,18),Vector2(36,36)),false)
    for i in range(STATE.SHRINES.size()):
        var p:Vector2=STATE.SHRINES[i]
        var restored:bool=state.seals.has(i)
        var ready:bool=state.district_count(i)==6 and state.next_shrine()==i and state.defeated.has(i)
        var guarded:bool=not state.defeated.has(i)
        var rim:=AQUA if restored else GOLD if ready else Color("b9a8d2")
        marker_canvas.draw_rect(Rect2(p-Vector2(42,110),Vector2(84,110)),PLUM)
        marker_canvas.draw_rect(Rect2(p-Vector2(42,110),Vector2(84,110)),rim,false,2)
        marker_canvas.draw_texture_rect(OPEN if restored else CONSTELLATION if ready else DISCOVERY,Rect2(p-Vector2(31,98),Vector2(62,62)),false)
        var t:="OPEN" if restored else "READY · E" if ready else "GUARDED" if guarded else "SEALED"
        var tw:=ThemeDB.fallback_font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
        marker_canvas.draw_string(ThemeDB.fallback_font,p-Vector2(tw*0.5,19),t,HORIZONTAL_ALIGNMENT_LEFT,-1,11,rim)
        marker_canvas.draw_string(ThemeDB.fallback_font,p-Vector2(55,124),STATE.NAMES[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14,rim)

func refresh_hud()->void:
    super.refresh_hud()
    if hud==null:return
    var stats:="Stars %d/18  |  Seals %d/3  |  Guardians %d/3  |  Health %d/3  |  Score %d"%[state.total(),state.seals.size(),state.defeated.size(),state.health,state.score()]
    if progress.text!=stats:progress.text=stats
    var d:int=state.next_shrine()
    if d>=0 and state.district_count(d)==6 and not state.defeated.has(d):
        var dx:float=CSTATE.ANCHORS[d].x-stage.demo.actor.global_position.x
        var dir:="left" if dx < -40 else "right" if dx > 40 else "nearby"
        var message:="Guardian %s • face it and cast K twice"%dir
        if guide.text!=message:guide.text=message
    var keys:="A/D move  Ctrl crouch  Space jump  K cast  E shrine  I items  P/L save/load  M motion  R replay"
    if controls.text!=keys:controls.text=keys
