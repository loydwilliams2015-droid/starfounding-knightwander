extends "res://rc3/expedition.gd"
## RC4 observes RC3 — no changes to collision, progression, or save format.
const FX:=preload("res://rc4/presentation.gd")
var fx:Node2D
var status_label:Label

func _ready()->void:
    super._ready()
    fx=FX.new()
    add_child(fx)
    fx.configure(self)
    status_label=label_at(11,Color("c8bde8"))
    layout()
    refresh_hud()

static func hud_rect(view:Vector2)->Rect2:
    return Rect2(Vector2(12,10),Vector2(minf(700,view.x-24),120))

func layout()->void:
    super.layout()
    if hud==null:return
    var box:=hud_rect(get_viewport_rect().size)
    hud.position=box.position;hud.size=box.size
    for l in [title_label,progress,guide,clue,controls]:
        l.size.x=hud.size.x-24
    controls.position.y=91;controls.size.y=15
    if status_label!=null:
        status_label.position=Vector2(12,105)
        status_label.size=Vector2(hud.size.x-24,14)

func _input(event:InputEvent)->void:
    if event is InputEventKey and event.pressed and not event.echo:
        var code:int=event.keycode if event.keycode!=0 else event.physical_keycode
        if code==KEY_Q and fx!=null:
            fx.set_mode((fx.mode+1)%3)
            tell("Presentation: "+fx.MODES[fx.mode])
            refresh_hud()
            get_viewport().set_input_as_handled();return
        if code==KEY_U and fx!=null:
            fx.set_muted(not fx.muted)
            tell("Sound muted." if fx.muted else "Sound enabled.")
            refresh_hud()
            get_viewport().set_input_as_handled();return
    super._input(event)

func _physics_process(dt:float)->void:
    super._physics_process(dt)
    if fx!=null:fx.observe(dt)
    refresh_hud()

func load_game(path:String=RC3_SLOT)->bool:
    var ok:=super.load_game(path)
    if ok and fx!=null:fx.sync()
    return ok

func refresh_hud()->void:
    super.refresh_hud()
    if controls==null or status_label==null or fx==null:return
    controls.text="A/D move   Ctrl crouch   Space jump   K cast   E shrine   I items   P/L save/load   M motion   R replay"
    status_label.text="Q quality: %s   |   U sound: %s   |   Motion: %s"%[fx.MODES[fx.mode],"off" if fx.muted else "on","reduced" if reduced_motion else "standard"]
