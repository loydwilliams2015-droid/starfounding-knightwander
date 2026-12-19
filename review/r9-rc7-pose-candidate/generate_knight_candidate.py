from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import hashlib,json
R=Path(__file__).resolve().parent
A=R/'rc7/assets'
# Entirely original geometric pixel art; no existing sprite file read.
# An articulated copper-haired relicwright, amber lantern, plum cloak & silver cuirass.
INK='#1e182a'; DARK='#30253f'; PLUM='#43375c'; CLOAK='#60507c'; LIT='#9384b3'
STEEL='#768898'; LIGHT='#b8c4ce'; WHITE='#e7e4d6'; GOLD='#d8b66d'; EMBER='#bf7449'; HAIR='#9c5139'; SKIN='#dcb192'; BOOT='#483846'
def pose(h,level):
    im=Image.new('RGBA',(64,h),(0,0,0,0));d=ImageDraw.Draw(im)
    # Distinct authored joint locations. Foot anchor is invariant, not a scaled pose.
    data=[(29,19,29,51,32,83,40,106,46,119,21,104,20,119),
          (31,19,28,45,30,69,44,88,46,103,18,88,18,103),
          (34,20,29,40,26,56,43,69,45,85,15,69,18,85),
          (36,24,27,37,24,46,42,57,48,71,13,57,17,71)][level]
    hx,hy,sx,sy,px,py,kx,ky,fx,fy,k2x,k2y,f2x,f2y=data
    dy=h-1-fy; fy+=dy; f2y+=dy
    def poly(points,color,outline=INK):d.polygon(points,fill=color,outline=outline)
    def line(points,color,width=1):d.line(points,fill=color,width=width)
    def limb(a,b,c,width,col,highlight):
        line([a,b,c],INK,width+4);line([a,b,c],col,width);line([(a[0]-2,a[1]),(b[0]-2,b[1]),(c[0]-2,c[1])],highlight,2)
    # A tapered cloth silhouette, separate from armor and boot contours.
    poly([(sx-11,sy-13),(sx+1,sy-7),(px+1,py+8),(k2x+1,min(h-8,k2y+11)),(6,min(h-12,py+18)),(10,sy+8)],PLUM)
    poly([(sx-9,sy-10),(sx-2,sy-6),(px-3,py+2),(13,min(h-11,py+15)),(8,min(h-15,py+7))],CLOAK)
    line([(sx-8,sy-6),(12,sy+10),(12,min(h-12,py+11))],LIT,2)
    limb((px-7,py-2),(k2x,k2y),(f2x,h-7),10,DARK,STEEL)
    poly([(f2x-7,h-10),(f2x+4,h-10),(f2x+9,h-5),(f2x+9,h-1),(f2x-8,h-1)],BOOT)
    d.line((f2x-5,h-2,f2x+7,h-2),fill=GOLD,width=1)
    limb((px+6,py-3),(kx,ky),(fx,h-7),12,STEEL,LIGHT)
    poly([(fx-7,h-11),(fx+4,h-11),(min(60,fx+10),h-5),(min(60,fx+10),h-1),(fx-7,h-1)],BOOT)
    d.line((fx-4,h-3,min(59,fx+8),h-3),fill=GOLD,width=1)
    # Recessed dark armor assembly with silver bevels.
    poly([(sx-12,sy-14),(sx+8,sy-14),(sx+14,sy-3),(px+12,py-3),(px+5,py+8),(px-10,py+4),(sx-13,sy+7)],DARK)
    poly([(sx-8,sy-11),(sx+8,sy-11),(sx+10,sy+1),(px+8,py-6),(px,py-2),(px-6,py-5),(sx-9,sy+4)],STEEL)
    line([(sx-7,sy-8),(sx+7,sy-8),(sx+8,sy+1)],LIGHT,2)
    poly([(px-11,py-5),(px+11,py-5),(px+10,py+1),(px-10,py+1)],BOOT)
    d.rectangle((px-2,py-5,px+3,py+1),fill=GOLD,outline=INK)
    # Head, hair and visor: original angular relicwright identity.
    poly([(hx-11,hy-8),(hx-4,hy-11),(hx+7,hy-10),(hx+13,hy-3),(hx+10,hy+12),(hx+3,hy+16),(hx-9,hy+9)],HAIR)
    poly([(hx-6,hy-5),(hx+7,hy-6),(hx+12,hy+1),(hx+9,hy+10),(hx+4,hy+13),(hx-5,hy+9)],SKIN)
    poly([(hx-10,hy-6),(hx-4,hy-10),(hx+7,hy-9),(hx+10,hy-4),(hx+3,hy-2),(hx-2,hy+4),(hx-8,hy+6)],EMBER)
    line([(hx-6,hy-6),(hx+2,hy-7),(hx+6,hy-5)],GOLD,2)
    d.rectangle((hx+5,hy+3,hx+8,hy+4),fill=INK);d.point((hx+7,hy+3),fill=WHITE)
    d.line((hx+8,hy+9,hx+10,hy+9),fill=HAIR,width=1)
    # Neck scarf and distinctive crescent pin.
    poly([(hx-9,hy+11),(hx+3,hy+15),(sx+11,sy-12),(sx-8,sy-9),(sx-12,sy-14)],PLUM)
    d.ellipse((sx+1,sy-13,sx+8,sy-6),fill=GOLD,outline=INK);d.ellipse((sx+4,sy-12,sx+8,sy-8),fill=PLUM)
    # Forearm and compact lantern held out in front; extends only within canvas.
    shoulder=(sx+8,sy-7);elbow=(min(47,sx+17),sy+4);hand=(min(51,sx+21),sy+10)
    limb(shoulder,elbow,hand,8,STEEL,LIGHT)
    d.ellipse((shoulder[0]-6,shoulder[1]-5,shoulder[0]+6,shoulder[1]+6),fill=LIGHT,outline=INK)
    lx,ly=hand[0],hand[1]+8
    poly([(lx-6,ly-8),(lx+6,ly-8),(lx+8,ly-3),(lx+6,ly+6),(lx-6,ly+6),(lx-8,ly-3)],DARK)
    poly([(lx-4,ly-4),(lx+4,ly-4),(lx+4,ly+3),(lx-4,ly+3)],GOLD)
    d.line((lx,ly-4,lx,ly+3),fill=WHITE,width=1)
    d.line((lx-4,ly,lx+4,ly),fill=WHITE,width=1)
    return im
