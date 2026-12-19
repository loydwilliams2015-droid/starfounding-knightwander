extends SceneTree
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

## Real traversal evidence. Headless trace never claims to contain pixels.
const RC5_SCENE:=preload("res://rc5/expedition.tscn")
var capture_mode:=false
var output:=""
var ratio:=""
var records:Array[Dictionary]=[]
var first_jump:=true

static func vec(v:Vector2)->Array:return [v.x,v.y]
static func rect(r:Rect2)->Array:return [r.position.x,r.position.y,r.size.x,r.size.y]

func snap(label:String)->void:
    var camera:Camera2D=world.stage.camera
    camera.force_update_scroll()
    var view:Vector2=root.get_visible_rect().size
    var transform:Transform2D=root.get_canvas_transform()
    var body:Rect2=world.body_rect()
    var projected:=Rect2(transform*body.position,body.size*camera.zoom)
    var labels:Array=[]
    for l in [world.title_label,world.progress,world.guide,world.clue,world.controls,world.secondary_controls,world.status_label]:
        var font:Font=l.get_theme_font("font")
        var width:float=font.get_string_size(l.text,HORIZONTAL_ALIGNMENT_LEFT,-1,l.get_theme_font_size("font_size")).x
        check(width<=l.size.x+0.1 and l.get_theme_font_size("font_size")>=10,"HUD fit %s: %s"%[label,l.text])
        labels.append({"text":l.text,"rect":rect(Rect2(world.hud.position+l.position,l.size)),"font_size":l.get_theme_font_size("font_size"),"measured_width":width,"color":l.get_theme_color("font_color").to_html(false)})
    var expected:float={"4:3":720.0,"16:9":960.0,"21:9":1260.0}[ratio]
    check(absf(view.x-expected)<1.1 and absf(view.y-540.0)<1.1,"protected viewport at "+label)
    check(Rect2(Vector2.ZERO,view).encloses(projected),"actor collider contained at "+label)
    check(not Rect2(world.hud.position,world.hud.size).intersects(projected),"actor clear of HUD at "+label)
    check(camera.zoom.is_equal_approx(Vector2.ONE),"nominal camera scale at "+label)
    var solids:Array=[]
    for child in world.stage.demo.get_children():
        if not child is StaticBody2D:continue
        for c in child.get_children():
            if c is CollisionShape2D and c.shape is RectangleShape2D:
                var r:=Rect2(c.global_position-c.shape.size*0.5,c.shape.size)
                var col:=Color("43375c")
                for p in child.get_children():
                    if p is Polygon2D:col=p.color;break
                solids.append({"rect":rect(r),"color":col.to_html(false)})
    var stars:Array=[];var shrines:Array=[];var guardians:Array=[];var lights:Array=[];var bolts:Array=[]
    for i in range(STATE.MARKS.size()):stars.append({"pos":vec(STATE.MARKS[i]),"collected":world.state.marks.has(i)})
    for i in range(STATE.SHRINES.size()):
        shrines.append({"pos":vec(STATE.SHRINES[i]),"restored":world.state.seals.has(i),"name":STATE.NAMES[i],"ready":world.state.district_count(i)==6 and world.state.next_shrine()==i and world.state.defeated.has(i)})
        guardians.append({"bounds":rect(world.guardian_bounds(i)),"hp":world.state.hp[i],"defeated":world.state.defeated.has(i)})
    for light in world.fx.pool:
        if light.enabled:lights.append({"pos":vec(light.global_position),"radius":64.0*light.texture_scale,"color":light.color.to_html(false),"energy":light.energy})
    for b in world.bolts:bolts.append(vec(b.pos))
    var record:Dictionary={"label":label,"tick":world.ticks,"view":vec(view),"canvas_origin":vec(transform.origin),"camera_center":vec(camera.get_screen_center_position()),"actor":rect(body),"actor_screen":rect(projected),"pose":"crouch" if world.stage.demo.adapter.crouched else "standing","hud":rect(Rect2(world.hud.position,world.hud.size)),"labels":labels,"solids":solids,"stars":stars,"shrines":shrines,"guardians":guardians,"lights":lights,"bolts":bolts,"marks":world.state.total(),"seals":world.state.seals.size(),"score":world.state.score(),"active_shrine":world.state.active}
    if capture_mode:
        # Freeze authority while the display draws this exact milestone. No screenshot is produced in trace mode.
        paused=true
        await RenderingServer.frame_post_draw
        var image:=root.get_texture().get_image()
        var filename:=label+".png"
        if image.is_empty() or image.save_png(output.path_join(filename))!=OK:
            check(false,"native screenshot "+label)
        else:
            var samples:Dictionary={}
            for iy in range(1,8):
                for ix in range(1,12):
                    samples[image.get_pixel(int(image.get_width()*ix/12.0),int(image.get_height()*iy/8.0)).to_html()]=true
            check(samples.size()>=8,"native screenshot has varied pixel samples "+label)
            check(absf(float(image.get_width())/image.get_height()-view.x/view.y)<0.02,"native screenshot aspect matches logical view "+label)
            record["image"]=filename;record["image_px"]=vec(image.get_size())
            record["image_sha256"]=FileAccess.get_sha256(output.path_join(filename))
        paused=false
    records.append(record)

