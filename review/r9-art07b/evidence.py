#!/usr/bin/env python3
"""Prepare or independently verify ART07 evidence returns. Never executes archive-supplied code."""
import argparse,csv,hashlib,io,json,math,os,re,stat,statistics,subprocess,sys,tempfile,zipfile
from datetime import datetime,timezone
from pathlib import Path

SCHEMA="SK-R9-ART07B-evidence-v1"
ENGINE="4.7.2.stable.official.ed1daf0bf"
RUNNER_SHA="5658e481a7d9ce64fbe106a7c3bcce4a3c76a03291274c53ab2529258fef78fa"
LABS={
 "reels":{"project":"SK_R9_ART056_reel_lab","sha":"64995392330b53e1ee360e757447b779205527be794299654f5e1c9c972821f8","members":52,"tests":{"feedback_test":46,"reel_test":176,"asset_test":24},"captures":{"settled":(1280,720),"carry":(1280,720),"correction":(1280,720),"reduced":(1280,720),"classic":(960,720),"ultrawide":(1680,720)}},
 "lighting":{"project":"SK_R9_ART0634_shadow_region_lab","sha":"ea120a147eeaa251de266f6961d60668a082b9ed434fa6a1e6b0d1dbef93bf9f","members":51,"tests":{"light_test":39,"shadow_region_test":128,"asset_test":23},"captures":{k:(1280,720) for k in ("west","shadow_off","economy","midpoint","east","reduced","pier_shifted")}}
}
MODES=("standard","economy","shadow_off")
METRICS=("p50_ms","p95_ms","p99_ms","max_ms")
LOCKED={"ART07-G01":"BLOCKED","ART07-G03":"BLOCKED","ART07-G11":"DEFERRED","ART07-G12":"BLOCKED"}
MAX_FILE=16*1024*1024
MAX_TOTAL=96*1024*1024
MAX_MANIFEST=256*1024
TOTAL_NATIVE=sum(sum(s["tests"].values()) for s in LABS.values())

def digest(data):return hashlib.sha256(data).hexdigest()
def file_sha(p):return digest(p.read_bytes())
def now():return datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
def require(ok,message):
    if not ok:raise ValueError(message)
def json_bytes(obj):return (json.dumps(obj,indent=2,sort_keys=True,allow_nan=False)+"\n").encode()
def parse_json(raw):
    def pairs(items):
        out={}
        for k,v in items:
            if k in out:raise ValueError("Duplicate JSON key: "+k)
            out[k]=v
        return out
    def bad(value):raise ValueError("Non-finite JSON value: "+value)
    return json.loads(raw,object_pairs_hook=pairs,parse_constant=bad)

def allowed_paths():
    paths={"result.json","review.csv","logs/engine.log"}
    for name,s in LABS.items():
        lp=f"logs/{name}/"
        paths.update(lp+x+".log" for x in ("import","smoke","pixel_test",*s["tests"]))
        for k in s["captures"]:
            paths.add(lp+f"capture_{k}.log")
            paths.add(f"captures/{name}/{k}.png")
    for r in range(1,4):
        for mode in MODES:
            paths.add(f"logs/lighting/profile_{mode}_{r}.log")
            paths.add(f"profiles/{mode}_{r}.json")
    return paths

def source_map(run,review_csv=None):
    paths={"result.json":run/"result.json","logs/engine.log":run/"logs/engine.log"}
    if review_csv is not None:paths["review.csv"]=review_csv
    for name,s in LABS.items():
        lp=run/"logs"/name
        for x in ("import","smoke","pixel_test",*s["tests"]):paths[f"logs/{name}/{x}.log"]=lp/(x+".log")
        for k in s["captures"]:
            paths[f"logs/{name}/capture_{k}.log"]=lp/f"capture_{k}.log"
            paths[f"captures/{name}/{k}.png"]=run/"projects"/s["project"]/"evidence"/(k+".png")
    for r in range(1,4):
        for mode in MODES:
            paths[f"logs/lighting/profile_{mode}_{r}.log"]=run/"logs/lighting"/f"profile_{mode}_{r}.log"
            paths[f"profiles/{mode}_{r}.json"]=run/"logs/lighting"/f"profile_{mode}_{r}.json"
    return paths

