#!/usr/bin/env python3
"""Validate collector returns, not prove authenticity or replace human acceptance."""
import argparse,hashlib,json,math,struct,zlib
from pathlib import Path
CASES={"route_43_0":("4:3",720,0),"route_169_0":("16:9",960,0),"route_219_0":("21:9",1260,0),"route_169_1":("16:9",960,1),"route_169_2":("16:9",960,2)}
LABELS=["01_spawn","02_low_arch","03_jump","04_star_bolt","05_constellation","06_court_restored","07_expedition_complete"]
MODES=["Standard","Economy","Flat"]
def require(ok,msg):
    if not ok:raise ValueError(msg)
def load(path):
    require(path.is_file() and not path.is_symlink(),f"Missing or symlink: {path}")
    require(path.stat().st_size<5_000_000,f"Oversized JSON: {path}")
    return json.loads(path.read_text())
def png(path):
    require(path.is_file() and not path.is_symlink(),f"Missing or symlink: {path}")
    require(0<path.stat().st_size<=50_000_000,"PNG size out of bounds")
    b=path.read_bytes();require(b[:8]==b"\x89PNG\r\n\x1a\n","PNG signature")
    i=8;dims=None;seen_idat=False;end=False
    while i<len(b):
        require(i+12<=len(b),"Truncated PNG chunk")
        size,kind=struct.unpack(">I4s",b[i:i+8]);require(i+12+size<=len(b),"Truncated PNG payload")
        data=b[i+8:i+8+size];crc=struct.unpack(">I",b[i+8+size:i+12+size])[0]
        require(zlib.crc32(kind+data)&0xffffffff==crc,"PNG CRC mismatch")
        if i==8:
            require(kind==b"IHDR" and size==13,"PNG IHDR missing")
            dims=struct.unpack(">II",data[:8]);require(all(0<x<=8192 for x in dims),"PNG dimensions invalid")
        if kind==b"IDAT":seen_idat=True
        i+=12+size
        if kind==b"IEND":
            require(size==0 and i==len(b),"Invalid IEND or trailing bytes");end=True;break
    require(seen_idat and end and dims is not None,"PNG incomplete")
    return dims,hashlib.sha256(b).hexdigest()
def real_renderer(d,key="renderer"):
    require(d.get("engine")=="4.7.2-stable (official)","Wrong engine version")
    require(d.get(key)=="gl_compatibility","Expected compatibility renderer")
    require(isinstance(d.get("gpu"),str) and bool(d["gpu"].strip()),"Adapter missing (headless not acceptable)")
def capture(base):
    count=0
    for name,(ratio,width,mode) in CASES.items():
        directory=base/name;d=load(directory/"route_review.json")
        require(d.get("kind")=="actual rendered captures",f"{name}: headless/unknown evidence")
        real_renderer(d)
        require(d.get("ratio")==ratio and d.get("mode")==mode and d.get("failures")==0 and d.get("score")==630 and d.get("checks")==181,f"{name}: route or screenshot assertions incomplete")
        frames=d["frames"];require([f["label"] for f in frames]==LABELS,f"{name}: missing/unordered milestones")
        require(frames[-1]["marks"]==18 and frames[-1]["seals"]==3 and frames[-1]["score"]==630,f"{name}: final state")
        for f in frames:
            require(f.get("view")==[width,540],f"{name}: logical size")
            filename=f["label"]+".png";require(f.get("image")==filename,"Unexpected image path")
            dims,sha=png(directory/filename)
            require(list(dims)==f.get("image_px") and sha==f.get("image_sha256"),f"{name}: PNG metadata mismatch")
            require(dims[0]>=width and dims[1]>=540 and abs(dims[0]/dims[1]-width/540)<.02,f"{name}: aspect mismatch")
            require(len(f["lights"])<=[4,2,0][mode],f"{name}: lights outside cap")
            count+=1
        require({p.name for p in directory.glob("*.png")}=={x+".png" for x in LABELS},"Unexpected or missing PNGs")
    return count
def profile(base):
    count=0
    for trial in range(1,4):
        d=load(base/f"profile_{trial}"/"desktop_evidence.json")
        require(d.get("kind")=="profile","Wrong profile kind")
        real_renderer(d,"rendering_method")
        rows=d["rows"];require([r["mode"] for r in rows]==MODES,"Missing/unordered quality rows")
        for i,r in enumerate(rows):
            require(r["frames"]==300,"Wrong sample count")
            require(r["window"]=="(1280, 720)" and r["logical"]=="(960.0, 540.0)","Profile resolution mismatch")
            t=[r[k] for k in ["p50_ms","p95_ms","p99_ms","max_ms"]]
            require(all(isinstance(x,(int,float)) and not isinstance(x,bool) and math.isfinite(x) and x>0 for x in t) and t==sorted(t),"Bad timing percentiles")
            require(0<=r["peak_lights"]<=[4,2,0][i] and 0<=r["peak_effects"]<=(0 if i==2 else 8) and r["casts"]>=1,"Profile fixture invalid")
            count+=1
    return count
def verify(base,task):
    return {"capture_files":capture(base) if task in ("capture","all") else None,"profile_rows":profile(base) if task in ("profile","all") else None,"scope":"structural consistency only; does not attest origin, pixel quality, GPU-only timing, audio, or human enjoyment"}
if __name__=="__main__":
    a=argparse.ArgumentParser(description=__doc__);a.add_argument("directory",type=Path);a.add_argument("task",choices=["capture","profile","all"]);args=a.parse_args()
    try:print(json.dumps(verify(args.directory,args.task),indent=2))
    except (ValueError,KeyError,TypeError,IndexError,OSError,ZeroDivisionError) as e:raise SystemExit("EVIDENCE REJECTED: "+str(e))
