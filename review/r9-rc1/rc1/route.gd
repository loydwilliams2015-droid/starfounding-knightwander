extends "res://rc0/route.gd"
## RC1 presentation-only extension; RC0 remains the sole route authority.
const DISCOVERY := preload("res://rc1/assets/seal_discovery.svg")
const COMPLETION := preload("res://rc1/assets/seal_complete.svg")
const CONSTELLATION := preload("res://rc1/assets/constellation.svg")
const PLUM := Color("43375c")
const PALE := Color("f3e8d7")
const AQUA := Color("86d4c3")
const PANEL_BG := Color("20182f")
const PHASES := ["I  •  The low arch", "II  •  The wandering corridor", "III  •  The star shrine"]
var compact_panel: Panel
var phase_label: Label
var guidance_label: Label
var progress_label: Label
var feedback_label: Label
var control_label: Label
var icon: TextureRect
var restart_pending := false
var refresh_count := 0
var _last_signature := ""

func _ready() -> void:
    super._ready()
    # Replace only the wrapper HUD; the player, camera, collider and parallax are inherited.
    var old_panel: Node = heading.get_parent()
    old_panel.free()
    heading = null
    details = null
    feedback = null
    return_label = null
    compact_panel = Panel.new()
    var style := StyleBoxFlat.new()
    style.bg_color = Color(PANEL_BG, 0.96)
    style.border_color = Color("85739c")
    style.set_border_width_all(1)
    style.set_corner_radius_all(6)
    compact_panel.add_theme_stylebox_override("panel", style)
    compact_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud_canvas.add_child(compact_panel)
    icon = TextureRect.new()
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
    compact_panel.add_child(icon)
    phase_label = label_at(compact_panel, Vector2.ZERO, 17, GOLD)
    progress_label = label_at(compact_panel, Vector2.ZERO, 15, PALE)
    guidance_label = label_at(compact_panel, Vector2.ZERO, 14, PALE)
    feedback_label = label_at(compact_panel, Vector2.ZERO, 13, LAVENDER)
    control_label = label_at(compact_panel, Vector2.ZERO, 11, LAVENDER)
    for l in [phase_label, progress_label, guidance_label, feedback_label, control_label]:
        l.clip_text = true
    get_viewport().size_changed.connect(_update_layout)
    _update_layout()
    refresh_hud()

static func layout_for(viewport_size: Vector2) -> Rect2:
    # Logical HUD only. Preserve the inherited world projection and camera.
    var margin := clampf(viewport_size.x * 0.015, 8.0, 16.0)
    return Rect2(Vector2(margin, 10), Vector2(minf(500, viewport_size.x-2*margin), 116))

func _update_layout() -> void:
    if not is_instance_valid(compact_panel): return
    var frame := layout_for(get_viewport_rect().size)
    compact_panel.position = frame.position
    compact_panel.size = frame.size
    icon.position = Vector2(8, 8)
    icon.size = Vector2(48, 48)
    for i in range(5):
        var l: Label = [phase_label, progress_label, guidance_label, feedback_label, control_label][i]
        var x := 61.0 if i < 2 else 11.0
        l.position = Vector2(x, [8.0,31.0,57.0,77.0,97.0][i])
        l.size = Vector2(frame.size.x-x-9, [22.0,20.0,19.0,18.0,16.0][i])

func next_mark() -> int:
    for id in range(STATE.MARKS.size()):
        if not state.collected.has(id):return id
    return -1

func phase_index() -> int:
    var missing := next_mark()
    if missing < 0 or missing >= 6: return 2
    if missing >= 2: return 1
    return 0

func guidance() -> String:
    if state.completed: return "Journey complete. Press R to replay."
    var missing := next_mark()
    if missing < 0: return "All marks found. Approach shrine; press E."
    var dx: float = STATE.MARKS[missing].x-stage.demo.actor.global_position.x
    var direction := "left" if dx < -50 else ("right" if dx > 50 else "nearby")
    if missing == 1: return "Low arch: hold Ctrl to crouch. Mark %s." % direction
    if missing in [2,5]: return "Airborne mark %s. Jump with Space." % direction
    return "Follow the next star mark %s." % direction

