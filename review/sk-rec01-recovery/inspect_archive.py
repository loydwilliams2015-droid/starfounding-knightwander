#!/usr/bin/env python3
"""Read-only recovery intake; no extraction/import/execution. Python stdlib only."""
import argparse, collections, hashlib, json, pathlib, struct, zipfile
ANCHOR="23aaeb3546c6d286085ffe22ad035f060de3335b8d00b79f40c77a8f24c0d6ed"
S33="5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283"
def inspect(path):
    with path.open("rb") as f: digest=hashlib.file_digest(f,"sha256").hexdigest()
    report={"filename":path.name,"size":path.stat().st_size,"sha256":digest,
            "identity":"STAR07A_EXACT" if digest==ANCHOR else "S33_QA_ONLY" if digest==S33 else "UNVERIFIED_ARCHIVE"}
    with zipfile.ZipFile(path) as z:
        members=z.infolist()
        report["entries"]=len(members)
        report["uncompressed_bytes"]=sum(i.file_size for i in members)
        names=[i.filename for i in members]
        report["duplicate_names"]=[n for n,c in collections.Counter(names).items() if c>1]
        report["unsafe_names"]=[n for n in names if pathlib.PurePosixPath(n.replace("\\","/")).is_absolute() or ".." in pathlib.PurePosixPath(n.replace("\\","/")).parts or ":" in n]
        report["crc_bad_member"]=z.testzip() if report["uncompressed_bytes"]<=512*1024*1024 else "SKIPPED_SIZE_LIMIT"
        report["projects"]=[n for n in names if n.endswith("project.godot")]
        report["possible_village_parallax"]=[n for n in names if any(w in n.lower() for w in ("village","parallax","background")) and not n.endswith("/")]
        report["possible_mechanics"]=[n for n in names if n.endswith((".gd",".tscn")) and any(w in n.lower() for w in ("player","knight","enemy","fireball","crouch","platform","chain","joint","spawn","world"))]
        report["png_dimensions"]=[]
        for i in members:
            if not i.filename.lower().endswith(".png"):continue
            with z.open(i) as f: header=f.read(24)
            if len(header)==24 and header[:8]==b"\x89PNG\r\n\x1a\n" and header[12:16]==b"IHDR":
                w,h=struct.unpack(">II",header[16:24]);report["png_dimensions"].append({"path":i.filename,"width":w,"height":h})
        report["32x64_exact_candidates"]=[x["path"] for x in report["png_dimensions"] if (x["width"],x["height"])==(32,64)]
    report["scope"]="Inventory only. Dimensions/names do not identify approved artwork or certify a playable build."
    return report
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("archive",type=pathlib.Path);a=p.parse_args()
    print(json.dumps(inspect(a.archive),indent=2))
