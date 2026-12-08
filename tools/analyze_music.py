"""Music analysis (magnitude-spectrum metrics, matching the external review)."""
import numpy as np,subprocess,sys
p=sys.argv[1]; sr=44100
raw=subprocess.run(["ffmpeg","-loglevel","error","-i",p,"-f","f32le","-ac","2","-ar",str(sr),"-"],capture_output=True).stdout
x=np.frombuffer(raw,np.float32).reshape(-1,2); m=x.mean(1)
n=4096; fr=np.array([m[i:i+n]*np.hanning(n) for i in range(0,len(m)-n,1024)])
A=np.abs(np.fft.rfft(fr,axis=1)).mean(0); f=np.fft.rfftfreq(n,1/sr)
sh=lambda a,b:A[(f>=a)&(f<b)].sum()/A.sum()*100
w=int(0.5*sr); r=lambda s:np.sqrt((s**2).mean()); rs,re=r(m[:w]),r(m[-w:])
print(f"{p.split('/')[-1]}: {len(m)/sr:.1f}s ch=2 peak={np.abs(x).max():.3f} clipped={(np.abs(x)>=0.999).sum()} centroid={(A*f).sum()/A.sum():.0f}Hz band1-2.6k={sh(1000,2600):.1f}% bass20-120={sh(20,120):.1f}% above8k={sh(8000,22050):.1f}% seamRMS {rs:.3f}/{re:.3f} ratio={max(rs,re)/min(rs,re):.2f}")
