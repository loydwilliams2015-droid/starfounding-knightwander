extends "res://rc4/expedition.gd"
## Protected-height adaptive review layer. No gameplay/persistence changes.
const MIN_VIEW:=Vector2i(720,540)
var secondary_controls:Label
var initial_scale:Vector2i
var initial_aspect:int
var initial_mode:int
var layout_ready:=false
var last_fit:Dictionary={}
var fit_recomputations:=0

func _ready()->void:
    var window:=get_tree().root
    initial_scale=window.content_scale_size
    initial_aspect=window.content_scale_aspect
    initial_mode=window.content_scale_mode
    window.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
    window.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_KEEP_HEIGHT
    window.content_scale_size=MIN_VIEW
    super._ready()
    secondary_controls=label_at(11,Color("c8bde8"))
    layout_ready=true
    layout()
    refresh_hud()

static func protected_hud_rect(view:Vector2)->Rect2:
    return Rect2(Vector2(12,10),Vector2(minf(700,maxf(120,view.x-24)),137))

func layout()->void:
    super.layout()
    if not layout_ready or hud==null:return
    var box:=protected_hud_rect(get_viewport_rect().size)
    hud.position=box.position
    hud.size=box.size
    var labels:Array[Label]=[title_label,progress,guide,clue,controls,secondary_controls,status_label]
    var ys:=[6,29,50,71,92,106,120]
    var heights:=[23,21,21,21,14,14,14]
    for i in range(labels.size()):
        labels[i].position=Vector2(12,ys[i])
        labels[i].size=Vector2(box.size.x-24,heights[i])
    refresh_hud()

func refresh_hud()->void:
    super.refresh_hud()
    if not layout_ready:return
    controls.text="A/D move   Ctrl crouch   Space jump   K cast   E shrine   I inventory"
    secondary_controls.text="P/L save/load   R replay   Esc close   M reduced motion"
    # Keep the role and current quality readable; Q/U remain independent.
    status_label.text="Q quality: %s   |   U sound: %s   |   Motion: %s"%[fx.MODES[fx.mode],"off" if fx.muted else "on","reduced" if reduced_motion else "standard"]
    for pair in [[title_label,17],[progress,14],[guide,14],[clue,13],[controls,11],[secondary_controls,11],[status_label,11]]:
        fit_label(pair[0],pair[1])

func fit_label(label:Label,maximum:int)->void:
    var id:=label.get_instance_id()
    var font:=label.get_theme_font("font")
    var cached:Dictionary=last_fit.get(id,{})
    if cached.get("text")==label.text and cached.get("width")==label.size.x and cached.get("font")==font and cached.get("maximum")==maximum:return
    fit_recomputations+=1
    last_fit[id]={"text":label.text,"width":label.size.x,"font":font,"maximum":maximum}
    var selected:=maximum
    while selected>10 and font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,selected).x>label.size.x-1.0:
        selected-=1
    if label.get_theme_font_size("font_size")!=selected:
        label.add_theme_font_size_override("font_size",selected)

func _exit_tree()->void:
    if not layout_ready:return
    var window:=get_tree().root
    if is_instance_valid(window):
        window.content_scale_mode=initial_mode
        window.content_scale_aspect=initial_aspect
        window.content_scale_size=initial_scale