def pack(run,out,review_csv=None):
    run=run.resolve()
    require((run/"result.json").is_file(),"No result.json in selected run")
    if review_csv is not None:require(review_csv.is_file(),"Review CSV not found")
    blobs={};total=0
    for name,p in source_map(run,review_csv).items():
        if not p.exists():continue
        require(p.is_file() and not p.is_symlink(),"Not a plain evidence file: "+name)
        require(name=="review.csv" or p.resolve().is_relative_to(run),"Evidence source escaped run directory")
        size=p.stat().st_size
        require(size<=MAX_FILE,"Evidence file exceeds limit: "+name)
        data=p.read_bytes();total+=len(data)
        require(total<=MAX_TOTAL,"Evidence exceeds aggregate size limit")
        blobs[name]=data
    parse_json(blobs["result.json"])
    manifest={"schema":SCHEMA,"created_utc":now(),"inputs":{n:s["sha"] for n,s in LABS.items()},"files":{n:{"bytes":len(b),"sha256":digest(b)} for n,b in sorted(blobs.items())}}
    out.parent.mkdir(parents=True,exist_ok=True)
    with zipfile.ZipFile(out,"x",zipfile.ZIP_DEFLATED,compresslevel=6) as z:
        for n,b in sorted(blobs.items()):z.writestr(n,b)
        z.writestr("manifest.json",json_bytes(manifest))
    read_bundle(out)
    return {"bytes":out.stat().st_size,"sha256":file_sha(out),"files":len(blobs)}

def read_bundle(path):
    require(path.stat().st_size<=MAX_TOTAL+MAX_MANIFEST,"ZIP exceeds size cap")
    with zipfile.ZipFile(path) as z:
        entries=z.infolist();names=[i.filename for i in entries]
        require(len(names)==len(set(names)),"Duplicate ZIP member")
        require("manifest.json" in names and "result.json" in names,"Missing manifest/result")
        require(set(names)<=allowed_paths()|{"manifest.json"},"Unexpected/unsafe evidence member")
        require(all(not i.is_dir() and not stat.S_ISLNK(i.external_attr>>16) and i.file_size<=MAX_FILE for i in entries),"Invalid member or member too large")
        require(sum(i.file_size for i in entries)<=MAX_TOTAL,"Expanded evidence too large")
        require(z.getinfo("manifest.json").file_size<=MAX_MANIFEST,"Manifest too large")
        m=parse_json(z.read("manifest.json"))
        require(m.get("schema")==SCHEMA,"Unsupported schema")
        require(m.get("inputs")=={n:s["sha"] for n,s in LABS.items()},"Wrong pinned input archives")
        files=m.get("files")
        require(isinstance(files,dict) and set(files)==set(names)-{"manifest.json"},"Manifest membership mismatch")
        blobs={}
        for n,record in files.items():
            data=z.read(n)
            require(record=={"bytes":len(data),"sha256":digest(data)},"Evidence digest mismatch: "+n)
            blobs[n]=data
        return m,blobs

def step_ok(step):
    return isinstance(step,dict) and type(step.get("exit")) is int and step["exit"]==0 and step.get("pass") is True
def log_text(blobs,name):return blobs.get(name,b"").decode("utf-8",errors="replace")
def no_error_log(raw):
    return bool(raw.strip()) and not re.search(r"(?mi)^\s*(SCRIPT ERROR|ERROR|FAIL)\b",raw)
def assert_count(raw,n):
    matches=re.findall(r"checks:\s*(\d+)\s*/\s*(\d+)",raw,re.I)
    return no_error_log(raw) and bool(matches) and tuple(map(int,matches[-1]))==(n,n)
