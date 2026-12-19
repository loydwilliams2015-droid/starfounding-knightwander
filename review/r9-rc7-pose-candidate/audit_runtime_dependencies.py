#!/usr/bin/env python3
"""Conservative static res:// path scan of reconstructed scenes: not a complete export manifest."""
import sys,re,json
from pathlib import Path
project=Path(sys.argv[1]).resolve()
roots=['rc5/expedition.tscn','rc7/expedition.tscn']
classes={}
for file in project.rglob('*.gd'):
    if '.godot' in file.parts:continue
    match=re.search(r'(?m)^class_name\s+(\w+)',file.read_text())
    if match:classes[match.group(1)]=str(file.relative_to(project))
def collect(root):
    pending=[root];seen=set();missing=set()
    while pending:
        p=pending.pop()
        if p in seen:continue
        seen.add(p)
        file=project/p
        if not file.is_file():missing.add(p);continue
        if file.suffix not in ('.tscn','.gd','.tres','.gdshader'):continue
        source=file.read_text()
        for name,path in classes.items():
            if re.search(r'\b'+re.escape(name)+r'\b',source):pending.append(path)
        for a in re.findall(r'res://([^"\s]+)',source):
            # Only literal file paths; dynamic paths are outside conservative scan.
            if Path(a).suffix and '..' not in Path(a).parts:pending.append(a)
    media=[p for p in sorted(seen) if Path(p).suffix.lower() in ('.png','.svg','.wav','.ogg','.ttf','.otf')]
    return {'root':root,'reachable_literal_files':sorted(seen),'missing_literal_files':sorted(missing),'S33_reference_media':[p for p in media if p.startswith('assets/')],'candidate_media':[p for p in media if p.startswith('rc7/')]}
report={'scope':'Conservative literal res:// and global class-name scan; not proof of actual loads, complete dynamic dependencies, or export rights','scenes':[collect(r) for r in roots]}
print(json.dumps(report,indent=2))
