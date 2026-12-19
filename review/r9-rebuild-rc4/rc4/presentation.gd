extends Node2D
## Presentation observer only. No writes to the authoritative combat ledger.
const SURFACE:=preload("res://rc4/surface.gd")
const DIFFUSE:=preload("res://rc4/assets/masonry_diffuse.png")
const NORMAL:=preload("res://rc4/assets/masonry_normal.png")
const CUES:={
    "cast":preload("res://rc4/assets/cast.wav"),"mark":preload("res://rc4/assets/mark.wav"),
    "hit":preload("res://rc4/assets/hit.wav"),"dispel":preload("res://rc4/assets/dispel.wav"),
    "shrine":preload("res://rc4/assets/shrine.wav"),"hurt":preload("res://rc4/assets/hurt.wav"),
    "recover":preload("res://rc4/assets/recover.wav")
}
const AMBIENCE:=preload("res://rc4/assets/ambience.wav")
const MODES:=["Standard","Economy","Flat"]
const POINTS:=[320.0,720.0,1310.0,1810.0,2290.0,3030.0,3500.0,4110.0,4630.0,5450.0]
const MAX_EFFECTS:=8
const MAX_VOICES:=4
const EFFECT_SECONDS:=0.30
var world:Node2D
var mode:=0
var muted:=false
var pool:Array[PointLight2D]=[]
var surface_nodes:Array[Node2D]=[]
var material_texture:CanvasTexture
var voices:Array[AudioStreamPlayer]=[]
var priorities:Array[int]=[0,0,0,0]
var ambient:AudioStreamPlayer
var effects:Array[Dictionary]=[]
var event_counts:Dictionary={}
var play_count:=0
var dispatch_count:=0
var audio_available:=false
var dropped:=0
var history:Dictionary={}
var region:=0.0
var updates:=0
var peak_lights:=0
var peak_effects:=0

func configure(owner_world:Node2D)->void:
    world=owner_world
    z_index=11
    material_texture=CanvasTexture.new()
    material_texture.diffuse_texture=DIFFUSE
    material_texture.normal_texture=NORMAL
    material_texture.specular_color=Color("b39bbb")
    material_texture.specular_shininess=0.16
    for child in world.stage.demo.get_children():
        if not child is StaticBody2D:continue
        var c:CollisionShape2D=null
        for node in child.get_children():
            if node is CollisionShape2D and node.shape is RectangleShape2D:c=node;break
        if c==null:continue
        var size:Vector2=c.shape.size
        # Boundary walls are not given decorative traversable-looking surfaces.
        if size.x<80 or size.y>200:continue
        var surface:=Node2D.new();surface.set_script(SURFACE)
        surface.bounds=Rect2(c.position-size*0.5,size)
        surface.material_texture=material_texture
        child.add_child(surface)
        surface_nodes.append(surface)
    for old in world.stage.lights:old.enabled=false
    # Dynamic illumination is isolated from the protected functional marker art.
    world.marker_canvas.light_mask=2
    world.combat_canvas.light_mask=2
    light_mask=2
    var tex:=GradientTexture2D.new()
    tex.width=128;tex.height=128;tex.fill=GradientTexture2D.FILL_RADIAL
    tex.fill_from=Vector2(.5,.5);tex.fill_to=Vector2(.5,0)
    var gradient:=Gradient.new()
    gradient.set_color(0,Color(1,1,1,.85))
    gradient.set_color(1,Color(1,1,1,0))
    tex.gradient=gradient
    for i in range(4):
        var l:=PointLight2D.new()
        l.texture=tex;l.texture_scale=2.6 if i!=1 else 1.3
        l.energy=.75;l.shadow_enabled=false;l.enabled=false
        l.range_item_cull_mask=1
        add_child(l);pool.append(l)
    for i in range(MAX_VOICES):
        var a:=AudioStreamPlayer.new();a.volume_db=-13
        add_child(a);voices.append(a)
    ambient=AudioStreamPlayer.new();ambient.volume_db=-22
    var loop:=AMBIENCE.duplicate() as AudioStreamWAV
    loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
    loop.loop_begin=0;loop.loop_end=88200
    ambient.stream=loop
    add_child(ambient)
    audio_available=DisplayServer.get_name()!="headless" and AudioServer.get_driver_name()!="Dummy"
    if audio_available:ambient.play()
    for name in CUES:event_counts[name]=0
    sync()
    set_mode(0)

func set_mode(value:int)->bool:
    if value<0 or value>=MODES.size():return false
    mode=value
    material_texture.normal_texture=NORMAL if value==0 else null
    for node in surface_nodes:node.visible=value!=2
    if value==2:effects.clear()
    update_lights(0)
    # Peak values describe the current quality epoch, not the preceding mode.
    peak_lights=light_count();peak_effects=effects.size()
    queue_redraw()
    return true

func set_muted(value:bool)->void:
    muted=value
    if muted:
        for voice in voices:voice.stop()
        ambient.stop()
    elif audio_available and not ambient.playing:ambient.play()

func light_count()->int:
    var count:=0
    for l in pool:
        if l.enabled:count+=1
    return count

func read_state()->Dictionary:
    return {"marks":world.state.marks.size(),"seals":world.state.seals.size(),
        "guards":world.state.defeated.size(),"shots":world.shots,"hits":world.hits,
        "health":world.state.health,"recovery":world.state.recovery,
        "hp":world.state.hp.duplicate()}

