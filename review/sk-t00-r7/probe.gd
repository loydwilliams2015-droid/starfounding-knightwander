extends SceneTree
var game
var actor
var fails := 0
var count := 0
var captures := 0
var graphical := DisplayServer.get_name() != "headless"
func _initialize():
    call_deferred("run")
func frames(n):
    for i in range(n): await physics_frame
func key(code, down):
    var event := InputEventKey.new()
    event.physical_keycode = code
    event.keycode = code
    event.pressed = down
    Input.parse_input_event(event)
func tap(code):
    key(code,true)
    await frames(2)
    key(code,false)
    await frames(3)
func check(ok,label):
    count += 1
    if not ok: fails += 1
    print("PASS " if ok else "FAIL ",label)
func shot(label):
    print("STATE ",label," ",actor.position," ",actor.get_node("Sprite2D").texture.resource_path)
    if graphical:
        RenderingServer.frame_post_draw.connect(save_frame.bind(label), CONNECT_ONE_SHOT)
func save_frame(label):
        var image := root.get_texture().get_image()
        if image != null and not image.is_empty() and image.save_png(OS.get_environment("SK_OUT").path_join(label+".png")) == OK:
            captures += 1
        else: fails += 1
func run():
    game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    actor = game.player
    await frames(36)
    var collider = actor.get_node("CollisionShape2D")
    var h = collider.shape.size.y
    var foot = collider.global_position.y + h/2
    var panel = game.score_label.get_parent().get_parent().get_theme_stylebox("panel")
    var candidate := OS.get_environment("SK_HUD")=="1"
    check(panel.bg_color.to_html(false)==("43375c" if candidate else "061826"),"HUD background "+panel.bg_color.to_html(false))
    check(panel.border_color.to_html(false)==("d8b66d" if candidate else "477a87"),"HUD border")
    check(game.parallax.is_visible_in_tree() and game.parallax._panoramas.frontier.resource_path=="res://assets/art2/frontier_panorama.png" and game.parallax._active_mix().mix==0,"village active")
    check(game.star_nodes.size()==42,"42 stars at spawn")
    await shot("01_spawn")
    key(KEY_S,true)
    await frames(15)
    check(actor.crouching and collider.shape.size.y<h and abs(collider.global_position.y+collider.shape.size.y/2-foot)<0.1,"S lowers body with fixed feet")
    check(actor.get_node("Sprite2D").texture==actor.R7_REFERENCE_CROUCH,"crouch texture")
    await shot("02_crouch")
    key(KEY_S,false)
    await frames(14)
    check(not actor.crouching and collider.shape.size.y==h,"standing restored")
    await tap(KEY_K)
    var ball
    for child in game.get_children():
        if child.get_script()==game.FIREBALL_SCRIPT: ball=child
    check(is_instance_valid(ball),"K creates original fireball")
    var x = ball.position.x if is_instance_valid(ball) else 0
    await frames(6)
    check(is_instance_valid(ball) and ball.position.x>x,"fireball travels")
    await shot("03_cast")
    await tap(KEY_E)
    check(game.ui_overlay.dialogue_open,"E notice")
    await shot("04_notice")
    await tap(KEY_ESCAPE)
    check(not game.ui_overlay.dialogue_open,"Escape dismisses notice")
    await tap(KEY_I)
    check(game.inventory_open,"I opens satchel")
    await shot("05_inventory")
    await tap(KEY_ESCAPE)
    check(not game.inventory_open,"Escape closes satchel")
    await tap(KEY_ESCAPE)
    check(game.ui_overlay.pause_open,"Escape pauses")
    await shot("06_pause")
    await tap(KEY_ESCAPE)
    check(not game.ui_overlay.pause_open,"Escape resumes")
    for star in game.star_nodes:
        if star.position.x<490: print("STAR ",star.position)
    var start = actor.position.x
    key(KEY_A,true)
    await frames(8)
    key(KEY_A,false)
    check(actor.position.x<start,"A moves left")
    key(KEY_D,true)
    await frames(20)
    check(actor.velocity.x>125,"D accelerates")
    key(KEY_S,true)
    await frames(2)
    check(actor.sliding,"running S slide")
    await shot("07_slide")
    key(KEY_S,false)
    await frames(10)
    key(KEY_SPACE,true)
    await frames(5)
    check(actor.jump_count==1 and actor.velocity.y<0,"first jump")
    await shot("08_jump")
    await frames(15)
    key(KEY_SPACE,false)
    await frames(2)
    key(KEY_SPACE,true)
    await frames(3)
    check(actor.jump_count==2 and actor.velocity.y<0,"second jump")
    await shot("09_double_jump")
    await frames(16)
    key(KEY_SPACE,false)
    await frames(72)
    key(KEY_D,false)
    await frames(14)
    await shot("10_landing")
    check(actor.is_on_floor(),"landed")
    if graphical: await process_frame
    check(game.collected_ids.size()>0,"collected on movement")
    print("T00_RESULT checks=",count," failures=",fails," captures=",captures," display=",DisplayServer.get_name())
    quit(int(fails>0))