func feedback_text() -> String:
    if state.completed: return "Shrine opened • 8 marks accounted for"
    if notice_time <= 0: return "Explore at your own pace."
    if notice.begins_with("Recovered"): return "Checkpoint restored • marks retained"
    if notice.begins_with("The shrine needs"): return "Shrine sealed • collect every mark"
    if notice.begins_with("Move closer"): return "Shrine interaction requires nearby contact"
    if notice.begins_with("Constellation complete"): return "Constellation assembled • shrine awaits"
    if notice.begins_with("Star mark found"): return "Star mark recovered"
    return "Explore the route and recover the eight marks."

func shrine_status() -> String:
    if state.completed: return "OPEN"
    if state.collected.size() == STATE.MARKS.size(): return "READY  ·  E"
    return "SEALED"

func refresh_hud() -> void:
    if not is_instance_valid(compact_panel): return
    var phase: String = PHASES[phase_index()]
    var progress := "Marks %d / 8   •   Checkpoint %d" % [state.collected.size(),state.checkpoint_index]
    var guide := guidance()
    var status := feedback_text()
    var signature := "%s|%s|%s|%s|%s" % [phase,progress,guide,status,state.completed]
    if signature == _last_signature: return
    _last_signature = signature
    refresh_count += 1
    phase_label.text = "Journey complete" if state.completed else phase
    progress_label.text = progress
    guidance_label.text = guide
    feedback_label.text = status
    control_label.text = "QA  •  A/D move   Ctrl crouch   Space jump   E shrine   R replay"
    icon.texture = COMPLETION if state.completed else DISCOVERY
    phase_label.modulate = AQUA if state.completed else Color.WHITE

func draw_markers() -> void:
    # Static, event-invalidated feedback only — no secondary motion or new lighting load.
    for i in range(STATE.MARKS.size()):
        if state.collected.has(i): continue
        var pos: Vector2 = STATE.MARKS[i]
        marker_canvas.draw_texture_rect(SEAL,Rect2(pos-Vector2(18,18),Vector2(36,36)),false)
    var p: Vector2 = STATE.SHRINE
    var ready: bool = state.collected.size() == STATE.MARKS.size()
    var rim := AQUA if state.completed else (GOLD if ready else LAVENDER)
    marker_canvas.draw_rect(Rect2(p-Vector2(40,108),Vector2(80,108)),PLUM)
    marker_canvas.draw_rect(Rect2(p-Vector2(40,108),Vector2(80,108)),rim,false,2)
    marker_canvas.draw_texture_rect(COMPLETION if state.completed else (CONSTELLATION if ready else DISCOVERY),Rect2(p-Vector2(30,97),Vector2(60,60)),false)
    var caption := shrine_status()
    var font := ThemeDB.fallback_font
    var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
    marker_canvas.draw_string(font,p-Vector2(width/2.0,21),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,12,rim)
    marker_canvas.draw_string(font,p-Vector2(49,117),"STAR SHRINE",HORIZONTAL_ALIGNMENT_LEFT,-1,14,rim)

func _input(event: InputEvent) -> void:
    # Consume E/R before nested QA scene input. Existing movement actions untouched.
    if not event is InputEventKey or not event.pressed or event.echo: return
    var code: int = event.keycode if event.keycode != 0 else event.physical_keycode
    if code == KEY_E:
        request_shrine()
        get_viewport().set_input_as_handled()
    elif code == KEY_R:
        get_viewport().set_input_as_handled()
        if not restart_pending:
            restart_pending = true
            _restart_scene.call_deferred()

func _unhandled_input(_event: InputEvent) -> void:
    pass

func _restart_scene() -> void:
    # Reload only this session. No file writes, no save slots, no extra awards.
    if get_tree().current_scene == self:
        get_tree().reload_current_scene()
    else:
        restart_pending = false
