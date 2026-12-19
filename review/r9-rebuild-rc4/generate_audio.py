"""Original procedural monaural sound design; deterministic PCM, no external samples."""
from pathlib import Path
import math, wave, struct
root=Path(__file__).resolve().parent/'rc4/assets'
RATE=22050
TAU=math.tau
def export(name,dur,fn):
 n=round(dur*RATE)
 samples=[int(max(-.98,min(.98,fn(i/RATE,dur)))*32767) for i in range(n)]
 with wave.open(str(root/(name+'.wav')),'wb') as w:
  w.setnchannels(1);w.setsampwidth(2);w.setframerate(RATE)
  w.writeframes(struct.pack('<'+'h'*n,*samples))
def tone(t,d,f,amp=.30,fall=3):
 return amp*math.sin(TAU*f*t)*min(t/.009,1)*max(0,1-t/d)**fall
def chime(t,d,notes):
 return sum(tone(t-a,d-a,f,.19,3)+tone(t-a,d-a,f*2.0,.055,5) for a,f in notes if a<=t<d)
export('cast',.21,lambda t,d:.24*math.sin(TAU*(660*t-950*t*t))*min(t/.01,1)*(1-t/d)**2)
export('mark',.32,lambda t,d:chime(t,d,[(0,784),(.08,1046.5)]))
export('hit',.16,lambda t,d:.25*(math.sin(TAU*(170*t-200*t*t))+.30*math.sin(TAU*728*t))*min(t/.006,1)*(1-t/d)**3)
export('dispel',.48,lambda t,d:chime(t,d,[(0,392),(.09,587.33),(.18,783.99)]))
export('shrine',.62,lambda t,d:chime(t,d,[(0,261.63),(.09,392),(.21,523.25),(.32,783.99)]))
export('hurt',.24,lambda t,d:.24*math.sin(TAU*(228*t-290*t*t))*min(t/.008,1)*(1-t/d)**2)
export('recover',.42,lambda t,d:chime(t,d,[(0,220),(.09,329.63),(.17,440)]))
# Exact-period components; very low amplitude, subtle four-second seamless atmosphere.
export('ambience',4,lambda t,d:.036*(math.sin(TAU*55*t)+.54*math.sin(TAU*82.5*t)+.27*math.sin(TAU*110*t))*(.78+.22*math.cos(TAU*t/4)))
