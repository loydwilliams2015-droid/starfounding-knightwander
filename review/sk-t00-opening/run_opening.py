"""Run physical input timing trials on exact private source archives."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile
from review import SHA, stage, patch

ART36_SHA = "802ddbe084e2246939340c25f6415abb56e7170f3f5ebe5d8a283f1c796c8d0a"
BASE = Path(__file__).resolve().parent

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("r7", type=Path)
    p.add_argument("--art36", type=Path)
    p.add_argument("--godot", default=os.environ.get("GODOT_BIN", "godot"))
    p.add_argument("--output", type=Path, default=Path("opening-evidence"))
    a = p.parse_args()
    g = shutil.which(a.godot)
    if not g or not subprocess.check_output([g, "--version"], text=True).startswith("4.7.2.stable."):
        p.error("Godot 4.7.2 stable required")
    if hashlib.sha256(a.r7.read_bytes()).hexdigest() != SHA:
        p.error("Wrong R7-M05E archive")
    if a.art36 and hashlib.sha256(a.art36.read_bytes()).hexdigest() != ART36_SHA:
        p.error("Wrong ART36 archive")
    a.output.mkdir(parents=True, exist_ok=False)
    results = {}
    for label in ["original", "hud"] + (["art36"] if a.art36 else []):
        with tempfile.TemporaryDirectory(prefix="sk-opening-") as d:
            tmp = Path(d)
            if label == "art36":
                with zipfile.ZipFile(a.art36) as z:
                    z.extractall(tmp / "project")
                root = next((tmp / "project").rglob("project.godot")).parent
            else:
                root = stage(a.r7, tmp / "project")
                if label == "hud":
                    patch(root)
            env = os.environ.copy()
            for kind in ("DATA", "CACHE", "CONFIG", "STATE"):
                path = tmp / kind
                path.mkdir()
                env["XDG_" + kind + "_HOME"] = str(path)
            def execute(args, log):
                path = a.output / log
                with path.open("w") as f:
                    subprocess.run([g, "--headless", "--path", str(root), *args],
                                   stdout=f, stderr=subprocess.STDOUT, env=env,
                                   check=True, timeout=180)
                result = path.read_text()
                if re.search(r"(?m)^(ERROR:|SCRIPT ERROR:|PARSE ERROR:)", result):
                    raise RuntimeError(f"Godot error in {path}")
                return result
            execute(["--editor", "--import"], label + "-import.log")
            for run in (1, 2):
                s = execute(["--fixed-fps", "60", "--script", str(BASE / "opening_probe.gd")],
                            f"{label}-{run}.log")
                rows = [json.loads(line[8:]) for line in s.splitlines() if line.startswith("OPENING ")]
                if len(rows) != 18 or "OPENING_COMPLETE 18" not in s:
                    raise RuntimeError(f"Incomplete {label} run {run}")
                for v in rows:
                    expected = v["case"] in ("crouch", "double_held")
                    if (v["crossed"] != expected or
                        (expected and v["stars"] < 1) or
                        (v["case"] == "crouch" and v["side_contacts"] != 0) or
                        (v["case"] == "double_held" and not v["landed_on_ledge"])):
                        raise RuntimeError(f"Regression: {label} {v}")
                if rows != results.setdefault(label, rows):
                    raise RuntimeError(f"Repeated results differ: {label}")
            print(label, "18 cases, two matching trials; 5 crossings, 13 blocked")
    if results["original"] != results["hud"]:
        raise RuntimeError("HUD change altered opening movement")
    (a.output / "opening-results.json").write_text(json.dumps(results, indent=2) + "\n")

if __name__ == "__main__":
    main()