def validate_native(result,blobs):
    problems=[];passed=0
    if result.get("engine")!=ENGINE or log_text(blobs,"logs/engine.log").strip()!=ENGINE:problems.append("Engine identity missing/mismatched")
    if result.get("input_archives_preserved") is not True:problems.append("Archive-preservation assertion missing")
    for name,s in LABS.items():
        lab=result.get("labs",{}).get(name,{})
        if lab.get("pinned_archive_sha256")!=s["sha"] or lab.get("manifest_members_verified")!=s["members"]:problems.append(name+": source identity/membership")
        for k in ("import","smoke"):
            if not step_ok(lab.get(k)) or not no_error_log(log_text(blobs,f"logs/{name}/{k}.log")):problems.append(name+": "+k)
        for k,n in s["tests"].items():
            step=lab.get("asset_test") if k=="asset_test" else lab.get("native_tests",{}).get(k+".gd")
            if step_ok(step) and assert_count(log_text(blobs,f"logs/{name}/{k}.log"),n):passed+=n
            else:problems.append(name+": "+k)
    if result.get("native_state")!="PASS" or result.get("native_checks")!={"passed":TOTAL_NATIVE,"expected":TOTAL_NATIVE}:problems.append("Reported aggregate is not a complete native pass")
    return {"state":"PASS" if not problems and passed==TOTAL_NATIVE else "INCOMPLETE_OR_FAIL","assertions_verified_from_logs":passed,"expected":TOTAL_NATIVE,"problems":problems,"limits":"Log consistency, not a rerun of Godot on the submitting device."}

def validate_png(raw,expected):
    from PIL import Image
    with Image.open(io.BytesIO(raw)) as im:
        require(im.format=="PNG" and im.size==expected,"Capture is not a PNG of expected dimensions")
        im.verify()
def pinned_pixel_script(s,suite):
    p=suite/(s["project"]+".zip")
    require(p.is_file() and file_sha(p)==s["sha"],"Pinned laboratory ZIP not available: "+p.name)
    name=s["project"]+"/tests/capture_test.py"
    with zipfile.ZipFile(p) as z:return z.read(name)
def validate_graphics(result,blobs,suite):
    out={}
    for name,s in LABS.items():
        record=result.get("labs",{}).get(name,{}).get("graphics",{})
        missing=[];issues=[];images={}
        for kind,dim in s["captures"].items():
            path=f"captures/{name}/{kind}.png"
            if path not in blobs:missing.append(kind);continue
            try:validate_png(blobs[path],dim);images[kind]=blobs[path]
            except Exception as e:issues.append(kind+": "+str(e))
            if not step_ok(record.get("captures",{}).get(kind)) or not log_text(blobs,f"logs/{name}/capture_{kind}.log").strip():issues.append(kind+": missing successful capture record/log")
        state="OPEN" if missing and not issues and record.get("state")!="PASS" else "FAIL"
        item={"state":state,"captures_present":len(images),"expected":len(s["captures"]),"missing":missing,"problems":issues}
        if not missing and not issues:
            # Execute only the independently pinned fixture's original pixel-test script.
            # No scripts or programs are executed from a returned evidence ZIP.
            try:
                script=pinned_pixel_script(s,suite)
                with tempfile.TemporaryDirectory(prefix="sk_pixel_") as t:
                    folder=Path(t);(folder/"tests").mkdir();(folder/"evidence").mkdir()
                    (folder/"tests/capture_test.py").write_bytes(script)
                    for k,b in images.items():(folder/"evidence"/(k+".png")).write_bytes(b)
                    r=subprocess.run([sys.executable,str(folder/"tests/capture_test.py")],capture_output=True,text=True,timeout=60)
                item["independent_pixel_log"]=r.stdout[-12000:]+r.stderr[-2000:]
                item["state"]="PIXEL_CHECKS_PASS" if r.returncode==0 and record.get("state")=="PASS" and step_ok(record.get("pixel_test")) else "FAIL"
            except Exception as e:item["state"]="BLOCKED";item["problems"].append(str(e))
        elif record.get("state")=="PASS":item["problems"].append("Reported graphical PASS inconsistent with evidence")
        out[name]=item
    return out

