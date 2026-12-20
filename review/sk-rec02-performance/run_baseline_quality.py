#!/usr/bin/env python3
"""Benchmark the exact supplied R7 baseline using its own ordinary-input profile.
No source edits, no extraction outside a disposable directory, no personal saves.
Headless loop timing is NOT GPU or on-screen FPS.
"""
import argparse,hashlib,json,os,pathlib,re,stat,statistics,subprocess,tempfile,zipfile
SHA="891e74838de075432f22d0a05ad5a46ef92de29a44de59fefe0d416681414559"
ERRORS=re.compile(r"(?m)^\s*(?:SCRIPT ERROR:|ERROR:|Parse Error:|FAIL:)")
def sha(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def env_for(p):
    e=os.environ.copy()
    for k,n in [('HOME','home'),('XDG_DATA_HOME','data'),('XDG_CONFIG_HOME','config'),('XDG_CACHE_HOME','cache'),('XDG_STATE_HOME','state')]:
        d=p/n;d.mkdir(parents=True,exist_ok=True);e[k]=str(d)
    e['GODOT_SILENCE_ROOT_WARNING']='1'
    return e
def execute(cmd,env,log):
    with log.open("w") as f:
        p=subprocess.run(cmd,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=180)
    if p.returncode or ERRORS.search(log.read_text(errors="replace")):raise RuntimeError(f"Engine failure: {log}")
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("--archive",type=pathlib.Path,required=True);p.add_argument("--godot",type=pathlib.Path,required=True);p.add_argument("--output",type=pathlib.Path,required=True);a=p.parse_args()
    if sha(a.archive)!=SHA:raise SystemExit("Refusing nonmatching baseline archive")
    g=str(a.godot.resolve())
    if not subprocess.check_output([g,"--version"],text=True).startswith("4.7.2.stable."):raise SystemExit("Requires matching Godot 4.7.2 stable")
    out=a.output.resolve();out.mkdir(parents=True,exist_ok=False)
    results=[];expected_ids=None
    with tempfile.TemporaryDirectory(prefix="sk-rec02-") as t:
        tmp=pathlib.Path(t)
        with zipfile.ZipFile(a.archive) as z:
            for m in z.infolist():
                n=pathlib.PurePosixPath(m.filename)
                if n.is_absolute() or ".." in n.parts or stat.S_ISLNK(m.external_attr>>16):raise ValueError("Unsafe archive path")
            if z.testzip() is not None:raise ValueError("CRC error")
            z.extractall(tmp/"source")
        roots=list((tmp/"source").rglob("project.godot"))
        if len(roots)!=1:raise ValueError("Expected one project")
        root=roots[0].parent
        execute([g,"--headless","--editor","--path",str(root),"--import"],env_for(tmp/"import"),out/"import.log")
        for i,q in enumerate([2,0,1,1,0,2],1):
            label=f"{i}_q{q}";d=out/label;d.mkdir();shots=d/"shots";shots.mkdir()
            e=env_for(tmp/label);e.update(SK_R7_DATA=e["XDG_DATA_HOME"],SK_R7_SHOTS=str(shots),SK_R7_TICKS="6000",SK_PROFILE_QUALITY=str(q),SK_COSMIC_STAR_PILOT="0")
            execute([g,"--headless","--path",str(root),"--fixed-fps","60","--script","res://tests/r7_m04a_profile_player.gd"],e,d/"engine.log")
            r=json.loads((shots/"report.json").read_text());profile=r["profile"];rows=profile["rows"]
            saves=list(pathlib.Path(e["XDG_DATA_HOME"]).rglob("starfall_m07_autosave.json"))
            save=json.loads(saves[0].read_text()) if len(saves)==1 else {}
            ids=sorted(r["collected_ids"])
            if expected_ids is None:expected_ids=ids
            checks={"ticks":r["ticks"]==6000 and [x[0] for x in rows]==list(range(60,6000)),"quality":profile["quality"]==q,"all_stars":r["final_stars"]==r["saved_count"]==42 and len(set(ids))==42 and ids==expected_ids,
            "score":r["score"]==779,"checkpoint":r["checkpoint"]==3 and r["saved_relic"],"reference_ticks":r["first_full_tick"]==4563 and r["first_saved_tick"]==5299,"no_resets":r["large_displacements"]==0,
            "actual_disk_save":sorted(save.get("collected",[]))==ids and save.get("checkpoint_index")==3 and save.get("checkpoint_score")==779 and save.get("relic_discovered")==True}
            times=sorted(x[1]/1000 for x in rows)
            result=dict(label=label,quality=q,checks=checks,stars=r["final_stars"],saved=r["saved_count"],score=r["score"],collection_tick=r["first_full_tick"],save_tick=r["first_saved_tick"],resets=r["large_displacements"],fire_requests=r["fire_requests"],crouch_ticks=r["crouch_ticks"],loop_s=profile["elapsed_us"]/1e6,tick_p50_ms=statistics.median(times),tick_p95_ms=times[int(.95*(len(times)-1))],node_peak=max(x[6] for x in rows),static_bytes_peak=max(x[5] for x in rows),status="PASS" if all(checks.values()) else "FAIL")
            results.append(result);(d/"autosave_evidence.json").write_text(json.dumps(save,indent=2)+"\n")
            (out/"summary.json").write_text(json.dumps({"archive_sha256":SHA,"scope":"headless fixed-tick observer + simulation; no GPU certification","trials":results,"complete":len(results)==6,"all_pass":len(results)==6 and all(t["status"]=="PASS" for t in results)},indent=2)+"\n")
            print(result,flush=True)
    return 0 if all(r["status"]=="PASS" for r in results) else 1
if __name__=="__main__":raise SystemExit(main())
