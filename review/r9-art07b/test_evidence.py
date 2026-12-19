"""Synthetic test fixtures check the verifier, never certify graphical output."""
import csv,io,json,math,stat,tempfile,unittest,warnings,zipfile
from pathlib import Path
from PIL import Image
import evidence as e

def native_fixture():
    r={"stage":"ART07","engine":e.ENGINE,"input_archives_preserved":True,"native_state":"PASS","native_checks":{"passed":436,"expected":436},"labs":{}}
    b={"logs/engine.log":e.ENGINE.encode()}
    for name,s in e.LABS.items():
        l={"pinned_archive_sha256":s["sha"],"manifest_members_verified":s["members"],"import":{"exit":0,"pass":True},"smoke":{"exit":0,"pass":True},"native_tests":{},"graphics":{"state":"OPEN"},"profile":{"state":"OPEN"}}
        for k in ("import","smoke"):b[f"logs/{name}/{k}.log"]=b"Godot diagnostics"
        for k,count in s["tests"].items():
            step={"exit":0,"pass":True}
            if k=="asset_test":l["asset_test"]=step
            else:l["native_tests"][k+".gd"]=step
            b[f"logs/{name}/{k}.log"]=f"Checks: {count}/{count}".encode()
        r["labs"][name]=l
    return r,b

def profile_fixture():
    result={"labs":{"lighting":{"profile":{"state":"MEASURED_NOT_CERTIFIED","runs":[],"median_of_runs_ms":{}}}}};b={}
    p=result["labs"]["lighting"]["profile"]
    for j,mode in enumerate(e.MODES):
        values=[]
        for run in range(1,4):
            v={"mode":mode,"samples":300,"renderer":"SYNTHETIC TEST GPU","viewport":"(960, 540)","p50_ms":1+j+run*.1,"p95_ms":2+j+run*.1,"p99_ms":3+j+run*.1,"max_ms":4+j+run*.1}
            p["runs"].append({"mode":mode,"run":run,"exit":0,"pass":True,"metrics":v})
            b[f"profiles/{mode}_{run}.json"]=e.json_bytes(v);b[f"logs/lighting/profile_{mode}_{run}.log"]=b"SYNTHETIC TEST LOG"
            values.append(v)
        p["median_of_runs_ms"][mode]={k:values[1][k] for k in e.METRICS}
    return result,b

def review_fixture(change=None):
    buf=io.StringIO();w=csv.writer(buf);w.writerow(["gate","status","reviewer notes"])
    for i in range(1,13):
        g=f"ART07-G{i:02d}";status=e.LOCKED.get(g,"OPEN");note=""
        if change and change[0]==g:status,note=change[1:]
        w.writerow([g,status,note])
    return {"review.csv":buf.getvalue().encode()}

class EvidenceTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.root=Path(self.tmp.name)
    def tearDown(self):self.tmp.cleanup()
    def write_bundle(self,blobs,change_manifest=None,extra=None,duplicate=False,symlink=False):
        out=self.root/"test.zip"
        manifest={"schema":e.SCHEMA,"inputs":{n:s["sha"] for n,s in e.LABS.items()},"files":{n:{"bytes":len(b),"sha256":e.digest(b)} for n,b in blobs.items()}}
        if change_manifest:change_manifest(manifest)
        with zipfile.ZipFile(out,"w") as z:
            for n,b in blobs.items():
                if symlink and n=="result.json":
                    info=zipfile.ZipInfo(n);info.create_system=3;info.external_attr=(stat.S_IFLNK|0o777)<<16;z.writestr(info,b)
                else:z.writestr(n,b)
            z.writestr("manifest.json",e.json_bytes(manifest))
            if extra:z.writestr(extra,b"bad")
            if duplicate:
                with warnings.catch_warnings():warnings.simplefilter("ignore");z.writestr("result.json",b"dup")
        return out
    def test_bundle_roundtrip(self):
        p=self.write_bundle({"result.json":b"{}"});self.assertEqual(e.read_bundle(p)[1]["result.json"],b"{}")
    def test_digest_tamper(self):
        p=self.write_bundle({"result.json":b"{}"},lambda m:m["files"]["result.json"].update(sha256="0"*64))
        with self.assertRaisesRegex(ValueError,"digest mismatch"):e.read_bundle(p)
    def test_unexpected_member(self):
        p=self.write_bundle({"result.json":b"{}"},extra="policies/evil.py")
        with self.assertRaises(ValueError):e.read_bundle(p)
    def test_traversal(self):
        p=self.write_bundle({"result.json":b"{}"},extra="../out")
        with self.assertRaises(ValueError):e.read_bundle(p)
    def test_duplicate(self):
        p=self.write_bundle({"result.json":b"{}"},duplicate=True)
        with self.assertRaisesRegex(ValueError,"Duplicate"):e.read_bundle(p)
    def test_symlink(self):
        p=self.write_bundle({"result.json":b"{}"},symlink=True)
        with self.assertRaises(ValueError):e.read_bundle(p)
    def test_bad_inputs(self):
        p=self.write_bundle({"result.json":b"{}"},lambda m:m.update(inputs={}))
        with self.assertRaisesRegex(ValueError,"Wrong pinned"):e.read_bundle(p)
    def test_nonfinite_json(self):
        with self.assertRaises(ValueError):e.parse_json('{"x":NaN}')
    def test_duplicate_json_keys(self):
        with self.assertRaises(ValueError):e.parse_json('{"x":1,"x":2}')
    def test_native_pass(self):
        r,b=native_fixture();self.assertEqual(e.validate_native(r,b)["assertions_verified_from_logs"],436);self.assertEqual(e.validate_native(r,b)["state"],"PASS")
    def test_native_missing(self):
        r,b=native_fixture();del b["logs/reels/reel_test.log"];self.assertEqual(e.validate_native(r,b)["state"],"INCOMPLETE_OR_FAIL")
    def test_native_failure_log(self):
        r,b=native_fixture();b["logs/reels/reel_test.log"]+=b"\nFAIL: some test";self.assertNotEqual(e.validate_native(r,b)["state"],"PASS")
    def test_native_wrong_pin(self):
        r,b=native_fixture();r["labs"]["lighting"]["pinned_archive_sha256"]="0"*64;self.assertNotEqual(e.validate_native(r,b)["state"],"PASS")
    def test_native_aggregate_mismatch(self):
        r,b=native_fixture();r["native_checks"]["passed"]=437;self.assertNotEqual(e.validate_native(r,b)["state"],"PASS")
    def test_native_false_flag(self):
        r,b=native_fixture();r["labs"]["lighting"]["smoke"]["pass"]=False;self.assertNotEqual(e.validate_native(r,b)["state"],"PASS")
    def test_graphic_missing_is_open(self):
        r,b=native_fixture();out=e.validate_graphics(r,b,self.root);self.assertEqual(out["lighting"]["state"],"OPEN")
    def test_graphic_fabricated_pass(self):
        r,b=native_fixture();r["labs"]["reels"]["graphics"]["state"]="PASS";self.assertEqual(e.validate_graphics(r,b,self.root)["reels"]["state"],"FAIL")
    def test_png_rejects_wrong_dimensions(self):
        buf=io.BytesIO();Image.new("RGB",(3,5)).save(buf,format="PNG")
        with self.assertRaises(ValueError):e.validate_png(buf.getvalue(),(1280,720))
    def test_png_valid_dimensions(self):
        buf=io.BytesIO();Image.new("RGB",(3,5)).save(buf,format="PNG");e.validate_png(buf.getvalue(),(3,5))
    def test_profile_open(self):
        self.assertEqual(e.validate_profile({}, {})["state"],"OPEN")
    def test_profile_positive_synthetic(self):
        r,b=profile_fixture();out=e.validate_profile(r,b);self.assertEqual(out["state"],"SUMMARY_MEASURED_NOT_CERTIFIED");self.assertEqual(out["valid_runs"],9)
    def test_profile_mode_mismatch(self):
        r,b=profile_fixture();d=e.parse_json(b["profiles/economy_1.json"]);d["mode"]="standard";b["profiles/economy_1.json"]=e.json_bytes(d);self.assertEqual(e.validate_profile(r,b)["state"],"FAIL")
    def test_profile_percentile_order(self):
        r,b=profile_fixture();d=e.parse_json(b["profiles/standard_1.json"]);d["p99_ms"]=.1;self.assertFalse(e.valid_metrics(d,"standard"))
    def test_profile_nonfinite(self):
        r,b=profile_fixture();d=e.parse_json(b["profiles/standard_1.json"]);d["max_ms"]=math.inf;self.assertFalse(e.valid_metrics(d,"standard"))
    def test_profile_zero(self):
        r,b=profile_fixture();d=e.parse_json(b["profiles/standard_1.json"]);d["p50_ms"]=0;self.assertFalse(e.valid_metrics(d,"standard"))
    def test_profile_boolean_invalid(self):
        r,b=profile_fixture();d=e.parse_json(b["profiles/standard_1.json"]);d["p50_ms"]=True;self.assertFalse(e.valid_metrics(d,"standard"))
    def test_profile_missing_run(self):
        r,b=profile_fixture();del b["profiles/economy_2.json"];self.assertEqual(e.validate_profile(r,b)["state"],"FAIL")
    def test_profile_wrong_median(self):
        r,b=profile_fixture();r["labs"]["lighting"]["profile"]["median_of_runs_ms"]["economy"]["p95_ms"]=.01;self.assertEqual(e.validate_profile(r,b)["state"],"FAIL")
    def test_profile_different_adapter(self):
        r,b=profile_fixture();d=e.parse_json(b["profiles/standard_1.json"]);d["renderer"]="OTHER SYNTHETIC GPU";b["profiles/standard_1.json"]=e.json_bytes(d);r["labs"]["lighting"]["profile"]["runs"][0]["metrics"]=d;self.assertEqual(e.validate_profile(r,b)["state"],"FAIL")
    def test_profile_duplicate_run(self):
        r,b=profile_fixture();r["labs"]["lighting"]["profile"]["runs"].append(r["labs"]["lighting"]["profile"]["runs"][0]);self.assertEqual(e.validate_profile(r,b)["state"],"FAIL")
    def test_human_open(self):
        self.assertEqual(e.human_review({})["state"],"OPEN")
    def test_human_valid_notes(self):
        self.assertEqual(e.human_review(review_fixture(("ART07-G02","PASS","Readability checked.")))["state"],"HUMAN_DECLARATIONS_ONLY")
    def test_human_missing_notes(self):
        self.assertEqual(e.human_review(review_fixture(("ART07-G02","PASS","")))["state"],"INVALID")
    def test_human_locked_gate(self):
        self.assertEqual(e.human_review(review_fixture(("ART07-G11","PASS","Not authorized.")))["state"],"INVALID")
    def test_human_invalid_status(self):
        self.assertEqual(e.human_review(review_fixture(("ART07-G02","CLOSE","")))["state"],"INVALID")
    def test_pack_partial(self):
        run=self.root/"run";run.mkdir();(run/"result.json").write_text("{}")
        p=self.root/"return.zip";e.pack(run,p)
        self.assertEqual(set(e.read_bundle(p)[1]),{"result.json"})
    def test_pack_does_not_overwrite(self):
        run=self.root/"run";run.mkdir();(run/"result.json").write_text("{}")
        p=self.root/"return.zip";p.write_bytes(b"preserve")
        with self.assertRaises(FileExistsError):e.pack(run,p)
        self.assertEqual(p.read_bytes(),b"preserve")

if __name__=="__main__":unittest.main(verbosity=2)
