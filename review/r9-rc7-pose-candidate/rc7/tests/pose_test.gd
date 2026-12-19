extends SceneTree
const SCENE:=preload("res://rc7/expedition.tscn")
const INCUMBENT:=preload("res://rc5/expedition.tscn")
var checks:=0
var failures:=0
var world:Node2D
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
    checks+=1
    if ok:print("PASS: ",msg)
    else:failures+=1;printerr("FAIL: ",msg)
func frames(n:int)->void:
    for i in range(n):await physics_frame
func verify_pose(expected:int)->void:
    var sp:Sprite2D=world.original_candidate
    var driver:Node=world.stage.demo.art_driver
    check(world.candidate_index==expected and sp.texture==world.CANDIDATES[expected],"authored pose selected "+str(expected))
    check(sp.offset==Vector2(0,-sp.texture.get_height()*0.5) and sp.scale==Vector2.ONE and sp.centered and not sp.region_enabled,"fixed foot anchor and native scale")
    check(sp.flip_h==driver.overlay.flip_h and sp.position==driver.overlay.position,"inherited facing and location")
    check(sp.visible and not driver.overlay.visible and driver.is_visual_valid(),"only candidate visible; original source intact")
func run()->void:
    root.size=Vector2i(1280,720)
    world=SCENE.instantiate();root.add_child(world);current_scene=world
    await frames(15)
    var expected_heights:=[128,112,94,80]
    for i in range(4):
        var tex:Texture2D=world.CANDIDATES[i]
        var im:Image=tex.get_image()
        var used:=im.get_used_rect()
        check(tex.get_size()==Vector2(64,expected_heights[i]),"authored texture dimensions "+str(i))
        check(used.end.y==expected_heights[i] and used.position.x>=0 and used.end.x<=64,"art alpha foot and width bounds "+str(i))
        if i in [0,3]:
            check(used.size.y<=(120 if i==0 else 67),"terminal visible height respects collider "+str(i))
    verify_pose(0)
    var before:int=world.candidate_assignments
    await frames(20)
    check(world.candidate_assignments==before,"stationary pose does not reassign texture")
    var phase_seen:Array[int]=[]
    Input.action_press("sk_crouch")
    for i in range(12):
        await physics_frame
        if not phase_seen.has(world.candidate_index):phase_seen.append(world.candidate_index)
    verify_pose(3)
    check(phase_seen==[0,1,2,3],"all four independent poses during actual crouch")
    check(absf(world.body_rect().size.y-67.2)<0.01,"inherited physical crouch unchanged")
    Input.action_press("sk_left");await frames(4);Input.action_release("sk_left");await frames(2)
    check(world.original_candidate.flip_h,"actual left input mirrors candidate")
    Input.action_press("sk_right");await frames(4);Input.action_release("sk_right");await frames(2)
    check(not world.original_candidate.flip_h,"actual right input mirrors candidate")
    # Isolated headroom fixture, no manual changes to physical shape or art phase.
    world.stage.demo.actor.global_position=Vector2(720,450)
    await frames(5)
    Input.action_release("sk_crouch");await frames(15)
    check(world.stage.demo.adapter.stand_blocked and world.stage.demo.adapter.crouched,"real low arch blocks standing")
    verify_pose(3)
    world.stage.demo.actor.global_position=Vector2(400,450);await frames(15)
    check(not world.stage.demo.adapter.crouched and not world.stage.demo.adapter.stand_blocked,"standing recovers outside arch")
    verify_pose(0)
    check(world.stage.camera.get_parent()==world.stage.demo.actor and world.stage.camera.zoom==Vector2.ONE,"camera authority unchanged")
    current_scene=null;world.free();await process_frame
    world=INCUMBENT.instantiate();root.add_child(world);current_scene=world
    await frames(5)
    check(world.stage.demo.art_driver.overlay.visible and world.stage.demo.actor.get_node_or_null("RC7OriginalPoseCandidate")==null,"incumbent scene remains independent and original")
    print("RC7_POSE_RESULT checks=",checks," failures=",failures)
    quit(0 if failures==0 else 1)
