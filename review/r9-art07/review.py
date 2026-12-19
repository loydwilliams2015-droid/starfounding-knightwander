#!/usr/bin/env python3
"""ART07 clean-room review runner. Preserves both input archives."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import zipfile
from datetime import datetime, timezone

ROOT=Path(__file__).resolve().parent
LABS={
    "reels":{
        "filename":"SK_R9_ART056_reel_lab.zip",
        "sha256":"64995392330b53e1ee360e757447b779205527be794299654f5e1c9c972821f8",
        "project":"SK_R9_ART056_reel_lab",
        "tests":[("feedback_test.gd",46),("reel_test.gd",176)],
        "assets":24,
        "captures":{"settled":"1280x720","carry":"1280x720","correction":"1280x720","reduced":"1280x720","classic":"960x720","ultrawide":"1680x720"},
    },
    "lighting":{
        "filename":"SK_R9_ART0634_shadow_region_lab.zip",
        "sha256":"ea120a147eeaa251de266f6961d60668a082b9ed434fa6a1e6b0d1dbef93bf9f",
        "project":"SK_R9_ART0634_shadow_region_lab",
        "tests":[("light_test.gd",39),("shadow_region_test.gd",128)],
        "assets":23,
        "captures":{k:"1280x720" for k in ("west","shadow_off","economy","midpoint","east","reduced","pier_shifted")},
    },
}

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def fail(reason):
    raise RuntimeError(reason)

def clean_extract(spec,out):
    src=ROOT/spec["filename"]
    if sha(src)!=spec["sha256"]: fail(f"Archive hash mismatch: {src.name}")
    # Known pinned bytes; still reject traversal, links, duplicate entries.
    with zipfile.ZipFile(src) as z:
        checked=set()
        for entry in z.infolist():
            n=Path(entry.filename)
            if n.is_absolute() or ".." in n.parts or not n.parts or n.parts[0]!=spec["project"] or "\\" in entry.filename:
                fail(f"Unsafe archive path: {entry.filename}")
            if (entry.external_attr>>16)&0o170000==0o120000 or entry.filename in checked:
                fail(f"Unsafe/duplicate archive member: {entry.filename}")
            checked.add(entry.filename)
        if z.testzip() is not None: fail("ZIP CRC failure")
        z.extractall(out)
    lab=out/spec["project"]
    manifest=json.loads((lab/"manifest.json").read_text())
    declared=manifest["files"]
    actual={str(p.relative_to(lab)) for p in lab.rglob("*") if p.is_file() and p.name!="manifest.json"}
    if set(declared)!=actual: fail("Archive manifest membership mismatch")
    for name,meta in declared.items():
        f=lab/name
        if f.stat().st_size!=meta["bytes"] or sha(f)!=meta["sha256"]: fail(f"Manifest mismatch: {name}")
    return lab,len(actual)

def run_logged(args,log,timeout=180):
    t=time.monotonic()
    try:
        p=subprocess.run([str(x) for x in args],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=timeout,errors="replace")
        raw=p.stdout
        code=p.returncode
    except subprocess.TimeoutExpired as e:
        raw=(e.stdout or b"")
        if isinstance(raw,bytes): raw=raw.decode(errors="replace")
        raw+="\nTIMEOUT\n"; code=124
    log.write_text(raw,encoding="utf-8")
    return {"exit":code,"seconds":round(time.monotonic()-t,3),"log":log.name},raw

def validate_assertions(raw,expected):
    # Native GDScript and Python asset tests both emit checks: N/N.
    matches=re.findall(r"checks:\s*(\d+)\s*/\s*(\d+)",raw,re.I)
    return bool(matches) and tuple(map(int,matches[-1]))==(expected,expected) and not re.search(r"(?m)^FAIL",raw)

def graphical(godot,lab,spec,logs):
    result={"state":"FAIL","captures":{}}
    for kind,res in spec["captures"].items():
        step,raw=run_logged([godot,"--path",lab,"--resolution",res,"--audio-driver","Dummy","--","--capture="+kind],logs/f"capture_{kind}.log",120)
        image=lab/"evidence"/(kind+".png")
        step["pass"]=step["exit"]==0 and image.is_file() and image.stat().st_size>0
        result["captures"][kind]=step
    step,raw=run_logged([sys.executable,lab/"tests/capture_test.py"],logs/"pixel_test.log",60)
    step["pass"]=step["exit"]==0 and all(x["pass"] for x in result["captures"].values())
    result["pixel_test"]=step
    result["state"]="PASS" if step["pass"] else "FAIL"
    return result

def profile(godot,lab,logs):
    out={"state":"FAIL","runs":[]}
    import statistics
    for rep in range(1,4):
        for mode in ("standard","economy","shadow_off"):
            dest=lab/"evidence"/f"profile_{mode}.json"
            if dest.exists(): dest.unlink()
            step,raw=run_logged([godot,"--path",lab,"--resolution","1280x720","--audio-driver","Dummy","--disable-vsync","--max-fps","0","--","--profile="+mode],logs/f"profile_{mode}_{rep}.log",240)
            step.update({"mode":mode,"run":rep,"pass":False})
            if step["exit"]==0 and dest.is_file():
                try:
                    d=json.loads(dest.read_text())
                    metrics=[float(d[x]) for x in ("p50_ms","p95_ms","p99_ms","max_ms")]
                    if d["samples"]!=300 or any(not (0<=x<1e6) for x in metrics) or metrics!=sorted(metrics):
                        raise ValueError("invalid profile sample or metric ordering")
                    step["metrics"]=d
                    step["pass"]=True
                    shutil.copyfile(dest,logs/f"profile_{mode}_{rep}.json")
                except (ValueError,KeyError,TypeError) as e:
                    step["error"]=str(e)
            out["runs"].append(step)
    if all(r["pass"] for r in out["runs"]):
        adapters={(r["metrics"]["renderer"],r["metrics"]["viewport"]) for r in out["runs"]}
        if len(adapters)!=1:
            out["reason"]="Inconsistent renderer/viewport across runs"
            return out
        out["median_of_runs_ms"]={mode:{metric:statistics.median(r["metrics"][metric] for r in out["runs"] if r["mode"]==mode) for metric in ("p50_ms","p95_ms","p99_ms","max_ms")} for mode in ("standard","economy","shadow_off")}
        out["state"]="MEASURED_NOT_CERTIFIED"
    return out

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot",default="godot",help="Path to Godot 4.7.2 executable")
    parser.add_argument("--output",type=Path,default=ROOT/("art07_run_"+datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")))
    parser.add_argument("--graphics",action="store_true",help="Run actual graphical captures and pixel tests")
    parser.add_argument("--profile",action="store_true",help="Run repeat target-device frame interval measurements (implies --graphics)")
    args=parser.parse_args()
    out=args.output.resolve()
    out.mkdir(parents=True,exist_ok=False)
    logs=out/"logs";logs.mkdir()
    extracted=out/"projects";extracted.mkdir()
    result={"stage":"ART07","native_state":"FAIL","human_acceptance":"OPEN","production_integration":"BLOCKED: private incumbent unavailable","graphics_requested":args.graphics or args.profile,"labs":{}}
    engine=args.godot
    if os.path.sep in engine: engine=str(Path(engine).resolve())
    code=1
    try:
        v,raw=run_logged([engine,"--version"],logs/"engine.log",30)
        result["engine"]=raw.strip()
        if v["exit"]!=0 or not raw.strip().startswith("4.7.2.stable.official.ed1daf0bf"):
            fail("Use the source-qualified standard Godot 4.7.2 (ed1daf0bf)")
        passed=0; expected=0
        for name,spec in LABS.items():
            l={};result["labs"][name]=l
            lab,n=clean_extract(spec,extracted)
            l["pinned_archive_sha256"]=spec["sha256"]
            l["manifest_members_verified"]=n
            folder=logs/name;folder.mkdir()
            s,raw=run_logged([engine,"--headless","--path",lab,"--editor","--import"],folder/"import.log")
            s["pass"]=s["exit"]==0 and not re.search(r"(?m)^(SCRIPT ERROR|ERROR):",raw)
            l["import"]=s
            if not s["pass"]: fail(f"{name} import failed")
            l["native_tests"]={}
            for file,count in spec["tests"]:
                s,raw=run_logged([engine,"--headless","--path",lab,"--script","res://tests/"+file],folder/(Path(file).stem+".log"),90)
                s["pass"]=s["exit"]==0 and validate_assertions(raw,count)
                s["expected_assertions"]=count;l["native_tests"][file]=s
                expected+=count;passed+=count if s["pass"] else 0
            s,raw=run_logged([sys.executable,lab/"tests/asset_test.py"],folder/"asset_test.log",90)
            s["pass"]=s["exit"]==0 and validate_assertions(raw,spec["assets"])
            l["asset_test"]=s;expected+=spec["assets"];passed+=spec["assets"] if s["pass"] else 0
            s,raw=run_logged([engine,"--headless","--path",lab,"--quit-after","5"],folder/"smoke.log",60)
            s["pass"]=s["exit"]==0 and not re.search(r"(?m)^(SCRIPT ERROR|ERROR):",raw)
            l["smoke"]=s
            l["native_state"]="PASS" if all(t["pass"] for t in l["native_tests"].values()) and l["asset_test"]["pass"] and s["pass"] else "FAIL"
            l["graphics"]={"state":"OPEN"}
            l["profile"]={"state":"OPEN"}
        result["native_checks"]={"passed":passed,"expected":expected}
        result["native_state"]="PASS" if passed==expected==436 and all(l["native_state"]=="PASS" for l in result["labs"].values()) else "FAIL"
        if result["native_state"]!="PASS": fail("Native gate failed")
        if args.graphics or args.profile:
            if not (os.getenv("DISPLAY") or os.getenv("WAYLAND_DISPLAY")) and sys.platform.startswith("linux"):
                result["graphics_blocker"]="No DISPLAY or WAYLAND_DISPLAY"
                fail("Graphical gate blocked: no graphical display")
            for name,spec in LABS.items():
                lab=extracted/spec["project"];folder=logs/name
                result["labs"][name]["graphics"]=graphical(engine,lab,spec,folder)
            if args.profile:
                result["labs"]["lighting"]["profile"]=profile(engine,extracted/LABS["lighting"]["project"],logs/"lighting")
            if any(l["graphics"]["state"]!="PASS" for l in result["labs"].values()): fail("Graphical gate failed; inspect logs")
            if args.profile and result["labs"]["lighting"]["profile"]["state"]!="MEASURED_NOT_CERTIFIED": fail("Profile incomplete; inspect logs")
        code=0
    except Exception as e:
        result["error"]=str(e)
        print(f"BLOCKED/FAIL: {e}",file=sys.stderr)
    finally:
        # Source/input archives must not have been mutated.
        result["input_archives_preserved"]=all((ROOT/s["filename"]).is_file() and sha(ROOT/s["filename"])==s["sha256"] for s in LABS.values())
        if not result["input_archives_preserved"]: code=1
        (out/"result.json").write_text(json.dumps(result,indent=2)+"\n",encoding="utf-8")
        print(json.dumps({k:result.get(k) for k in ("native_state","native_checks","human_acceptance","graphics_blocker","input_archives_preserved","error")},indent=2))
        print(f"Evidence: {out/'result.json'}")
    return code

if __name__=="__main__": sys.exit(main())
