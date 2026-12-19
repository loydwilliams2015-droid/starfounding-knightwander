#!/usr/bin/env python3
"""Synthetic structural fixtures only. No genuine gameplay screenshots created or saved."""
import hashlib,json,struct,tempfile,unittest,zlib
from pathlib import Path
from verify_desktop_evidence import *
from verify_incumbent import verify as incumbent
def dump(path,obj):
    path.write_text(json.dumps(obj))
def chunk(type,data):
    return struct.pack(">I",len(data))+type+data+struct.pack(">I",zlib.crc32(type+data)&0xffffffff)
def fixture_png(w,h):
    # Flat synthetic RGB, only used to exercise PNG structural validation.
    row=b"\0"+b"\x43\x37\x5c"*w
    return b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",w,h,8,2,0,0,0))+chunk(b"IDAT",zlib.compress(row*h))+chunk(b"IEND",b"")
class GateTest(unittest.TestCase):
    def setUp(self):
        self.t=tempfile.TemporaryDirectory();self.addCleanup(self.t.cleanup)
        self.base=Path(self.t.name)
        for name,(ratio,w,mode) in CASES.items():
            p=self.base/name;p.mkdir();b=fixture_png(w,540)
            frames=[]
            for label in LABELS:
                filename=label+".png";(p/filename).write_bytes(b)
                frames.append(dict(label=label,view=[w,540],image=filename,image_px=[w,540],image_sha256=hashlib.sha256(b).hexdigest(),lights=[{}]*[4,2,0][mode],marks=18,seals=3,score=630))
            dump(p/"route_review.json",dict(kind="actual rendered captures",engine="4.7.2-stable (official)",renderer="gl_compatibility",gpu="SYNTHETIC TEST ONLY",ratio=ratio,mode=mode,failures=0,score=630,checks=181,frames=frames))
        for trial in range(1,4):
            p=self.base/f"profile_{trial}";p.mkdir()
            dump(p/"desktop_evidence.json",dict(kind="profile",engine="4.7.2-stable (official)",rendering_method="gl_compatibility",gpu="SYNTHETIC TEST ONLY",rows=[dict(mode=m,frames=300,window="(1280, 720)",logical="(960.0, 540.0)",p50_ms=9,p95_ms=12,p99_ms=15,max_ms=17,peak_lights=[4,2,0][i],peak_effects=0,casts=5) for i,m in enumerate(MODES)]))
    def edit(self,rel,fn):
        p=self.base/rel;d=json.loads(p.read_text());fn(d);dump(p,d)
    def test_integrity(self):self.assertEqual(verify(self.base,"all")["capture_files"],35);self.assertEqual(verify(self.base,"all")["profile_rows"],9)
    def test_headless_rejected(self):
        self.edit("route_43_0/route_review.json",lambda d:d.update(kind="headless runtime state trace; no screenshots"))
        with self.assertRaises(ValueError):capture(self.base)
    def test_missing_capture(self):
        (self.base/"route_43_0/01_spawn.png").unlink()
        with self.assertRaises(ValueError):capture(self.base)
    def test_crc_damage(self):
        p=self.base/"route_43_0/01_spawn.png";b=bytearray(p.read_bytes());b[35]^=1;p.write_bytes(b)
        with self.assertRaises(ValueError):capture(self.base)
    def test_hash_mismatch(self):
        self.edit("route_43_0/route_review.json",lambda d:d["frames"][0].update(image_sha256="0"*64))
        with self.assertRaises(ValueError):capture(self.base)
    def test_wrong_ratio(self):
        self.edit("route_43_0/route_review.json",lambda d:d["frames"][0].update(view=[960,540]))
        with self.assertRaises(ValueError):capture(self.base)
    def test_missing_milestone(self):
        self.edit("route_43_0/route_review.json",lambda d:d["frames"].pop())
        with self.assertRaises(ValueError):capture(self.base)
    def test_unsafe_path(self):
        self.edit("route_43_0/route_review.json",lambda d:d["frames"][0].update(image="../01_spawn.png"))
        with self.assertRaises(ValueError):capture(self.base)
    def test_failed_route(self):
        self.edit("route_43_0/route_review.json",lambda d:d.update(failures=1))
        with self.assertRaises(ValueError):capture(self.base)
    def test_lights_budget(self):
        self.edit("route_169_2/route_review.json",lambda d:d["frames"][0].update(lights=[{}]))
        with self.assertRaises(ValueError):capture(self.base)
    def test_wrong_engine(self):
        self.edit("route_43_0/route_review.json",lambda d:d.update(engine="unknown"))
        with self.assertRaises(ValueError):capture(self.base)
    def test_profile_invalid_order(self):
        self.edit("profile_2/desktop_evidence.json",lambda d:d["rows"][0].update(p99_ms=2))
        with self.assertRaises(ValueError):profile(self.base)
    def test_profile_missing(self):
        (self.base/"profile_3/desktop_evidence.json").unlink()
        with self.assertRaises(ValueError):profile(self.base)
    def test_profile_no_adapter(self):
        self.edit("profile_1/desktop_evidence.json",lambda d:d.update(gpu=""))
        with self.assertRaises(ValueError):profile(self.base)
    def test_profile_wrong_count(self):
        self.edit("profile_1/desktop_evidence.json",lambda d:d["rows"][0].update(frames=299))
        with self.assertRaises(ValueError):profile(self.base)
    def test_incumbent(self):
        path=Path(__file__).resolve().parent/"SK_R9_REBUILD_RC5.zip";incumbent(path)
    def test_incumbent_tamper(self):
        p=self.base/"bad.zip";p.write_bytes(b"bad")
        with self.assertRaises(AssertionError):incumbent(p)
if __name__=="__main__":unittest.main(verbosity=2)
