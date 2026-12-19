extends Node2D
## Original modular, static, horizontally repeatable plum landscape.
## No collisions, scripts per prop, particle emitters or animated fills.
var kind:=0
const W:=960.0
func _ready()->void:queue_redraw()
func _draw()->void:
    match kind:
        0:
            draw_rect(Rect2(0,-1100,W,2200),Color("1b182b"))
            draw_rect(Rect2(0,-250,W,900),Color("32283f"))
            for i in range(31):
                var p:=Vector2(17+(i*173)%928,-430+(i*79)%356)
                draw_circle(p,1.6 if i%7==0 else 0.8,Color("c3a88d",0.7))
        1:
            var pts:=PackedVector2Array([Vector2(0,600)])
            for i in range(13):
                var x:=i*80.0
                var y:=-45.0-sin(float(i)*TAU/12.0)*75-cos(float(i)*TAU/4.0)*19
                pts.append(Vector2(x,y))
            pts.append(Vector2(W,600))
            draw_colored_polygon(pts,Color("3e3555"))
        2:
            draw_rect(Rect2(0,185,W,410),Color("30283e"))
            for i in range(8):
                var x:=i*120.0+12
                var y:=24.0+float((i*37)%4)*31
                draw_rect(Rect2(x,y,96,500),Color("493b59"))
                draw_rect(Rect2(x-5,y-9,106,9),Color("584865"))
                for j in range(4):
                    draw_rect(Rect2(x+12+j*22,y-20,12,20),Color("584865"))
                for j in range(3):
                    draw_rect(Rect2(x+23+j*23,y+49,8,32),Color("ad916b",0.38))
        3:
            for i in range(12):
                var x:=i*80.0+40
                var y:=375.0+sin(float(i)*TAU/12.0)*17
                draw_line(Vector2(x,y),Vector2(x-8,y-100),Color("292738"),9)
                draw_circle(Vector2(x-12,y-93),26,Color("3d3a4d"))
                draw_circle(Vector2(x+14,y-80),23,Color("3d3a4d"))
        4:
            for i in range(6):
                var x:=i*160.0+30
                draw_rect(Rect2(x,386,92,64),Color("342e43"))
                draw_line(Vector2(x,386),Vector2(x+92,386),Color("62546d"),2)
        5:
            for i in range(12):
                var x:=i*80.0
                draw_rect(Rect2(x+3,458,73,7),Color("65556e"))
                draw_line(Vector2(x+4,467),Vector2(x+40,490),Color("4d425b"),2)
