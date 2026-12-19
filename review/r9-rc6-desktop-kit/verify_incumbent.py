#!/usr/bin/env python3
import hashlib,json,stat,sys,zipfile
from pathlib import Path
SHA="c6b78819f9e4a8432bff7cf39f3ed6112b57aa3b3d7364ee35660c66f12e5de5"
def verify(archive,out=None):
    assert hashlib.sha256(archive.read_bytes()).hexdigest()==SHA,"RC5 archive SHA mismatch"
    with zipfile.ZipFile(archive) as z:
        assert z.testzip() is None,"CRC mismatch"
        manifest=json.loads(z.read("MANIFEST.json"))
        names=z.namelist()
        assert len(names)==100 and len(set(names))==len(names)
        assert set(names)=={"MANIFEST.json"} | {x["path"] for x in manifest["files"]}
        for x in manifest["files"]:
            info=z.getinfo(x["path"]);p=Path(info.filename)
            assert not p.is_absolute() and ".." not in p.parts and not stat.S_ISLNK(info.external_attr>>16)
            b=z.read(info);assert len(b)==x["bytes"] and hashlib.sha256(b).hexdigest()==x["sha256"],p
        if out is not None:
            out.mkdir(parents=True,exist_ok=False);z.extractall(out)
    print("RC5: 100 exact ZIP members; 99 manifest hashes; CRC; SHA-256 verified")
if __name__=="__main__":
    verify(Path(sys.argv[1]),Path(sys.argv[2]) if len(sys.argv)>2 else None)
