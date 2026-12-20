extends SceneTree
# Diagnostic only: no source changes, no direct actions, no teleport, no save calls.
# Input.parse_input_event exercises Godot's input mapping with synthetic OS-style key fields.
var world:Node
var checks:=0
var failed:=0
func _initialize()->void:
    call_deferred("run")
func frames(n:int)->void:
    for i in range(n):await physics_frame
func key(code:int,pressed:bool,ctrl:bool=false)->void:
    var e:=InputEventKey.new()
    e.keycode=code
    e.physical_keycode=code
    e.pressed=pressed
    e.ctrl_pressed=ctrl
    Input.parse_input_event(e)
func check(ok:bool,name:String)->void:
    checks+=1
    if not ok:failed+=1
    print("KEYBOARD ", "PASS " if ok else "FAIL ",name)
func run()->void:
    world=load("res://rc5/expedition.tscn").instantiate()
    root.add_child(world)
    await frames(12)
    var a:CharacterBody2D=world.stage.demo.actor
    var adapter:Node=world.stage.demo.adapter
    var start:=a.position
    key(KEY_D,true);await frames(50);key(KEY_D,false);await frames(3)
    check(a.position.x>start.x+100,"D moves right through mapped input")
    var right:=a.position.x
    key(KEY_A,true);await frames(12);key(KEY_A,false);await frames(3)
    check(a.position.x<right-20,"A moves left")
    key(KEY_SPACE,true);await frames(5);key(KEY_SPACE,false)
    check(a.velocity.y<0.0,"Space triggers ascent")
    await frames(65)
    var standing_height:float=adapter.collider.shape.size.y
    key(KEY_CTRL,true,true);await frames(10)
    check(Input.is_action_pressed("sk_crouch"),"Ctrl with modifier flag maps to crouch action")
    check(adapter.crouched and adapter.collider.shape.size.y<standing_height,"Ctrl lowers collider")
    key(KEY_CTRL,false,false);await frames(10)
    check(not adapter.crouched,"Ctrl release restores stand on clear ground")
    key(KEY_DOWN,true);await frames(10)
    check(adapter.crouched,"Down lowers collider")
    key(KEY_DOWN,false);await frames(10)
    check(not adapter.crouched,"Down release restores stand")
    var shots:int=world.shots
    key(KEY_K,true);await frames(3);key(KEY_K,false);await frames(3)
    check(world.shots==shots+1,"K queues one reconstructed star bolt")
    check(not world.bolts.is_empty(),"Bolt exists after key dispatch")
    await frames(40)
    key(KEY_D,true);await frames(130);key(KEY_D,false);await frames(3)
    print("ARCH approach x=",a.position.x," y=",a.position.y)
    check(a.position.x<520,"Standing actor stopped by first arch")
    var before:=a.position.x
    key(KEY_CTRL,true,true);key(KEY_D,true,true);await frames(90)
    key(KEY_D,false,true);key(KEY_CTRL,false,false);await frames(6)
    print("ARCH exit x=",a.position.x," y=",a.position.y)
    check(a.position.x>before+120,"Ctrl+D chord actual mapped movement under arch")
    print("RC8_KEYBOARD_RESULT checks=",checks," failures=",failed," display=",DisplayServer.get_name())
    quit(1 if failed else 0)