func jump_to(x:float)->bool:
    if not world.stage.demo.actor.is_on_floor():await frames(20)
    world.stage.demo.jump_queued=true
    Input.action_press("sk_right")
    await frames(5)
    var launched:bool=world.stage.demo.actor.velocity.y<0
    if first_jump:
        first_jump=false;await snap("03_jump")
    var reached:=await travel(x)
    await frames(60)
    return launched and reached and world.stage.demo.actor.is_on_floor()

func guardian_with_capture(id:int)->void:
    var initial:int=world.state.score()
    var fired:int=world.shots
    key(KEY_K);key(KEY_K,true)
    await frames(8)
    await snap("04_star_bolt")
    key(KEY_K)
    await frames(14)
    check(world.shots==fired+1,"guardian %d cast cooldown and echo protection"%id)
    key(KEY_K)
    await frames(65)
    check(world.shots==fired+2,"guardian %d two actual K projectiles"%id)
    check(world.state.defeated.has(id),"guardian %d dispelled by native swept casts"%id)
    check(world.state.score()==initial+50,"guardian %d reward exactly once"%id)
    check(world.state.health==3,"guardian %d defeated without contact damage"%id)

func puzzle_with_capture(i:int)->void:
    check(world.state.district_count(i)==6,"district %d six stars physically collected"%i)
    check(world.state.next_shrine()==i,"district %d is next puzzle"%i)
    key(KEY_E)
    check(world.state.active==i,"E opens nearby shrine %d"%i)
    await snap("05_constellation")
    var first:int=STATE.ANSWERS[i][0]
    key(KEY_1+(first%3))
    check(world.state.step==0 and not world.state.seals.has(i),"wrong symbol resets only puzzle %d"%i)
    for a in STATE.ANSWERS[i]:key(KEY_1+a-1)
    check(world.state.seals.has(i) and world.state.active==-1,"three correct symbols solve shrine %d"%i)
    check(world.state.checkpoint()==STATE.SHRINES[i],"checkpoint follows solved shrine %d"%i)