def valid_metrics(d,mode):
    if not isinstance(d,dict) or d.get("mode")!=mode or type(d.get("samples")) is not int or d["samples"]!=300:return False
    if any(not isinstance(d.get(k),str) or not d[k].strip() for k in ("renderer","viewport")):return False
    nums=[d.get(k) for k in METRICS]
    return all(type(n) in (int,float) and math.isfinite(n) and 0<n<1e6 for n in nums) and nums==sorted(nums)
def validate_profile(result,blobs):
    record=result.get("labs",{}).get("lighting",{}).get("profile",{})
    raw_runs=record.get("runs",[])
    expected={(mode,r) for mode in MODES for r in range(1,4)}
    seen={};problems=[];missing=[]
    for step in raw_runs:
        if not isinstance(step,dict):problems.append("Malformed run");continue
        key=(step.get("mode"),step.get("run"))
        if key not in expected or key in seen or type(key[1]) is not int:problems.append("Unexpected or duplicate run: "+str(key));continue
        seen[key]=step
    valid={}
    for mode,r in sorted(expected):
        n=f"profiles/{mode}_{r}.json"
        if n not in blobs:missing.append(n);continue
        try:d=parse_json(blobs[n])
        except Exception as e:problems.append(n+": "+str(e));continue
        step=seen.get((mode,r),{})
        if valid_metrics(d,mode) and step_ok(step) and step.get("metrics")==d and log_text(blobs,f"logs/lighting/profile_{mode}_{r}.log").strip():valid[(mode,r)]=d
        else:problems.append(n+": invalid metrics or incompatible run record")
    if record.get("state")=="MEASURED_NOT_CERTIFIED" and len(valid)!=9:problems.append("Reported measured state lacks nine matching records")
    out={"state":"OPEN" if missing and not problems else "FAIL","valid_runs":len(valid),"expected":9,"missing":missing,"problems":problems,"limits":"Summary interval reports only; no raw frame trace or GPU-only timing. Authenticity of the submitting machine is not established by hashes."}
    if len(valid)==9 and not problems:
        adapters={(d["renderer"],d["viewport"]) for d in valid.values()}
        if len(adapters)!=1:out["problems"].append("Inconsistent renderer/viewport");return out
        med={mode:{k:statistics.median(valid[(mode,r)][k] for r in range(1,4)) for k in METRICS} for mode in MODES}
        if record.get("state")!="MEASURED_NOT_CERTIFIED" or record.get("median_of_runs_ms")!=med:out["problems"].append("Recorded medians/state mismatch");return out
        out.update({"state":"SUMMARY_MEASURED_NOT_CERTIFIED","renderer":next(iter(adapters))[0],"viewport":next(iter(adapters))[1],"median_of_runs_ms":med,"p95_fraction_of_nominal_120hz_frame_budget":{m:round(med[m]["p95_ms"]/(1000/120),3) for m in MODES}})
    return out

def human_review(blobs):
    expected={f"ART07-G{i:02d}" for i in range(1,13)}
    if "review.csv" not in blobs:return {"state":"OPEN","reason":"No human review CSV supplied"}
    try:
        rows=list(csv.DictReader(io.StringIO(blobs["review.csv"].decode("utf-8-sig"))))
        ids=[r.get("gate") for r in rows]
        require(len(ids)==12 and set(ids)==expected,"Wrong/duplicate review gate IDs")
        decisions={};notes={}
        for r in rows:
            gate=r["gate"];status=r.get("status","").strip().upper()
            require(status in {"OPEN","BLOCKED","DEFERRED","PASS","REVISE","REJECT"},"Invalid status: "+gate)
            if gate in LOCKED:require(status==LOCKED[gate],"Private-incumbent/deferred gate cannot be closed by fixture review: "+gate)
            note=r.get("reviewer notes","").strip()
            if status in {"PASS","REVISE","REJECT"}:require(bool(note),"Disposition lacks reviewer note: "+gate)
            decisions[gate]=status;notes[gate]=note
        return {"state":"HUMAN_DECLARATIONS_ONLY","decisions":decisions,"reviewer_notes":notes,"limits":"Self-reported; not independent playtest verification. Never promotes production."}
    except Exception as e:return {"state":"INVALID","reason":str(e)}

