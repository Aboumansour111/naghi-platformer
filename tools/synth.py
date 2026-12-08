"""Procedural audio for Naghi Mamooli (v0.1.1). Run: python3 tools/synth.py
Everything here is ORIGINAL: no melody or sound is copied from any game, show or song.
Music: a northern-Iranian (Mazandarani) folk-flavoured 6/8 loop - bowed kamancheh-like lead,
hammered santur-like arpeggios, dayereh/tombak-like percussion. Mahur on D, middle part in
Shur on D with a mild koron Eb (about -30 cents)."""
import numpy as np, wave, subprocess, os
SR = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")
rng = np.random.default_rng(7)

def m2f(m): return 440.0 * 2 ** ((m - 69) / 12.0)

def lowpass(x, fc):
    a = np.exp(-2 * np.pi * fc / SR); y = np.empty_like(x); s = 0.0
    for i in range(len(x)): s = (1 - a) * x[i] + a * s; y[i] = s
    return y

def adsr(n, a, d, s, r):
    e = np.full(n, s); ia, idd, ir = int(a*SR), int(d*SR), int(r*SR)
    ia = min(ia, n); e[:ia] = np.linspace(0, 1, ia, endpoint=False)
    k = min(idd, n - ia); e[ia:ia+k] = np.linspace(1, s, k, endpoint=False)
    if ir > 0 and ir < n: e[n-ir:] *= np.linspace(1, 0, ir)
    return e

def santur(f, dur, vol=0.3):
    """hammered dulcimer: doubled detuned strings, slightly inharmonic partials, fast decay."""
    n = int(dur * SR); t = np.arange(n) / SR; w = np.zeros(n)
    for k, amp in [(1, 1.0), (2, 0.55), (3, 0.3), (4, 0.18), (5, 0.08)]:
        fk = f * k * (1 + 0.0008 * k * k)
        for det in (-0.6, 0.6):
            w += amp * np.sin(2 * np.pi * (fk + det) * t) * np.exp(-t * (3.5 + 2.2 * k))
    hit = rng.uniform(-1, 1, n) * np.exp(-t * 300) * 0.25
    return (w * 0.5 + hit) * np.minimum(1, t / 0.002) * vol

def bowed(notes, vol=0.32):
    """kamancheh-like lead: band-limited saw-ish tone, delayed vibrato, glissando into notes,
    bow-pressure swells. notes = [(midi or None, seconds)]"""
    n = int(sum(d for _, d in notes) * SR); f = np.zeros(n); amp = np.zeros(n); vib = np.zeros(n)
    i = 0; prev = None
    for m, d in notes:
        k = int(d * SR)
        if m is None:
            prev = None; i += k; continue
        tgt = m2f(m); seg = np.full(k, tgt)
        if prev is not None:  # slide from previous note
            g = min(int(0.045 * SR), k // 3)
            seg[:g] = np.geomspace(prev, tgt, g)
        f[i:i+k] = seg
        tt = np.arange(k) / SR
        vib[i:i+k] = np.clip((tt - 0.12) / 0.15, 0, 1) * 0.011
        amp[i:i+k] = adsr(k, 0.03, 0.08, 0.8, min(0.05, d * 0.3)) * (1 + 0.12 * np.sin(np.pi * tt / max(d, 0.01)))
        prev = tgt; i += k
    t = np.arange(n) / SR
    f = f * (1 + vib * np.sin(2 * np.pi * 5.6 * t))
    ph = 2 * np.pi * np.cumsum(f) / SR
    w = sum(np.sin(k * ph) / k * (0.9 ** k) for k in range(1, 9))
    w += rng.uniform(-1, 1, n) * 0.04  # bow noise
    w = lowpass(w, 2600)
    return w * amp * vol

def dum(vol=0.6):
    n = int(0.22 * SR); t = np.arange(n) / SR
    f = 70 + 60 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 14) * vol

