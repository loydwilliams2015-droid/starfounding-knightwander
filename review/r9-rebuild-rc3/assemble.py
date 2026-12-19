#!/usr/bin/env python3
"""Assemble the reconstructed expedition from the exact supplied repository ZIP or nested S33 archive."""
from pathlib import Path
import argparse,hashlib,json,shutil,stat,zipfile,io
SHA="5656c44acf792a88b5d78a14aa148a869a1b5434bc81d709a517f20c44fec283"
REPO_SHA="03ceb5d00369fe4d6c2bd67bf8ac2d4d9024f0d4350b7599e064b62b62f11d3b"
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def get_s33(src):
    data=src.read_bytes()
    checksum=hashlib.sha256(data).hexdigest()
    if checksum==REPO_SHA:
        with zipfile.ZipFile(io.BytesIO(data)) as repo:
            if repo.testzip() is not None:raise ValueError("Repository ZIP CRC failure")
            data=repo.read("starfounding-knightwander-main/qa/scale-art/archive/SK_SCALE_0_3_S33_patch.zip")
    if hashlib.sha256(data).hexdigest()!=SHA:raise ValueError("Unrecognized source archive")
    return io.BytesIO(data)
def assemble(src,out):
    src=src.resolve();out=out.resolve()
    data=get_s33(src)
    if out.exists():raise FileExistsError("Output must be a new directory")
    with zipfile.ZipFile(data) as z:
        if len(z.infolist())!=172 or z.testzip() is not None:raise ValueError("S33 ZIP count or CRC mismatch")
        names=set()
        for i in z.infolist():
            n=Path(i.filename)
            if n.is_absolute() or ".." in n.parts or "\\" in i.filename or stat.S_ISLNK(i.external_attr>>16) or i.filename in names or n.parts[0] in ("rc0","rc1","rebuild","rc3"):
                raise ValueError("Unexpected unsafe archive entry")
            names.add(i.filename)
        out.mkdir(parents=True)
        z.extractall(out)
    manifest=json.loads((out/"S33_FILE_MANIFEST.json").read_text())
    if len(manifest["files"])!=168:raise ValueError("S33 manifest count mismatch")
    for x in manifest["files"]:
        q=out/x["path"]
        if q.stat().st_size!=x["bytes"] or digest(q)!=x["sha256"]:raise ValueError("S33 member mismatch: "+x["path"])
    shutil.copytree(Path(__file__).resolve().parent/"rc0",out/"rc0")
    shutil.copytree(Path(__file__).resolve().parent/"rc1",out/"rc1")
    shutil.copytree(Path(__file__).resolve().parent/"rebuild",out/"rebuild")
    shutil.copytree(Path(__file__).resolve().parent/"rc3",out/"rc3")
    return out
def verify(src,out):
    with zipfile.ZipFile(get_s33(src)) as z:
        for i in z.infolist():
            if i.is_dir():continue
            if not (out/i.filename).is_file() or (out/i.filename).read_bytes()!=z.read(i):
                raise ValueError("Source member changed: "+i.filename)
    here=Path(__file__).resolve().parent
    for name in ("rc0","rc1","rebuild","rc3"):
        for p in (here/name).rglob("*"):
            if p.is_file() and not p.name.endswith((".uid",".import")):
                rel=p.relative_to(here)
                if not (out/rel).is_file() or (out/rel).read_bytes()!=p.read_bytes():
                    raise ValueError("Overlay member changed: "+str(rel))
    return 172
if __name__=="__main__":
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("s33_zip",type=Path);p.add_argument("output",type=Path);p.add_argument("--verify",action="store_true");a=p.parse_args()
    if a.verify:print("Original S33 members unchanged:",verify(a.s33_zip,a.output))
    else:print("Isolated route assembled:",assemble(a.s33_zip,a.output))
