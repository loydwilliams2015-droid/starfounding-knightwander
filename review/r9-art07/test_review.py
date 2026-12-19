"""Independent checks for the ART07 evidence runner."""
import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile
import review

class ReviewTest(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.root=Path(self.temp.name)
    def tearDown(self): self.temp.cleanup()

    def fixture(self,extra=None,manifest_mode="valid"):
        archive=self.root/"fixture.zip"
        contents=b"example data"
        meta={"bytes":len(contents),"sha256":hashlib.sha256(contents).hexdigest()}
        if manifest_mode=="bad_hash":meta["sha256"]="0"*64
        if manifest_mode=="bad_size":meta["bytes"]+=1
        files={} if manifest_mode=="missing" else {"file.txt":meta}
        with zipfile.ZipFile(archive,"w") as z:
            z.writestr("fixture/file.txt",contents)
            z.writestr("fixture/manifest.json",json.dumps({"files":files}))
            if extra:z.writestr(extra,"invalid")
        return {"filename":archive.name,"sha256":review.sha(archive),"project":"fixture"}

    def extract(self,spec):
        with patch.object(review,"ROOT",self.root):
            return review.clean_extract(spec,self.root/"destination")

    def test_valid_extract(self):
        path,count=self.extract(self.fixture())
        self.assertEqual(count,1)
        self.assertEqual((path/"file.txt").read_text(),"example data")
    def test_pin_rejects_modified_bytes(self):
        spec=self.fixture()
        (self.root/spec["filename"]).write_bytes(b"corrupt")
        with self.assertRaisesRegex(RuntimeError,"hash mismatch"):self.extract(spec)
    def test_bad_manifest_hash(self):
        with self.assertRaisesRegex(RuntimeError,"Manifest mismatch"):self.extract(self.fixture(manifest_mode="bad_hash"))
    def test_bad_manifest_size(self):
        with self.assertRaisesRegex(RuntimeError,"Manifest mismatch"):self.extract(self.fixture(manifest_mode="bad_size"))
    def test_missing_member(self):
        with self.assertRaisesRegex(RuntimeError,"membership mismatch"):self.extract(self.fixture(manifest_mode="missing"))
    def test_extra_member(self):
        with self.assertRaisesRegex(RuntimeError,"membership mismatch"):self.extract(self.fixture(extra="fixture/undeclared.txt"))
    def test_traversal_rejected(self):
        with self.assertRaisesRegex(RuntimeError,"Unsafe archive path"):self.extract(self.fixture(extra="fixture/../outside.txt"))
        self.assertFalse((self.root/"destination"/"outside.txt").exists())
    def test_absolute_rejected(self):
        with self.assertRaisesRegex(RuntimeError,"Unsafe archive path"):self.extract(self.fixture(extra="/etc/notwritten"))
    def test_alternate_root_rejected(self):
        with self.assertRaisesRegex(RuntimeError,"Unsafe archive path"):self.extract(self.fixture(extra="another/data.txt"))
    def test_correct_count(self):
        self.assertTrue(review.validate_assertions("ART05.6 checks: 176/176; failures=0",176))
    def test_incomplete_count(self):
        self.assertFalse(review.validate_assertions("checks: 175/176",176))
    def test_failed_test_line(self):
        self.assertFalse(review.validate_assertions("FAIL some case\nchecks: 176/176",176))
    def test_missing_count(self):
        self.assertFalse(review.validate_assertions("Godot loaded",176))
    def test_last_count(self):
        self.assertFalse(review.validate_assertions("checks: 176/176\nchecks: 0/176",176))

if __name__=="__main__":unittest.main(verbosity=2)
