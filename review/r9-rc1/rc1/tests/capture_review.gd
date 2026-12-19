extends SceneTree
## Local-only desktop capture; deliberate scene-state fixtures, not playtest evidence.
const ROUTE := preload("res://rc1/route.tscn")
const STATE := preload("res://rc0/route_state.gd")
func _initialize()->void: call_deferred("run")
func frames(n:int)->void:
    for i in range(n):await process_frame
func run()->void:
    if DisplayServer.get_name()=="headless":
        printerr("RC1 capture requires a graphical desktop; no images were written.")
        quit(2)
        return
    var args:=OS.get_cmdline_user_args()
    if args.size()!=1 or not args[0].is_absolute_path() or DirAccess.dir_exists_absolute(args[0]):
        printerr("Provide one absolute, nonexistent capture directory.")
        quit(2)
        return
    var out:String=args[0]
    if DirAccess.make_dir_recursive_absolute(out)!=OK:
        printerr("Failed to create capture directory.")
        quit(2)
        return
    var results:Array=[]
    # Protect inherited project framing; change only the window dimensions.
    for mode in [{"name":"classic","size":Vector2i(960,720)},{"name":"standard","size":Vector2i(1280,720)},{"name":"wide","size":Vector2i(1680,720)}]:
        root.size=mode.size
        await frames(10)
        for scenario in ["sealed","ready","open"]:
            var route=ROUTE.instantiate()
            root.add_child(route)
            current_scene=route
            await frames(15)
            # Presentation fixtures intentionally position actor and prime ledger.
            route.stage.demo.actor.global_position=STATE.SHRINE-Vector2(45,0)
            if scenario!="sealed":
                for id in range(STATE.MARKS.size()):route.state.collect(id)
            if scenario=="open":route.request_shrine()
            route.marker_canvas.queue_redraw()
            route.refresh_hud()
            await frames(15)
            await RenderingServer.frame_post_draw
            var img:Image=root.get_texture().get_image()
            var filename:String="%s_%s.png"%[mode.name,scenario]
            if img.is_empty() or img.save_png(out.path_join(filename))!=OK:
                printerr("Capture failed: ",filename)
                quit(1)
                return
            results.append({"file":filename,"requested":str(mode.size),"window":str(root.size),"viewport":str(root.get_visible_rect().size),"image":str(img.get_size()),"status":route.shrine_status()})
            route.free()
            await frames(3)
    var report:=FileAccess.open(out.path_join("review.json"),FileAccess.WRITE)
    if report==null:
        quit(1)
        return
    report.store_string(JSON.stringify({"scope":"local presentation fixtures, not human or performance acceptance","godot":Engine.get_version_info().get("string"),"captures":results},"  "))
    report.close()
    print("RC1 local capture: ",results.size()," images")
    quit(0)
