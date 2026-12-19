#!/usr/bin/env python3
"""Render engineering diagrams from native Godot headless state. Not screenshots.
No sprite textures or reference artwork are loaded or copied."""
import json, math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT=Path(__file__).resolve().parent
TRACE=ROOT/'evidence/traces'
OUT=ROOT
BG='#151320'; PANEL='#252032'; LINE='#7b6c91'; TEXT='#eee6dc'; MUTED='#aaa1b4'; GOLD='#d8b66d'; AQUA='#86d4c3'
def font(n, bold=False):
    return ImageFont.truetype("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf",max(8,round(n)))
def read(ratio,mode=0):
    return json.loads((TRACE/f'{ratio}_{mode}.json').read_text())
def diamond(draw,x,y,rad,color,outline=None):
    draw.polygon([(x,y-rad),(x+rad,y),(x,y+rad),(x-rad,y)],fill=color,outline=outline)
def panel(f,scale=1):
    w,h=f['view']; im=Image.new('RGB',(round(w*scale),round(h*scale)),PANEL);d=ImageDraw.Draw(im)
    ox,oy=f['canvas_origin']
    def pt(p):return ((p[0]+ox)*scale,(p[1]+oy)*scale)
    def worldrect(r):
        x,y=pt(r[:2]);return (x,y,x+r[2]*scale,y+r[3]*scale)
    def localrect(r):return tuple(v*scale for v in (r[0],r[1],r[0]+r[2],r[1]+r[3]))
    # Plain diagram grid, not simulated parallax, textures, illumination, or art.
    for x in range(int(math.floor(-ox/120)*120),int(w-ox)+120,120):
        px=pt((x,0))[0];d.line((px,0,px,h*scale),fill='#30293e')
    for y in range(int(math.floor(-oy/90)*90),int(h-oy)+90,90):
        py=pt((0,y))[1];d.line((0,py,w*scale,py),fill='#30293e')
    # Dotted-style light allocation circles are outlined only; not a lighting preview.
    for l in f['lights']:
        x,y=pt(l['pos']);r=l['radius']*scale
        d.ellipse((x-r,y-r,x+r,y+r),outline='#'+l['color'],width=max(1,round(scale)))
    for s in f['solids']:
        x1,y1,x2,y2=worldrect(s['rect'])
        d.rectangle((x1,y1,x2,y2),fill='#'+s['color'],outline='#9b8da4',width=max(1,round(scale)))
    for st in f['stars']:
        if not st['collected']:
            x,y=pt(st['pos']);diamond(d,x,y,13*scale,GOLD,'#f4e2b8')
    for s in f['shrines']:
        x,y=s['pos']; rim=AQUA if s['restored'] else GOLD if s['ready'] else '#b9a8d2'
        d.rectangle(worldrect((x-42,y-110,84,110)),fill='#43375c',outline=rim,width=max(1,round(2*scale)))
        px,py=pt((x,y-70));rad=18*scale
        d.ellipse((px-rad,py-rad,px+rad,py+rad),outline=rim,width=max(1,round(2*scale)))
        diamond(d,px,py,7*scale,rim)
        d.text((px,py+27*scale),'OPEN' if s['restored'] else 'READY' if s['ready'] else 'SEALED',font=font(10*scale,True),fill=rim,anchor='mm')
    for g in f['guardians']:
        if g['defeated']:continue
        r=worldrect(g['bounds']);d.rounded_rectangle(r,radius=6*scale,outline=GOLD,fill='#59465b',width=max(1,round(2*scale)))
        x1,y1,x2,y2=r
        for n in range(g['hp']):d.rectangle((x1+n*13*scale,y1-10*scale,x1+n*13*scale+9*scale,y1-5*scale),fill=GOLD)
    for b in f['bolts']:
        x,y=pt(b);d.ellipse((x-15*scale,y-7*scale,x+15*scale,y+7*scale),fill=GOLD,outline='#fff4c8')
    # The actor is intentionally represented by its measured physical rectangle.
    r=worldrect(f['actor']);d.rectangle(r,fill='#344b54',outline=AQUA,width=max(1,round(2*scale)))
    x1,y1,x2,y2=r
    d.line((x1,y2,x2,y2),fill='#d7fff2',width=max(1,round(3*scale)))
    d.text(((x1+x2)/2,(y1+y2)/2),'P',fill='#d7fff2',font=font(16*scale,True),anchor='mm')
    # Copy actual logical HUD position and labels; font is a diagram substitute.
    d.rounded_rectangle(localrect(f['hud']),radius=5*scale,fill='#21182f',outline='#7d6a92',width=max(1,round(scale)))
    for label in f['labels']:
        x,y,wid,hei=label['rect'];size=label['font_size']*scale
        ff=font(size)
        while d.textlength(label['text'],font=ff)>wid*scale-1 and size>8:
            size-=1;ff=font(size)
        d.text((x*scale,(y+1)*scale),label['text'],fill='#'+label['color'],font=ff)
    d.rectangle((0,0,im.width-1,im.height-1),outline=LINE,width=1)
    return im