func sync()->void:
    history=read_state()
    effects.clear()
    for voice in voices:voice.stop()
    queue_redraw()

func observe(dt:float)->void:
    if not is_finite(dt) or dt<=0.0:return
    updates+=1
    var now:=read_state()
    var pos:Vector2=world.stage.demo.actor.global_position-Vector2(0,44)
    for cue in ["cast","mark","hit","dispel","shrine","recover"]:
        var key:String={"cast":"shots","mark":"marks","hit":"hits","dispel":"guards","shrine":"seals","recover":"recovery"}[cue]
        var count:=maxi(0,int(now[key])-int(history[key]))
        if count==0:continue
        var where:=pos
        if cue in ["hit","dispel"]:
            for i in range(now.hp.size()):
                if int(now.hp[i])<int(history.hp[i]):
                    where=world.guardian_position(i);break
        elif cue=="shrine":
            where=world.state.SHRINES[int(now.seals)-1]-Vector2(0,55)
        trigger(cue,count,where)
    if int(now.health)<int(history.health):trigger("hurt",int(history.health)-int(now.health),pos)
    history=now
    for i in range(effects.size()-1,-1,-1):
        effects[i]["age"]=float(effects[i]["age"])+dt
        if float(effects[i]["age"])>=EFFECT_SECONDS:effects.remove_at(i)
    update_lights(dt)
    peak_lights=maxi(peak_lights,light_count())
    peak_effects=maxi(peak_effects,effects.size())
    queue_redraw()

func trigger(cue:String,count:int,where:Vector2)->void:
    event_counts[cue]+=count
    # Coalesce same-tick events into one sound/effect, never lose ledger count.
    if mode !=2:
        if effects.size()>=MAX_EFFECTS:effects.pop_front()
        effects.append({"cue":cue,"position":where,"age":0.0})
    if muted:return
    dispatch_count+=1
    if not audio_available:return
    var priority:=3 if cue in ["recover","shrine","dispel"] else 2 if cue in ["hurt","mark"] else 1
    var slot:=-1
    for i in range(voices.size()):
        if not voices[i].playing:slot=i;break
    if slot<0:
        for i in range(voices.size()):
            if priorities[i]<priority:slot=i;break
    if slot<0:dropped+=1;return
    voices[slot].stop()
    voices[slot].stream=CUES[cue]
    priorities[slot]=priority
    voices[slot].play()
    play_count+=1

func update_lights(dt:float)->void:
    if world==null:return
    var x:float=world.stage.demo.actor.global_position.x
    var desired:=clampf(x/5760.0,0,1)
    region=move_toward(region,desired,maxf(dt,0)*.65)
    var tint:=Color("e8bc83").lerp(Color("b4a1e5"),region*2.0) if region<.5 else Color("b4a1e5").lerp(Color("93d0c7"),region*2.0-1.0)
    for l in pool:l.enabled=false
    if mode==2:return
    var nearest:=0
    for i in range(1,world.state.SHRINES.size()):
        if absf(world.state.SHRINES[i].x-x)<absf(world.state.SHRINES[nearest].x-x):nearest=i
    var shrine:Vector2=world.state.SHRINES[nearest]
    assign_light(0,shrine-Vector2(0,65),Color("86d4c3") if world.state.seals.has(nearest) else Color("d8b66d"),.85,absf(shrine.x-x)<640)
    if not world.bolts.is_empty():
        assign_light(1,world.bolts[0]["pos"],Color("efd290"),.65,true)
    if mode==1:return
    var first:=0.0
    var second:=0.0
    var d1:=INF
    var d2:=INF
    for point in POINTS:
        var distance:=absf(float(point)-x)
        if distance<d1:
            d2=d1;second=first;d1=distance;first=float(point)
        elif distance<d2:
            d2=distance;second=float(point)
    assign_light(2,Vector2(first,371),tint,.55,d1<700)
    assign_light(3,Vector2(second,371),tint,.55,d2<700)

func assign_light(index:int,pos:Vector2,tint:Color,energy:float,enable:bool)->void:
    var l:=pool[index]
    l.global_position=pos;l.color=tint;l.energy=energy;l.enabled=enable

static func cue_radius(progress:float,reduced:bool)->float:
    return 18.0 if reduced else lerpf(14.0,36.0,clampf(progress,0,1))

func _draw()->void:
    for e in effects:
        var t:float=clampf(float(e.age)/EFFECT_SECONDS,0,1)
        var p:Vector2=e.position
        var cue:String=e.cue
        var color:=Color("86d4c3") if cue in ["dispel","shrine","recover"] else Color("cfb7ef") if cue=="hurt" else Color("d8b66d")
        var radius:=cue_radius(t,world.reduced_motion)
        color.a=.65*(1.0-t)
        draw_arc(p,radius,0,TAU,24,color,2.0,true)
        if cue in ["dispel","shrine","recover"]:
            draw_line(p+Vector2(-5,0),p+Vector2(-1,5),color,2)
            draw_line(p+Vector2(-1,5),p+Vector2(8,-6),color,2)

func _exit_tree()->void:
    for voice in voices:
        if is_instance_valid(voice):voice.stop()
    if is_instance_valid(ambient):ambient.stop()