def tak(vol=0.35):
    n = int(0.08 * SR); t = np.arange(n) / SR
    x = rng.uniform(-1, 1, n); x = x - lowpass(x, 1200)
    return (x * 0.8 + 0.4 * np.sin(2 * np.pi * 820 * t)) * np.exp(-t * 60) * vol

def jingle(vol=0.12):
    n = int(0.12 * SR); t = np.arange(n) / SR
    x = rng.uniform(-1, 1, n); x = x - lowpass(x, 5000)
    return x * np.exp(-t * 35) * vol

def place(buf, x, at, wrap=True):
    i = int(at * SR) % len(buf); e = i + len(x)
    if e <= len(buf): buf[i:e] += x
    else:
        k = len(buf) - i; buf[i:] += x[:k]
        if wrap: buf[:e - len(buf)] += x[k:]

def norm(x, peak=0.89):
    return x / max(1e-9, np.abs(x).max()) * peak

def save(name, x, q=2):
    x = norm(x); d = (x * 32767).astype(np.int16)
    wav = f"/tmp/{name}.wav"
    with wave.open(wav, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", str(q),
                    os.path.join(OUT, name + ".ogg")], check=True)

def cat(*xs): return np.concatenate(xs)
def mix(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o

# ------------------------------------------------------------------ SFX (deliberately not chiptune)
def sfx():
    n = int(0.2 * SR); t = np.arange(n) / SR
    f = 220 * (1 + 1.6 * (1 - np.exp(-t * 18)))            # soft rubbery "boing" up
    boing = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 12) * 0.5
    save("jump", mix(boing, tak(0.25)))
    # coin: santur double-strike, falling fifth with a bright bell partial (not a rising 4th)
    save("coin", mix(santur(m2f(93), 0.35, 0.5), cat(np.zeros(int(0.05 * SR)), santur(m2f(86), 0.4, 0.45))))
    n = int(0.25 * SR); t = np.arange(n) / SR
    honk = np.sign(np.sin(2 * np.pi * np.cumsum(420 - 200 * t / 0.25) / SR)) * np.exp(-t * 16) * 0.12
    save("stomp", mix(dum(0.9), tak(0.4), lowpass(honk, 1500)))
    n = int(0.5 * SR); t = np.arange(n) / SR
    f = 520 * np.exp(-t * 3) * (1 + 0.06 * np.sin(2 * np.pi * 9 * t))  # wobbly "oops"
    save("hurt", lowpass(sum(np.sin(k * 2 * np.pi * np.cumsum(f) / SR) / k for k in range(1, 5)), 2000) * np.exp(-t * 4))
    pw = np.zeros(int(1.0 * SR))
    for k, m in enumerate([62, 66, 69, 71, 74, 78, 81]):
        place(pw, santur(m2f(m), 0.5, 0.4), k * 0.065, wrap=False)
    save("powerup", pw)
    save("checkpoint", mix(santur(m2f(74), 0.6, 0.4), cat(np.zeros(int(0.12 * SR)), santur(m2f(81), 0.8, 0.45))))
    b = 0.16
    v = bowed([(69, b), (71, b), (73, b), (74, 2 * b), (76, b), (78, 4 * b)], 0.4)
    v = cat(v, np.zeros(int(0.4 * SR)))
    for k, m in enumerate([62, 69, 74, 78, 81, 86]):
        place(v, santur(m2f(m), 0.7, 0.18), 1.6 * b + k * 0.08, wrap=False)
    place(v, dum(0.5), 0, False); place(v, dum(0.5), 5 * b, False)
    save("victory", v)
    n = int(0.05 * SR); t = np.arange(n) / SR
    save("click", np.sin(2 * np.pi * 1500 * t) * np.exp(-t * 120) + tak(0.3)[:n])

# ------------------------------------------------------------------ MUSIC
E = 0.2      # eighth note -> dotted quarter = 100 bpm, one 6/8 bar = 1.2 s
K = 63 - 0.3 # koron Eb (mild microtone)
A1 = [[(69,2),(71,1),(69,1),(67,1),(66,1)], [(64,2),(66,1),(67,3)],
      [(69,1),(71,1),(73,1),(74,2),(73,1)], [(71,2),(69,1),(69,3)],
      [(74,2),(76,1),(74,1),(73,1),(71,1)], [(69,1),(71,1),(69,1),(67,2),(66,1)],
      [(64,1),(66,1),(67,1),(66,1),(64,1),(66,1)], [(62,6)]]
