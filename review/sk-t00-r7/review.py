"""Run beside the original R7 ZIP. Python 3.9+ and Godot 4.7.2 for Linux."""
import argparse,hashlib,os,re,shutil,subprocess,tempfile,zipfile
from pathlib import Path
BASE=Path(__file__).resolve().parent
SHA='891e74838de075432f22d0a05ad5a46ef92de29a44de59fefe0d416681414559'
def stage(archive,dest):
    if hashlib.sha256(archive.read_bytes()).hexdigest()!=SHA:raise ValueError('Expected the original R7-M05E archive')
    with zipfile.ZipFile(archive) as z:z.extractall(dest)
    return next(dest.rglob('project.godot')).parent
def patch(root):
    f=root/'scripts/main.gd'
    data=f.read_bytes()
    for a,b in [('hud_style.bg_color = Color(0.025, 0.095, 0.15, 0.86)','hud_style.bg_color = Color("43375c", 0.94)'),('hud_style.border_color = Color("477a87")','hud_style.border_color = Color("d8b66d")'),('notice_style.bg_color = Color(0.025, 0.095, 0.15, 0.59)','notice_style.bg_color = Color("43375c", 0.88)'),('notice_style.set_corner_radius_all(6)','notice_style.border_color = Color("d8b66d")\n    notice_style.set_border_width_all(1)\n    notice_style.set_corner_radius_all(6)')]:
        if data.count(a.encode())!=1:raise ValueError('Unexpected HUD source')
        data=data.replace(a.encode(),b.encode())
    f.write_bytes(data)
def main():
    p=argparse.ArgumentParser()
    p.add_argument('archive',type=Path)
    p.add_argument('--godot',default=os.environ.get('GODOT_BIN','godot'))
    p.add_argument('--mode',choices=['capture','check','play','original','pack'],default='capture')
    p.add_argument('--output',type=Path,default=Path('T00-review'))
    a=p.parse_args()
    if a.mode == 'pack':
        with tempfile.TemporaryDirectory() as td:
            root = stage(a.archive, Path(td))
            patch(root)
            target = a.output / 'SK_T00_R7_HUD_private.zip'
            target.parent.mkdir(parents=True, exist_ok=True)
            with zipfile.ZipFile(a.archive) as src, zipfile.ZipFile(target, 'x') as dst:
                for item in src.infolist():
                    if item.filename.endswith('/scripts/main.gd'):
                        data = (root / 'scripts/main.gd').read_bytes()
                    else:
                        data = src.read(item)
                    dst.writestr(item, data)
            print(target, hashlib.sha256(target.read_bytes()).hexdigest())
        return
    g=shutil.which(a.godot)
    if not g or not subprocess.check_output([g,'--version'],text=True).startswith('4.7.2.stable.'):raise SystemExit('Set GODOT_BIN to the full path of Godot 4.7.2 stable')
    if a.mode!='check' and not (os.getenv('DISPLAY') or os.getenv('WAYLAND_DISPLAY')):raise SystemExit('Graphical session required. No screenshots created.')
    if a.mode in ('check','capture'):a.output.resolve().mkdir(parents=True,exist_ok=False)
    traces = {}
    for version in (['original','hud'] if a.mode in ('capture','check') else ['original' if a.mode=='original' else 'hud']):
        with tempfile.TemporaryDirectory(prefix='sk-t00-') as td:
            tmp=Path(td)
            root=stage(a.archive,tmp/'game')
            if version=='hud':patch(root)
            e=os.environ.copy()
            for name in ['DATA','CACHE','CONFIG','STATE']:
                d=tmp/name
                d.mkdir()
                e['XDG_'+name+'_HOME']=str(d)
            cmd=[g,'--path',str(root)]
            if a.mode in ('play','original'):
                print("Temporary private session. Saves disappear on exit.",flush=True)
                subprocess.run(cmd+['--headless','--editor','--import'],env=e,check=True)
                subprocess.run(cmd,env=e,check=True)
                return
            out=a.output.resolve()/version
            out.mkdir()
            e.update(SK_HUD=str(int(version=='hud')),SK_OUT=str(out))
            def run(args,log):
                with (out/log).open('w') as f:subprocess.run(cmd+args,stdout=f,stderr=subprocess.STDOUT,env=e,check=True,timeout=240)
                s=(out/log).read_text()
                if re.search('(?m)^(ERROR:|SCRIPT ERROR:|FAIL )',s):raise RuntimeError(out/log)
                return s
            run(['--headless','--editor','--import'],'import.log')
            for size in (['960x540'] if a.mode=='check' else ['960x540','960x720','1260x540']):
                d=out/size
                d.mkdir()
                e['SK_OUT']=str(d)
                flags=['--headless'] if a.mode=='check' else ['--resolution',size,'--audio-driver','Dummy','--disable-vsync']
                s=run(flags+['--fixed-fps','60','--script',str(BASE/'probe.gd')],size+'.log')
                if 'T00_RESULT checks=22 failures=0' not in s or (a.mode=='capture' and len(list(d.glob('*.png')))!=10):raise RuntimeError(out/size)
                trace = [line for line in s.splitlines() if line.startswith('STATE ')]
                if len(trace) != 10 or trace != traces.setdefault(size,trace):
                    raise RuntimeError('Pose or position mismatch at '+size)
                print(version,size,s.split('T00_RESULT')[-1].strip())
if __name__=='__main__':main()