func run()->void:
    var args:=OS.get_cmdline_user_args()
    if args.size()!=4 or args[0] not in ["trace","capture"] or not args[1].is_absolute_path() or DirAccess.dir_exists_absolute(args[1]) or args[2] not in ["4:3","16:9","21:9"] or args[3] not in ["0","1","2"]:
        printerr("Usage: -- trace|capture /absolute/new/output-directory 4:3|16:9|21:9 0|1|2");quit(2);return
    if args[0]=="capture" and DisplayServer.get_name()=="headless":
        printerr("RC5 requires a graphical display for genuine screenshots; no files created.");quit(2);return
    capture_mode=args[0]=="capture";output=args[1];ratio=args[2]
    if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
    root.size={"4:3":Vector2i(960,720),"16:9":Vector2i(1280,720),"21:9":Vector2i(1680,720)}[ratio]
    world=RC5_SCENE.instantiate();root.add_child(world);current_scene=world
    await frames(15)
    var mode:=int(args[3])
    for i in range(mode):key(KEY_Q)
    if mode==2:key(KEY_U)
    check(world.fx.mode==mode,"actual Q selects requested quality mode")
    check(world.fx.muted==(mode==2),"actual U selects mute for flat route")
    check(world.stage.demo.actor.is_on_floor(),"native spawn")
    check(world.strata.size()==6 and world.stage.background_layers.size()==4,"new six strata and original four retained")
    check(world.stage.camera.get_parent()==world.stage.demo.actor,"original camera ownership")
    check(world.stage.demo.art_driver.overlay.texture.resource_path=="res://rc7/assets/standing.png","actual standing texture is candidate")
    check(world.stage.demo.art_driver.overlay.visible,"single inherited pose overlay visible")
    check(not ResourceLoader.exists("res://assets/knight_standing.png") and not ResourceLoader.exists("res://assets/knight_crouching.png"),"legacy textures unavailable")
    check(ProjectSettings.get_setting("application/config/name")=="Starfounding Knightwander RC8 Private Staging","private project namespace")
    await snap("01_spawn")
    key(KEY_E)
    check(world.state.active==-1,"remote E refused")
    check(await travel(450),"walk first approach")
    check(world.state.marks.has(0),"first ground star")
    Input.action_press("sk_crouch");await frames(5)
    check(world.stage.demo.adapter.crouched,"crouch one")
    check(await travel(720),"first arch interior")
    check(world.stage.demo.art_driver.overlay.texture.resource_path=="res://rc7/assets/crouching.png","actual crouching texture is candidate")
    await snap("02_low_arch")
    check(await travel(985),"first arch traversed")
    Input.action_release("sk_crouch");await frames(10)
    check(world.state.marks.has(1),"first arch star")
    check(await travel(1030),"first jump approach")
    check(not world.state.marks.has(2),"first elevated mark not gained on ground")
    check(await jump_to(1125),"jump first air star")
    check(world.state.marks.has(2),"first air star contact")
    check(await travel(1395),"first guardian casting approach")
    await guardian_with_capture(0)
    check(await travel(1820),"first shrine approach")
    await puzzle_with_capture(0)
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
    await snap("06_court_restored")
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
    await snap("07_expedition_complete")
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
    check(not world.fx.audio_available and world.fx.play_count==0,"dummy/headless observation does not pretend to play audio")
    check(world.fx.dispatch_count==(0 if mode==2 else 36),"audible cue dispatch intent coalesced, muted route no dispatch")
    print("RC8_ROUTE_RESULT mode=",mode," peak_lights=",world.fx.peak_lights," peak_effects=",world.fx.peak_effects," dispatch=",world.fx.dispatch_count," checks=",n," failures=",failures," marks=",world.state.total()," seals=",world.state.seals.size()," guardians=",world.state.defeated.size()," score=",world.state.score()," ticks=",world.ticks," pos=",world.stage.demo.actor.global_position)
    var file:=FileAccess.open(output.path_join("route_review.json"),FileAccess.WRITE)
    if file==null:quit(1);return
    file.store_string(JSON.stringify({"kind":"actual rendered captures" if capture_mode else "headless runtime state trace; no screenshots","ratio":ratio,"window":vec(root.size),"renderer":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name(),"engine":Engine.get_version_info().get("string"),"mode":mode,"checks":n,"failures":failures,"ticks":world.ticks,"score":world.state.score(),"frames":records},"  "))
    file.close()
    quit(0 if failures==0 else 1)