A2 = A1[:6] + [[(64,1),(66,1),(67,1),(69,1),(71,1),(73,1)], [(74,3),(None,1),(69,1),(71,1)]]
B = [[(67,2),(69,1),(70,2),(69,1)], [(67,1),(65,1),(K,1),(62,3)],
     [(65,1),(67,1),(69,1),(72,2),(70,1)], [(69,3),(67,3)],
     [(70,1),(72,1),(74,2),(72,1),(70,1)], [(69,1),(70,1),(69,1),(67,2),(65,1)],
     [(K,1),(65,1),(67,1),(65,1),(K,1),(62,1)], [(62,3),(69,1),(71,1),(73,1)]]
A3 = [[(74,2),(73,1),(71,1),(69,1),(71,1)], [(73,1),(71,1),(69,1),(67,3)],
      [(66,1),(67,1),(69,1),(71,2),(69,1)], [(67,2),(66,1),(64,3)],
      [(69,2),(71,1),(73,1),(74,1),(76,1)], [(74,1),(73,1),(71,1),(69,2),(67,1)],
      [(66,1),(64,1),(66,1),(67,1),(66,1),(64,1)], [(62,4),(None,2)]]
BARS = A1 + A2 + B + A3
# chord per bar for santur/bass (root, third, fifth) - Mahur: D, A, G ; Shur part: Dm(koron), Bb, C, Gm
CH_A = [(62,66,69),(57,61,64),(55,59,62),(57,61,64),(62,66,69),(55,59,62),(57,61,64),(62,66,69)]
CH_B = [(55,58,62),(62,65,69),(58,62,65),(60,64,67),(58,62,65),(55,58,62),(62,65,69),(57,61,64)]
CHORDS = CH_A + CH_A + CH_B + CH_A

def music():
    nb = len(BARS); L = nb * 6 * E; N = int(round(L * SR)); out = np.zeros(N)
    notes = [(m, d * E) for bar in BARS for m, d in bar]
    assert abs(sum(d for _, d in notes) - L) < 1e-6
    lead = bowed(notes, 0.30)
    # make the lead seamless: crossfade its tiny release tail into the start
    out[:len(lead)] += lead[:N]
    pat = [0, 2, 1, 2, 0, 2]  # santur arpeggio indices over the 6 eighths (root-fifth-third...)
    for b, ch in enumerate(CHORDS):
        t0 = b * 6 * E
        for k in range(6):
            m = ch[pat[k]] + 12 + (12 if k == 3 else 0)
            place(out, santur(m2f(m), 0.6, 0.11 if k else 0.14), t0 + k * E)
        place(out, santur(m2f(ch[0] - 12), 1.1, 0.16), t0)          # low drone strike
        place(out, santur(m2f(ch[2] - 12), 0.9, 0.10), t0 + 3 * E)
        # dayereh 6/8: DUM . tak DUM tak jingle  (bar 8 of each phrase gets a small fill)
        fill = (b % 8 == 7)
        place(out, dum(0.55), t0); place(out, tak(0.3), t0 + 2 * E)
        place(out, dum(0.4), t0 + 3 * E); place(out, tak(0.3), t0 + 4 * E)
        place(out, jingle(), t0 + 5 * E); place(out, jingle(0.07), t0 + 1 * E)
        if fill:
            for k in range(6): place(out, tak(0.2 + 0.03 * k), t0 + 3 * E + k * E / 2)
    # gentle overall low-shelf cut of mud + normalise
    out = out - 0.3 * lowpass(out, 60)
    save("music", out, q=1)
    return out, L

if __name__ == "__main__":
    sfx()
    x, L = music()
    print("music seconds", round(L, 2))