def header(draw,title,subtitle):
    draw.text((32,26),title,font=font(34,True),fill=TEXT)
    draw.text((32,72),subtitle,font=font(18),fill=MUTED)
def legend(draw,x,y):
    entries=[(AQUA,'P = authoritative actor collider'),(GOLD,'Diamond = uncollected star; gold box = guardian'),('#b9a8d2','Shrine/state glyph'),('#9b8da4','Solid collision boundaries'),('#b4a1e5','Circles = active light allocation (not illumination)')]
    for i,(c,t) in enumerate(entries):
        draw.rectangle((x,y+i*28,x+18,y+i*28+16),outline=c,width=2)
        draw.text((x+30,y+i*28-3),t,font=font(17),fill=TEXT)
names=['01  Spawn','02  Crouch beneath arch','03  Rising jump','04  Star bolt in flight','05  Constellation open','06  Court restored','07  Expedition complete']
def milestones():
    data=read('169'); frames=data['frames'];scale=.83
    pw,ph=round(960*scale),round(540*scale);margin=32;gap=24;rowh=ph+77
    W=2*pw+2*margin+gap;H=118+4*rowh+20
    im=Image.new('RGB',(W,H),BG);d=ImageDraw.Draw(im)
    header(d,'RC5 • Expedition review','NATIVE HEADLESS STATE DIAGRAMS  /  NOT SCREENSHOTS  /  16:9 • STANDARD')
    for i,f in enumerate(frames):
        x=margin+(i%2)*(pw+gap);y=120+(i//2)*rowh
        d.text((x,y),names[i],font=font(21,True),fill=TEXT)
        d.text((x,y+30),f"Tick {f['tick']}    •    Stars {f['marks']}/18    •    Seals {f['seals']}/3",font=font(16),fill=MUTED)
        im.paste(panel(f,scale),(x,y+56))
    x=margin+pw+gap;y=120+3*rowh
    d.text((x,y),'Reading the evidence',font=font(22,True),fill=TEXT)
    d.text((x,y+36),'World positions, camera transforms and HUD labels',font=font(18),fill=MUTED)
    d.text((x,y+59),'come from the actual automated route.',font=font(18),fill=MUTED)
    legend(d,x,y+111)
    for i,t in enumerate(['Reference sprite pixels omitted deliberately.','Parallax, surface shading and lighting omitted.','Use the desktop collector for real game screenshots.']):
        d.text((x,y+275+i*30),t,font=font(17),fill=MUTED)
    im.save(OUT/'RC5_runtime_route_review.png',optimize=True)
def aspects():
    frames=[read(r)['frames'][4] for r in ['43','169','219']];scale=.8
    W=1100;H=1700
    im=Image.new('RGB',(W,H),BG);d=ImageDraw.Draw(im)
    header(d,'RC5 • Protected viewport framing','NATIVE HEADLESS STATE DIAGRAMS  /  NOT SCREENSHOTS  /  SAME ROUTE MOMENT')
    y=120
    for title,f in zip(['4:3 classic','16:9 standard','21:9 ultrawide'],frames):
        pw,ph=round(f['view'][0]*scale),round(f['view'][1]*scale)
        x=(W-pw)//2
        d.text((x,y),f"{title}   |   {int(f['view'][0])} × {int(f['view'][1])} logical",font=font(21,True),fill=TEXT)
        im.paste(panel(f,scale),(x,y+34))
        y+=ph+68
    d.text((32,y+7),'All three: 540 logical height; standing collider 120 (22.22%); same camera zoom.',font=font(17),fill=TEXT)
    d.text((32,y+33),'Equal vertical scale; wider formats reveal more horizontal world. No sprite art shown.',font=font(17),fill=MUTED)
    im.save(OUT/'RC5_aspect_review.png',optimize=True)
if __name__=='__main__':
    milestones();aspects()
