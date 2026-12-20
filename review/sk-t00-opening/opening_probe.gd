extends SceneTree
# Physical keys only. No teleport, world mutation or collision overrides.
var game
var actor
var first_ledge: StaticBody2D
var t := 0
var contacts := 0
var first_contact := {}
var apex := 0.0
var furthest := 0.0
var crossed := false
var landed_on_ledge := false

func _initialize():
    call_deferred("run")

func key(code, down):
    var event := InputEventKey.new()
    event.physical_keycode = code
    event.keycode = code
    event.pressed = down
    Input.parse_input_event(event)

func frames(n):
    for j in range(n):
        await physics_frame
        t += 1
        if not is_instance_valid(actor) or not is_instance_valid(first_ledge): continue
        apex = minf(apex, actor.position.y)
        furthest = maxf(furthest,actor.position.x)
        if actor.position.x > 350.0: crossed = true
        for i in range(actor.get_slide_collision_count()):
            var c = actor.get_slide_collision(i)
            if c.get_collider() != first_ledge: continue
            var normal: Vector2 = c.get_normal()
            if normal.y < -0.9: landed_on_ledge = true
            if absf(normal.x) > 0.9:
                contacts += 1
                if first_contact.is_empty():
                    first_contact = {"tick":t,"x":actor.position.x,"y":actor.position.y,"normal":[normal.x,normal.y],"jump_count":actor.jump_count,"crouching":actor.crouching}

func trial(label,delay,hold1,gap,hold2,duck):
    game = load("res://scenes/main.tscn").instantiate()
    root.add_child(game)
    actor = game.player
    first_ledge = null
    for node in game.get_children():
        if node is StaticBody2D and absf(node.position.x-245.0)<0.1:
            first_ledge = node
            break
    if first_ledge == null:
        push_error("First ledge not found")
        quit(2)
        return
    await frames(36)
    t = 0
    contacts = 0
    first_contact = {}
    apex = actor.position.y
    furthest = actor.position.x
    crossed = false
    landed_on_ledge = false
    var size = first_ledge.get_child(0).shape.size
    var rect = actor.get_node("CollisionShape2D").shape.size
    key(KEY_D,true)
    if duck: key(KEY_S,true)
    await frames(delay)
    if hold1 > 0:
        key(KEY_SPACE,true)
        await frames(hold1)
        key(KEY_SPACE,false)
        await frames(gap)
        if hold2 > 0:
            key(KEY_SPACE,true)
            await frames(hold2)
            key(KEY_SPACE,false)
    await frames(210)
    key(KEY_D,false)
    key(KEY_S,false)
    await frames(15)
    var result = {"case":label,"delay":delay,"hold1":hold1,"gap":gap,"hold2":hold2,"duck":duck,"first_ledge":{"center":[first_ledge.position.x,first_ledge.position.y],"size":[size.x,size.y]},"standing":[rect.x,rect.y],"furthest_x":snappedf(furthest,0.001),"apex_y":snappedf(apex,0.001),"side_contacts":contacts,"first_side":first_contact,"landed_on_ledge":landed_on_ledge,"crossed":crossed,"stars":game.collected_ids.size()}
    print("OPENING ",JSON.stringify(result))
    game.queue_free()
    await process_frame
    await physics_frame

func run():
    await trial("walk",0,0,0,0,false)
    await trial("crouch",0,0,0,0,true)
    for delay in [0,8,16,24]:
        await trial("single_short",delay,5,0,0,false)
        await trial("single_held",delay,24,0,0,false)
        await trial("double_short",delay,5,7,3,false)
        await trial("double_held",delay,20,2,19,false)
    print("OPENING_COMPLETE 18")
    quit()
