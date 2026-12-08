import numpy as np, wave, subprocess
SR=22050
def env(n,a=0.005,r=0.1):
    t=np.arange(n)/SR; e=np.minimum(1,t/a)*np.exp(-t/r); return e
def tone(f,d,kind="sq",a=0.005,r=0.1,vol=0.5):
    n=int(d*SR); t=np.arange(n)/SR
    f=np.broadcast_to(f,(n,)) if np.ndim(f) else np.full(n,f)
    ph=2*np.pi*np.cumsum(f)/SR
    if kind=="sq": w=np.sign(np.sin(ph))*0.6+0.4*np.sin(ph)
    elif kind=="tri": w=2/np.pi*np.arcsin(np.sin(ph))
    elif kind=="pluck": w=np.sin(ph)+0.5*np.sin(2*ph)+0.25*np.sin(3*ph)
    else: w=np.sin(ph)
    return w*env(n,a,r)*vol
def noise(d,r=0.05,vol=0.5): n=int(d*SR); return np.random.uniform(-1,1,n)*env(n,0.002,r)*vol
def cat(*xs): return np.concatenate(xs)
def mix(*xs):
    n=max(len(x) for x in xs); o=np.zeros(n)
    for x in xs: o[:len(x)]+=x
    return o
def save(name,x):
    x=x/max(1e-6,np.abs(x).max())*0.85; d=(x*32767).astype(np.int16)
    with wave.open(f"/tmp/{name}.wav","wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",f"/tmp/{name}.wav","-c:a","libvorbis","-q:a","3",f"/workspace/work/naghi/game/assets/audio/{name}.ogg"],check=True)
n=int(0.18*SR); save("jump",tone(np.linspace(300,750,n),0.18,"sq",r=0.08,vol=0.4))
save("coin",cat(tone(988,0.06,"sq",r=0.05),tone(1319,0.25,"sq",r=0.12)))
n=int(0.25*SR); save("stomp",mix(noise(0.15,0.04,0.8),tone(np.linspace(180,60,n),0.25,"sine",r=0.1,vol=1.0),cat(np.zeros(int(0.05*SR)),tone(np.linspace(700,500,int(0.12*SR)),0.12,"sq",r=0.05,vol=0.3))))
n=int(0.45*SR); save("hurt",tone(np.linspace(600,150,n),0.45,"sq",r=0.25,vol=0.5))
save("powerup",cat(*[tone(f,0.07,"sq",r=0.06) for f in [523,659,784,1047,784,1047,1319]]))
save("checkpoint",cat(tone(784,0.1,"tri",r=0.08),tone(1175,0.3,"tri",r=0.2)))
save("victory",cat(*[tone(f,d,"sq",r=d*0.8) for f,d in [(523,0.12),(659,0.12),(784,0.12),(1047,0.3),(880,0.12),(1047,0.5)]]))
save("click",tone(1200,0.04,"sine",r=0.02))
# music loop: cheerful 6/8-ish village tune, D major pentatonic-ish with a lowered 2nd flavor kept light
bpm=132; b=60/bpm
mel=[(74,1),(76,0.5),(78,0.5),(81,1),(78,1),(76,0.5),(74,0.5),(76,1),(71,1),
     (74,1),(76,0.5),(78,0.5),(81,0.5),(83,0.5),(81,1),(78,0.5),(76,0.5),(74,2),
     (78,1),(81,0.5),(83,0.5),(86,1),(83,1),(81,0.5),(78,0.5),(81,1),(76,1),
     (74,1),(76,0.5),(78,0.5),(76,0.5),(74,0.5),(71,1),(73,1),(74,2)]
def m2f(m): return 440*2**((m-69)/12)
total=sum(d for _,d in mel)*b; N=int(total*SR); out=np.zeros(N)
t=0
for m,d in mel:
    s=tone(m2f(m),d*b,"pluck",a=0.005,r=0.25,vol=0.35); i=int(t*SR); out[i:i+len(s)]+=s[:N-i]; t+=d*b
bass=[50,50,55,57]*4
for k in range(int(total/b)):
    root=[50,55,57,50][(k//8)%4]
    s=tone(m2f(root-12 if k%2==0 else root),b*0.9,"tri",r=0.15,vol=0.35); i=int(k*b*SR); out[i:i+len(s)]+=s[:N-i]
    hh=noise(0.04,0.015,0.08); j=int((k+0.5)*b*SR); out[j:j+len(hh)]+=hh[:N-j]
save("music",out)
