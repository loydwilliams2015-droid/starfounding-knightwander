extends SceneTree
# Render known colors, verify viewport readback against those colors.
# No S33 or game assets used.
func _initialize()->void:
    call_deferred("run")
func run()->void:
    if DisplayServer.get_name()=="headless":
        printerr("RC6_GRAPHICS_BLOCKED: headless display cannot provide rendered pixels")
        quit(3);return
    root.size=Vector2i(320,240)
    for i in range(4):
        var r:=ColorRect.new()
        r.color=[Color("43375c"),Color("86d4c3"),Color("d8b66d"),Color("21182f")][i]
        r.position=Vector2((i%2)*160,floori(i/2.0)*120)
        r.size=Vector2(160,120)
        root.add_child(r)
    for i in range(4):await RenderingServer.frame_post_draw
    var img:=root.get_texture().get_image()
    if img.is_empty():
        printerr("RC6_GRAPHICS_BLOCKED: framebuffer readback empty");quit(4);return
    var expect:=[Color("43375c"),Color("86d4c3"),Color("d8b66d"),Color("21182f")]
    var got:Array[String]=[]
    var pass_count:=0
    for i in range(4):
        var c:=img.get_pixel(int(img.get_width()*(0.25+0.5*(i%2))),int(img.get_height()*(0.25+0.5*floori(i/2.0))))
        got.append(c.to_html(false))
        if absf(c.r-expect[i].r)<0.04 and absf(c.g-expect[i].g)<0.04 and absf(c.b-expect[i].b)<0.04:pass_count+=1
    print("RC6_GRAPHICS_PROBE ",JSON.stringify({"display":DisplayServer.get_name(),"renderer":RenderingServer.get_current_rendering_method(),"adapter":RenderingServer.get_video_adapter_name(),"image":[img.get_width(),img.get_height()],"pixel_samples":got,"passed":pass_count,"expected":4}))
    quit(0 if pass_count==4 else 4)