def verify(path,suite):
    manifest,blobs=read_bundle(path)
    result=parse_json(blobs["result.json"])
    require(result.get("stage")=="ART07","Wrong review stage")
    return {"schema":SCHEMA,"bundle_sha256":file_sha(path),"integrity":"PASS","native":validate_native(result,blobs),"graphical":validate_graphics(result,blobs,suite),"profile":validate_profile(result,blobs),"human":human_review(blobs),"production_integration":"BLOCKED: private STAR07A unavailable","source_sprite_architecture":"DEFERRED","reported_blocker":result.get("graphics_blocker"),"evidence_limit":"Internal consistency, not attestation of provenance or artistic acceptance."}

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    sub=ap.add_subparsers(dest="command",required=True)
    p=sub.add_parser("collect",help="Run original pinned review.py then pack return evidence")
    p.add_argument("--suite",type=Path,required=True);p.add_argument("--godot",default="godot");p.add_argument("--output",type=Path,required=True);p.add_argument("--native-only",action="store_true");p.add_argument("--graphics-only",action="store_true")
    p=sub.add_parser("pack",help="Pack existing run; optionally include completed human CSV")
    p.add_argument("run",type=Path);p.add_argument("out",type=Path);p.add_argument("--review-csv",type=Path)
    p=sub.add_parser("verify",help="Verify restricted bundle and independently recalculate checks")
    p.add_argument("bundle",type=Path);p.add_argument("--suite",type=Path,required=True);p.add_argument("--report",type=Path);p.add_argument("--require-complete",action="store_true")
    a=ap.parse_args()
    try:
        if a.command=="collect":
            require(not(a.native_only and a.graphics_only),"Choose one capture mode")
            suite=a.suite.resolve();out=a.output.resolve();out.mkdir(parents=True,exist_ok=False)
            runner=suite/"review.py"
            require(runner.is_file() and file_sha(runner)==RUNNER_SHA,"Original ART07 review.py hash mismatch")
            for s in LABS.values():require(file_sha(suite/(s["project"]+".zip"))==s["sha"],"Original lab hash mismatch")
            run=out/"run"
            cmd=[sys.executable,str(runner),"--godot",a.godot,"--output",str(run)]
            cmd+=[] if a.native_only else (["--graphics"] if a.graphics_only else ["--profile"])
            rc=subprocess.run(cmd).returncode
            target=out/"SK_R9_ART07B_return_evidence.zip"
            print(json.dumps(pack(run,target,suite/"ART07_REVIEW.csv"),indent=2))
            print("Return ZIP:",target)
            return rc
        if a.command=="pack":
            print(json.dumps(pack(a.run,a.out,a.review_csv),indent=2));return 0
        report=verify(a.bundle,a.suite.resolve())
        raw=json_bytes(report)
        if a.report:
            with a.report.open("xb") as f:f.write(raw)
        print(raw.decode())
        bad=report["native"]["state"]!="PASS" or any(x["state"] in {"FAIL","BLOCKED"} for x in report["graphical"].values()) or report["profile"]["state"]=="FAIL" or report["human"]["state"]=="INVALID"
        complete=all(x["state"]=="PIXEL_CHECKS_PASS" for x in report["graphical"].values()) and report["profile"]["state"]=="SUMMARY_MEASURED_NOT_CERTIFIED"
        return 2 if bad or (a.require_complete and not complete) else 0
    except Exception as e:print("Evidence error:",e,file=sys.stderr);return 1
if __name__=="__main__":sys.exit(main())
