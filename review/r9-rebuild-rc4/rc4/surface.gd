extends Node2D
## Decorative only; exact collider rectangle bounds are read once.
var bounds:=Rect2()
var material_texture:CanvasTexture
func _ready()->void:
    texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
    texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
    modulate=Color(0.95,0.90,1.0,0.82)
    queue_redraw()
func _draw()->void:
    draw_texture_rect(material_texture,bounds,true)
    draw_line(bounds.position,Vector2(bounds.end.x,bounds.position.y),Color("9885a4"),2.0)
