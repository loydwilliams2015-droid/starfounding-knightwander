extends SceneTree
## RC5 graphical fixture capture and end-to-end frame-interval sampler.
## Uses a deliberately positioned review fixture, not a human run.
const SCENE:=preload("res://rc5/expedition.tscn")
func _initialize()->void:call_deferred("run")
func wait_process(count:int)->void:
    for i in range(count):await process_frame
func wait_physics(count:int)->void:
    for i in range(count):await physics_frame
func key(code:int)->void:
    var e:=InputEventKey.new();e.keycode=code;e.pressed=true;root.push_input(e)
func new_fixture(mode:int)->Node2D:
    var scene:=SCENE.instantiate()
    root.add_child(scene)
    current_scene=scene
    scene.fx.set_muted(true);scene.fx.set_mode(mode)
    scene.stage.demo.actor.global_position=Vector2(1810,450)
    scene.stage.demo.actor.velocity=Vector2.ZERO
    scene.stage.demo.adapter.visual.set_facing_left(false)
    return scene
func percentiles(samples:Array[float])->Dictionary:
    samples.sort()
    var n:=samples.size()
    return {"p50_ms":samples[int(ceil(n*0.50))-1],"p95_ms":samples[int(ceil(n*0.95))-1],"p99_ms":samples[int(ceil(n*0.99))-1],"max_ms":samples[n-1],"frames":n}
func run()->void:
    if DisplayServer.get_name()=="headless":
        printerr("RC5 desktop evidence requires a graphical display; no files created.")
        quit(2);return
    var args:=OS.get_cmdline_user_args()
    if args.size()!=2 or args[0] not in ["capture","profile"] or not args[1].is_absolute_path() or DirAccess.dir_exists_absolute(args[1]):
        printerr("Usage: -- capture|profile /absolute/new/output-directory")
        quit(2);return
    var output:String=args[1]
    if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
    var rows:Array=[]
    if args[0]=="capture":
        for ratio in [{"name":"classic","size":Vector2i(960,720)},{"name":"standard","size":Vector2i(1280,720)},{"name":"wide","size":Vector2i(1680,720)}]:
            root.size=ratio.size
            await wait_process(15)
            for mode in range(3):
                var scene:=new_fixture(mode)
                await wait_physics(12)
                key(KEY_K)
                await wait_physics(4)
                await RenderingServer.frame_post_draw
                var img:Image=root.get_texture().get_image()
                var filename:String="%s_%s.png"%[ratio.name,scene.fx.MODES[mode].to_lower()]
                if img.is_empty() or img.save_png(output.path_join(filename))!=OK:
                    printerr("Failed to capture ",filename);quit(1);return
                rows.append({"file":filename,"requested":str(ratio.size),"window":str(root.size),"logical":str(root.get_visible_rect().size),"image":str(img.get_size()),"lights":scene.fx.light_count(),"mode":scene.fx.MODES[mode]})
                scene.free()
                await wait_process(4)
    else:
        root.size=Vector2i(1280,720)
        await wait_process(15)
        for mode in range(3):
            var scene:=new_fixture(mode)
            var samples:Array[float]=[]
            var previous:=Time.get_ticks_usec()
            var last_cast_tick:=-24
            for i in range(360):
                if scene.ticks-last_cast_tick>=24:
                    key(KEY_K);last_cast_tick=scene.ticks
                await process_frame
                var now:=Time.get_ticks_usec()
                if i>=60:samples.append(float(now-previous)/1000.0)
                previous=now
            var row:=percentiles(samples)
            row.merge({"mode":scene.fx.MODES[mode],"window":str(root.size),"logical":str(root.get_visible_rect().size),"peak_lights":scene.fx.peak_lights,"peak_effects":scene.fx.peak_effects,"casts":scene.shots})
            rows.append(row)
            scene.free();await wait_process(4)
    var f:=FileAccess.open(output.path_join("desktop_evidence.json"),FileAccess.WRITE)
    if f==null:quit(1);return
    f.store_string(JSON.stringify({"kind":args[0],"scope":"synthetic scene fixture; end-to-end frame intervals, not GPU-only or human acceptance","engine":Engine.get_version_info().get("string"),"rendering_method":RenderingServer.get_current_rendering_method(),"gpu":RenderingServer.get_video_adapter_name(),"rows":rows},"  "))
    f.close()
    print("RC5 desktop evidence: ",rows.size()," records")
    quit(0)