names=[('standing',128),('settling',112),('compression',94),('crouching',80)]
A.mkdir(parents=True,exist_ok=True)
imgs=[];manifest=[]
for i,(n,h) in enumerate(names):
    im=pose(h,i);p=A/(n+'.png');im.save(p,optimize=True);imgs.append(im)
    box=im.getbbox();assert box and box[3]==h and box[0]>=0 and box[2]<=64
    manifest.append(dict(pose=n,size=[64,h],occupied_bounds=list(box),sha256=hashlib.sha256(p.read_bytes()).hexdigest()))
# Eight frame mapping with bottom aligned cell layout, separate from existing source.
atlas=Image.new('RGBA',(512,128))
for tick,i in enumerate([0,0,1,2,3,3,3,3]):atlas.alpha_composite(imgs[i],(tick*64,128-imgs[i].height))
atlas.save(A/'pose_atlas.png',optimize=True)
(A/'manifest.json').write_text(json.dumps(dict(scope='Original candidate artwork; not approved production source; no existing sprite pixels read',anchor='bottom-center',sequence=[0,0,1,2,3,3,3,3],frames=manifest,atlas_sha256=hashlib.sha256((A/'pose_atlas.png').read_bytes()).hexdigest()),indent=2)+'\n')
# Original review sheet rendered directly from the authored candidate.
sheet=Image.new('RGB',(1032,680),'#171522');d=ImageDraw.Draw(sheet)
def font(s,b=False):return ImageFont.truetype('DejaVuSans-Bold.ttf' if b else 'DejaVuSans.ttf',s)
d.text((28,24),'RC7  •  Relicwright pose candidate',font=font(30,1),fill='#eee6dc')
d.text((28,65),'ORIGINAL ART STUDY  /  NOT GAMEPLAY SCREENSHOTS  /  REVIEW ONLY',font=font(15),fill='#aaa1b4')
for i,(im,(n,h)) in enumerate(zip(imgs,names)):
    x=28+i*248;y=112
    d.rounded_rectangle((x,y,x+232,y+445),radius=9,fill='#2f283f',outline='#756589',width=1)
    d.text((x+14,y+12),n.title(),font=font(19,1),fill='#eee6dc')
    d.text((x+14,y+39),f'64 × {h} px',font=font(14),fill='#c8bde8')
    enlarged=im.resize((im.width*3,im.height*3),Image.Resampling.NEAREST)
    sheet.paste(enlarged,(x+20,y+431-enlarged.height),enlarged)
    d.line((x+9,y+431,x+223,y+431),fill='#86d4c3',width=2)
    d.line((x+116,y+435,x+116,y+442),fill='#86d4c3',width=2)
d.text((28,579),'Shared foot anchor • separate authored poses • plum mantle / copper hair / amber lantern',font=font(17),fill='#eee6dc')
d.text((28,612),'No change to collision, movement, camera zoom or the incumbent source sprite architecture.',font=font(15),fill='#aaa1b4')
sheet.save(R/'RC7_original_pose_review.png',optimize=True)
