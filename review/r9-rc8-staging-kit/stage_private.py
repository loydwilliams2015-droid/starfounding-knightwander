#!/usr/bin/env python3
"""Construct an isolated source-derived runtime; no production approval or export."""
from pathlib import Path
import argparse,hashlib,json,re,shutil,stat,subprocess,sys,tempfile,zipfile
HERE=Path(__file__).resolve().parent
RC7_SHA="4cdb27a1ebfe96f3253fe3a7cac6b3dbfc2234c96a75b0cd6aad2a65a87ff25a"
S33_SHA="5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283"
MAP={
"assets/knight_standing.png":"rc7/assets/standing.png",
"assets/knight_crouching.png":"rc7/assets/crouching.png",
"assets/knight_transition_settle_s21_trial.png":"rc7/assets/settling.png",
"assets/knight_transition_settle_s22_trial.png":"rc7/assets/settling.png",
"assets/knight_transition_compress_s20_narrow.png":"rc7/assets/compression.png",
"assets/knight_transition_compress_s22_trial.png":"rc7/assets/compression.png"}
PATCH={"scripts/sk_pose_visual.gd":2,"scripts/sk_s22_profile.gd":6}
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def require(ok,msg):
    if not ok:raise ValueError(msg)
def unpack(archive,path):
    require(digest(archive)==RC7_SHA,"RC7 exact archive required")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();require(len(names)==125 and len(set(names))==len(names) and z.testzip() is None,"RC7 member count/CRC mismatch")
        manifest=json.loads(z.read("MANIFEST.json"))
        require(set(names)=={"MANIFEST.json"}|{x["path"] for x in manifest["files"]},"manifest membership")
        for x in manifest["files"]:
            p=Path(x["path"]);i=z.getinfo(x["path"]);b=z.read(i)
            require(not p.is_absolute() and ".." not in p.parts and not stat.S_ISLNK(i.external_attr>>16) and len(b)==x["bytes"] and hashlib.sha256(b).hexdigest()==x["sha256"],"invalid member "+str(p))
        z.extractall(path)
def stage(src,out,archive):
    require(digest(src)==S33_SHA,"S33 exact archive required")
    require(not out.exists(),"output must be new")
    cfg=json.loads((HERE/"runtime_allowlist.json").read_text())
    wanted=cfg["runtime_files"]
    require(len(wanted)==41 and len(set(wanted))==41 and set(cfg["excluded_reference_media"])==set(MAP),"allowlist mismatch")
    with tempfile.TemporaryDirectory(prefix="sk-rc8-") as t:
        tmp=Path(t);arc=tmp/"rc7";unpack(archive,arc)
        base=tmp/"base";subprocess.run([sys.executable,str(arc/"assemble.py"),str(src),str(base)],check=True)
        # The original source is assembled and verified separately before deriving output.
        subprocess.run([sys.executable,str(arc/"assemble.py"),str(src),str(base),"--verify"],check=True)
        out.mkdir(parents=True)
        audit=[]
        for rel in wanted:
            p=Path(rel);require(not p.is_absolute() and ".." not in p.parts and p.parts[0] in ("rc3","rc4","rc5","rc7","rebuild","scenes","scripts"),"invalid runtime path")
            orig=base/p;dest=out/p;dest.parent.mkdir(parents=True,exist_ok=True)
            if rel in PATCH:
                s=orig.read_text();count=0
                for old,new in MAP.items():
                    count+=s.count("res://"+old)
                    s=s.replace("res://"+old,"res://"+new)
                require(count==PATCH[rel],"unexpected preload binding count")
                dest.write_text(s)
            else:shutil.copyfile(orig,dest)
            audit.append(dict(path=rel,source_sha256=digest(orig),staged_sha256=digest(dest),change="texture path only" if rel in PATCH else "exact"))
        # Private project name redirects save user:// namespace; no source project settings modified.
        p=out/"project.godot";s=(base/"project.godot").read_text()
        s=re.sub(r'(?m)^config/name=.*$', 'config/name="Starfounding Knightwander RC8 Private Staging"',s,count=1)
        s=re.sub(r'(?m)^run/main_scene=.*$', 'run/main_scene="res://rc5/expedition.tscn"',s,count=1)
        p.write_text(s)
        # Export preset only selects the minimal private stage. Native executable template may be absent.
        shutil.copyfile(HERE/"export_presets.cfg",out/"export_presets.cfg")
        # Ensure no reference media bytes/path in stage. Not a legal rights claim.
        with zipfile.ZipFile(src) as z:
            reference_hashes={hashlib.sha256(z.read(n)).hexdigest() for n in z.namelist() if n.startswith("assets/") and Path(n).suffix.lower()==".png"}
        media=[p for p in out.rglob("*") if p.is_file() and p.suffix.lower() in (".png",".svg",".wav",".ogg")]
        require(not {digest(p) for p in media}&reference_hashes,"reference sprite bytes detected")
        for p in out.rglob("*"):
            if p.is_file() and p.suffix in (".gd",".tscn",".tres"):
                for rel in re.findall(r'res://([^"\s]+)',p.read_text()):
                    require((out/rel).is_file(),"unresolved literal dependency "+rel+" from "+str(p))
        runtime_manifest={"kind":"private staging experiment; no public authorization","runtime_files":audit,"legacy_reference_paths":0,"legacy_reference_png_hash_matches":0,"legacy_reference_pngs_checked":len(reference_hashes),"media_count":len(media),"project_sha256":digest(out/"project.godot"),"preset_sha256":digest(out/"export_presets.cfg"),"source_archive_sha256":S33_SHA,"overlay_archive_sha256":RC7_SHA}
        (out/"RC8_STAGE_MANIFEST.json").write_text(json.dumps(runtime_manifest,indent=2)+"\n")
        print(f'RC8 STAGE: {len(audit)} runtime files; {len(audit)-len(PATCH)} byte exact; {len(PATCH)} texture path only; {len(media)} media; reference PNG matches 0/{len(reference_hashes)}')
if __name__=="__main__":
    a=argparse.ArgumentParser(description=__doc__);a.add_argument("s33_zip",type=Path);a.add_argument("output",type=Path);a.add_argument("--rc7",type=Path,default=HERE/"SK_R9_RC7_pose_candidate.zip");args=a.parse_args()
    stage(args.s33_zip.resolve(),args.output.resolve(),args.rc7.resolve())
