"""Procedural audio for Naghi Mamooli (v0.1.2). Run: python3 tools/synth.py
Everything here is ORIGINAL: no melody or sound is copied from any game, show or song
(no Mario, no Paytakht theme).
Music: a northern-Iranian (Mazandarani) folk-flavoured 6/8 loop - warm bowed kamancheh-like lead,
hammered santur-like arpeggios, a soft bass, dayereh/tombak-like percussion, light Schroeder reverb.
Mahur on D, middle parts in Shur on D with a mild koron Eb (about -30 cents).
v0.1.2: 44.1 kHz stereo, darker lead (harmonics 1-5 + sine body, lowpass 1.8 kHz), real bass,
two passes (~77 s) with a second B section, drops/builds and varied percussion, seamless loop
(rendered with wrap=False, reverb computed circularly, short crossfade of the tail onto the start).
Check with: python3 tools/analyze_music.py assets/audio/music.ogg"""
import numpy as np, wave, subprocess, os, sys
from scipy.signal import lfilter
SR = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")
rng = np.random.default_rng(7)

def m2f(m): return 440.0 * 2 ** ((m - 69) / 12.0)

def lowpass(x, fc):
    """one-pole lowpass"""
    a = np.exp(-2 * np.pi * fc / SR)
    return lfilter([1 - a], [1, -a], x)

def lp2(x, fc):  # two poles = gentler but steeper roll-off
    return lowpass(lowpass(x, fc), fc)

def adsr(n, a, d, s, r):
    e = np.full(n, float(s)); ia, idd, ir = int(a*SR), int(d*SR), int(r*SR)
    ia = min(ia, n); e[:ia] = np.linspace(0, 1, ia, endpoint=False)
    k = min(idd, n - ia); e[ia:ia+k] = np.linspace(1, s, k, endpoint=False)
    if ir > 0 and ir < n: e[n-ir:] *= np.linspace(1, 0, ir)
    return e

def santur(f, dur, vol=0.3, bright=1.0):
    """hammered dulcimer: doubled detuned strings, slightly inharmonic partials, fast decay."""
    n = int(dur * SR); t = np.arange(n) / SR; w = np.zeros(n)
    for k, amp in [(1, 1.0), (2, 0.5 * bright), (3, 0.25 * bright), (4, 0.12 * bright), (5, 0.05 * bright)]:
        fk = f * k * (1 + 0.0008 * k * k)
        if fk > 7000: continue
        for det in (-0.6, 0.6):
            w += amp * np.sin(2 * np.pi * (fk + det) * t) * np.exp(-t * (3.5 + 2.2 * k))
    hit = lowpass(rng.uniform(-1, 1, n), 4000) * np.exp(-t * 300) * 0.25
    return (w * 0.5 + hit) * np.minimum(1, t / 0.002) * vol

def bowed(notes, vol=0.25):
    """kamancheh-like lead: harmonics 1-5 (rolloff 0.85) + warm sine body at the fundamental,
    delayed vibrato, glissando into notes, bow swells, lowpass ~1.8 kHz. notes = [(midi|None, s)]"""
    n = int(round(sum(d for _, d in notes) * SR)); f = np.zeros(n); amp = np.zeros(n); vib = np.zeros(n)
    i = 0; prev = None
    for m, d in notes:
        k = int(round(d * SR)); k = min(k, n - i)
        if m is None:
            prev = None; i += k; continue
        tgt = m2f(m); seg = np.full(k, tgt)
        if prev is not None:
            g = min(int(0.045 * SR), k // 3)
            seg[:g] = np.geomspace(prev, tgt, g)
        f[i:i+k] = seg
        tt = np.arange(k) / SR
        vib[i:i+k] = np.clip((tt - 0.12) / 0.15, 0, 1) * 0.010
        amp[i:i+k] = adsr(k, 0.035, 0.08, 0.8, min(0.06, d * 0.3)) * (1 + 0.10 * np.sin(np.pi * tt / max(d, 0.01)))
        prev = tgt; i += k
    f[f == 0] = 300.0
    t = np.arange(n) / SR
    f = f * (1 + vib * np.sin(2 * np.pi * 5.4 * t))
    ph = 2 * np.pi * np.cumsum(f) / SR
    w = sum(np.sin(k * ph) / k * (0.85 ** k) for k in range(1, 6))
    w = w + 0.15 / 0.25 * np.sin(ph) * 0.85          # warm sine body (~0.15 of the 0.25 lead)
    w += lp2(rng.uniform(-1, 1, n), 2500) * 0.05     # soft bow noise
    w = lp2(w, 1800)
    return w * amp * vol

def bass(notes, vol=0.25):
    """soft triangle-ish bass (fundamental + a little 3rd harmonic), plucked-sustain envelope"""
    n = int(round(sum(d for _, d in notes) * SR)); out = np.zeros(n); i = 0
    for m, d in notes:
        k = min(int(round(d * SR)), n - i)
        if m is not None:
            t = np.arange(k) / SR; fr = m2f(m)
            w = np.sin(2 * np.pi * fr * t) - np.sin(2 * np.pi * 3 * fr * t) / 9 * 0.6
            out[i:i+k] = w * np.minimum(1, t / 0.012) * (0.35 + 0.65 * np.exp(-t * 4)) * adsr(k, 0, 0, 1, min(0.05, d * 0.3))
        i += k
    return lowpass(out, 400) * vol

def dum(vol=0.6):
    n = int(0.22 * SR); t = np.arange(n) / SR
    f = 70 + 60 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 14) * vol

def tak(vol=0.35):
    n = int(0.08 * SR); t = np.arange(n) / SR
    x = rng.uniform(-1, 1, n); x = x - lowpass(x, 1200); x = lowpass(x, 6000)
    return (x * 0.8 + 0.4 * np.sin(2 * np.pi * 820 * t)) * np.exp(-t * 60) * vol

def jingle(vol=0.12):
    n = int(0.12 * SR); t = np.arange(n) / SR
    x = rng.uniform(-1, 1, n); x = x - lowpass(x, 4000); x = lp2(x, 7000)
    return x * np.exp(-t * 35) * vol * 1.6

def place(buf, x, at, wrap=True):
    i = int(round(at * SR)) % len(buf); e = i + len(x)
    if e <= len(buf): buf[i:e] += x
    else:
        k = len(buf) - i; buf[i:] += x[:k]
        if wrap: buf[:e - len(buf)] += x[k:]

def norm(x, peak=0.89):
    return x / max(1e-9, np.abs(x).max()) * peak

def save(name, x, q=2):
    x = norm(x); stereo = x.ndim == 2
    d = (x * 32767).astype(np.int16)
    wav = f"/tmp/{name}.wav"
    with wave.open(wav, "wb") as w:
        w.setnchannels(2 if stereo else 1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(d.tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", str(q),
                    os.path.join(OUT, name + ".ogg")], check=True)

def cat(*xs): return np.concatenate(xs)
def mix(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o

def _circ_comb(x, D, g, lp=0.3):
    """feedback comb with damping, run on a block-recursive basis (vectorised per D samples)"""
    y = np.zeros(len(x) + D); s = 0.0
    for k in range(0, len(x), D):
        prev = y[k:k+D]          # y[n-D]
        seg = x[k:k+D] + g * prev[:len(x[k:k+D])]
        y[k+D:k+D+len(seg)] = seg
    return y[D:D+len(x)]

def _allpass(x, D, g=0.5):
    y = np.zeros(len(x)); xd = np.concatenate([np.zeros(D), x])[:len(x)]
    for k in range(0, len(x), D):
        e = min(k + D, len(x))
        yd = y[k-D:e-D] if k >= D else np.zeros(e - k)
        y[k:e] = -g * x[k:e] + xd[k:e] + g * yd
    return y

def reverb_loop(x, wet=0.15):
    """Schroeder reverb (4 combs + 2 allpass) computed on the loop tiled 3x so the tail of the end
    flows into the start exactly as when the game loops it."""
    N = len(x); t3 = np.concatenate([x, x, x])
    r = sum(_circ_comb(lowpass(t3, 5000), int(D * SR / 44100), g)
            for D, g in [(1557, 0.80), (1617, 0.79), (1491, 0.81), (1422, 0.78)]) / 4
    r = _allpass(_allpass(r, 225), 556)
    r = r[N:2*N]
    return x * (1 - wet) + r * wet * 2.2

# ------------------------------------------------------------------ SFX (deliberately not chiptune)
def sfx():
    # v0.2.1 jump: short airy "hop" - a quick upward sine sweep with a soft body and a puff of
    # band-passed air; no thud (the old boing + tak felt heavy on phone speakers).
    n = int(0.16 * SR); t = np.arange(n) / SR
    f = 330 + 520 * (1 - np.exp(-t * 30))
    ph = 2 * np.pi * np.cumsum(f) / SR
    env = np.minimum(1, t / 0.004) * np.exp(-t * 22)
    body = (np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.12 * np.sin(3 * ph)) * env
    air = rng.standard_normal(n); air = lowpass(air - lowpass(air, 1500), 4500) * np.exp(-t * 40) * 0.18
    save("jump", lowpass(body, 4500) * 0.6 + air)
    # v0.2.1 coin: crisp two-note metallic "ting-ting" (rising major third A6 -> C#7), bell-like
    # inharmonic partials, fast decay, ~0.3 s; brighter and shorter than the old santur strike.
    def bell(fr, dur, vol):
        m = int(dur * SR); tt = np.arange(m) / SR
        x = sum(a * np.sin(2 * np.pi * fr * r * tt) * np.exp(-tt * d)
                for r, a, d in [(1, 1.0, 14), (2.76, 0.45, 22), (5.40, 0.22, 34), (8.93, 0.10, 48)])
        return x * np.minimum(1, tt / 0.0015) * vol
    save("coin", mix(bell(m2f(93), 0.22, 0.55), cat(np.zeros(int(0.06 * SR)), bell(m2f(97), 0.3, 0.7))))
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
# second-pass B section (new, original): lower Shur phrase that climbs back to Mahur
B2 = [[(62,1),(K,1),(65,1),(67,2),(65,1)], [(K,1),(62,1),(60,1),(62,3)],
      [(69,2),(67,1),(65,1),(67,1),(69,1)], [(70,3),(69,3)],
      [(72,1),(70,1),(69,1),(67,1),(65,1),(67,1)], [(69,2),(65,1),(K,2),(62,1)],
      [(60,1),(62,1),(K,1),(65,1),(67,1),(69,1)], [(70,2),(69,1),(71,1),(73,1),(74,1)]]
A3 = [[(74,2),(73,1),(71,1),(69,1),(71,1)], [(73,1),(71,1),(69,1),(67,3)],
      [(66,1),(67,1),(69,1),(71,2),(69,1)], [(67,2),(66,1),(64,3)],
      [(69,2),(71,1),(73,1),(74,1),(76,1)], [(74,1),(73,1),(71,1),(69,2),(67,1)],
      [(66,1),(64,1),(66,1),(67,1),(66,1),(64,1)], [(62,4),(None,2)]]
A3_END = A3[:7] + [[(62,3),(66,1),(67,1),(68,1)]]   # pickup back into the loop start (A)
# pass 1: A1 A2 B A3 | pass 2: A1 (drop) A2 B2 A3 (build into the loop start)
BARS = A1 + A2 + B + A3 + A1 + A2 + B2 + A3_END
CH_A = [(62,66,69),(57,61,64),(55,59,62),(57,61,64),(62,66,69),(55,59,62),(57,61,64),(62,66,69)]
CH_B = [(55,58,62),(62,65,69),(58,62,65),(60,64,67),(58,62,65),(55,58,62),(62,65,69),(57,61,64)]
CH_B2 = [(62,65,69),(60,64,67),(62,65,69),(58,62,65),(60,64,67),(58,62,65),(60,64,67),(57,61,64)]
CHORDS = CH_A + CH_A + CH_B + CH_A + CH_A + CH_A + CH_B2 + CH_A

# per-bar section energy 0..1 : drops and builds
def energy(b):
    if 32 <= b < 36: return 0.35          # drop: lead + bass + soft dum only
    if 36 <= b < 40: return 0.55 + 0.1 * (b - 36)
    if b >= 60: return 1.0                 # final build
    if 16 <= b < 24 or 48 <= b < 56: return 0.85   # B sections a bit lighter
    return 0.9

def bass_root(r):
    m = 24 + r % 12
    return m + 12 if m < 31 else m           # 49-93 Hz: D=73, A=55, G=49, Bb=58, C=65

def music():
    nb = len(BARS); L = nb * 6 * E; N = int(round(L * SR))
    notes = [(m, d * E) for bar in BARS for m, d in bar]
    assert abs(sum(d for _, d in notes) - L) < 1e-6
    lead = np.zeros(N); san = np.zeros(N); perc = np.zeros(N); jing = np.zeros(N)
    TAIL = int(3 * SR)
    lead_r = bowed(notes, 0.25); lead[:len(lead_r)] += lead_r[:N]
    bn = []
    for b, ch in enumerate(CHORDS):
        r = bass_root(ch[0]); fifth = r + 7 if r + 7 <= 40 else r - 5
        if energy(b) < 0.5: bn += [(r, 6 * E)]
        elif b % 4 == 3: bn += [(r, 3 * E), (fifth, 2 * E), (r, E)]
        else: bn += [(r, 3 * E), (fifth, 3 * E)]
    bs = bass(bn, 0.25)
    sanb = np.zeros(N + TAIL); percb = np.zeros(N + TAIL); jb = np.zeros(N + TAIL)
    pats = [[0, 2, 1, 2, 0, 2], [0, 1, 2, 1, 2, 1], [2, 1, 0, 2, 1, 0], [0, 2, 1, 0, 2, 1]]
    # percussion patterns (DUM=d, tak=t, jingle=j) over 6 eighths
    P = ["d.tdtj", "d.tdjt", "dttdtj", "d.jdtt", "dt.dtj", "d.tdtt"]
    for b, ch in enumerate(CHORDS):
        t0 = b * 6 * E; en = energy(b); sec = b // 8
        if en >= 0.5:
            pat = pats[(sec + (b % 2)) % len(pats)]
            for k in range(6):
                if en < 0.7 and k % 2: continue
                m = ch[pat[k]] + 12 + (12 if k == 3 else 0)
                place(sanb, santur(m2f(m), 0.6, (0.10 if k else 0.13) * en, 0.8), t0 + k * E, wrap=False)
            place(sanb, santur(m2f(ch[0] - 12), 1.1, 0.13 * en, 0.6), t0, wrap=False)
            place(sanb, santur(m2f(ch[2] - 12), 0.9, 0.08 * en, 0.6), t0 + 3 * E, wrap=False)
        # percussion: pattern varies by phrase and bar, fills every 4th bar differ
        if en < 0.5:
            place(percb, dum(0.35), t0, wrap=False)
            if b % 2: place(percb, tak(0.12), t0 + 4 * E, wrap=False)
            continue
        p = P[(b * 7 + sec * 3) % len(P)] if b % 4 != 3 else None
        if p:
            for k, c in enumerate(p):
                at = t0 + k * E
                if c == "d": place(percb, dum(0.5 if k == 0 else 0.38) * en, at, wrap=False)
                elif c == "t": place(percb, tak(0.26) * en, at, wrap=False)
                elif c == "j": place(jb, jingle() * en, at, wrap=False)
            if b % 2 == 0: place(jb, jingle(0.06) * en, t0 + E, wrap=False)
        else:   # fill bars: four different fills
            place(percb, dum(0.5) * en, t0, wrap=False)
            kind = (b // 4) % 4
            if kind == 0:
                for k in range(6): place(percb, tak(0.16 + 0.03 * k) * en, t0 + 3 * E + k * E / 2, wrap=False)
            elif kind == 1:
                for k in range(3): place(percb, dum(0.3 + 0.08 * k) * en, t0 + (3 + k) * E, wrap=False)
            elif kind == 2:
                for k in range(9): place(percb if k % 3 else jb, (tak(0.12 + 0.02 * k) if k % 3 else jingle(0.1)) * en, t0 + 1.5 * E + k * E / 2, wrap=False)
            else:
                place(percb, tak(0.3) * en, t0 + 2 * E, wrap=False); place(percb, dum(0.4) * en, t0 + 3 * E, wrap=False)
                for k in range(4): place(percb, tak(0.18 + 0.04 * k) * en, t0 + 4 * E + k * E / 2, wrap=False)
    # tails that run past the loop end are crossfaded onto the start (fade-out), never hard-wrapped
    def fold(buf):
        x = buf[:N].copy(); tail = buf[N:]; fo = np.linspace(1, 0, len(tail)) ** 2
        x[:len(tail)] += tail * fo; return x
    san = fold(sanb); perc = fold(percb); jing = fold(jb)
    # Light stereo: santur slightly right (+ Haas 11 ms on the left), jingle slightly left, lead centre
    # with a 7 ms Haas widening, bass/drums centre. np.roll keeps it loop-circular.
    h1, h2 = int(0.011 * SR), int(0.007 * SR)
    Lc = lead * 0.95 + bs + perc + np.roll(san, h1) * 0.75 + jing * 0.9
    Rc = np.roll(lead, h2) * 0.95 + bs + perc + san * 0.95 + jing * 0.6
    # master dynamics: the drop is quieter, the second-pass build swells back up (smoothed per bar)
    gb = np.array([0.72 if energy(b) < 0.5 else 0.8 + 0.2 * min(1, energy(b)) for b in range(nb)])
    env = lowpass(np.repeat(gb, int(round(6 * E * SR)))[:N], 2.0)
    env = np.concatenate([env, np.full(N - len(env), gb[-1])]) if len(env) < N else env
    env = lowpass(np.concatenate([env, env]), 2.0)[N:]          # circular smoothing
    st = np.stack([Lc * env, Rc * env], 1)
    st = np.stack([reverb_loop(st[:, 0]), reverb_loop(np.roll(st[:, 1], 37))], 1)
    st[:, 1] = np.roll(st[:, 1], -37)
    st = st - 0.25 * np.stack([lowpass(st[:, 0], 35), lowpass(st[:, 1], 35)], 1)   # rumble trim
    save("music", st, q=4)
    return st, L

def cork_pop():
    """v0.5.2 cork blaster: original ~120 ms cork pop. A sharp pitch-dropping click (the cork
    leaving the neck), a quick resonant "thoop" (a bottle-like cavity mode sweeping down from
    ~700 to ~260 Hz with a fast decay) and a tiny hiss of escaping air."""
    n = int(0.12 * SR); t = np.arange(n) / SR
    # click: 3 ms burst of a fast downward sweep 3.2 kHz -> 900 Hz
    fc = 900 + 2300 * np.exp(-t * 900)
    click = np.sin(2 * np.pi * np.cumsum(fc) / SR) * np.exp(-t * 1100)
    # thoop: resonant body, pitch falls quickly then settles; a 2nd partial gives the hollow tone
    fb = 260 + 440 * np.exp(-t * 55)
    ph = 2 * np.pi * np.cumsum(fb) / SR
    benv = np.minimum(1, t / 0.0015) * np.exp(-t * 38)
    body = (np.sin(ph) + 0.28 * np.sin(2.02 * ph) + 0.08 * np.sin(3.1 * ph)) * benv
    # air: band-passed noise (1.5-6 kHz), very short, slightly delayed
    air = rng.standard_normal(n); air = lowpass(air - lowpass(air, 1500), 6000)
    aenv = np.clip((t - 0.004) / 0.006, 0, 1) * np.exp(-np.maximum(t - 0.004, 0) * 60)
    x = 0.45 * click + 0.9 * lowpass(body, 3500) + 0.14 * air * aenv
    x[-int(0.01 * SR):] *= np.linspace(1, 0, int(0.01 * SR))   # clean tail
    save("cork_pop", x)

if __name__ == "__main__":
    # v0.1.3: the synthesized music is retired (owner did not like it). music.ogg now comes from
    # tools/folk_music.py (CC0 instrument samples). The old synth music is kept only on request:
    #   python3 tools/synth.py old-music
    if "old-music" in sys.argv[1:]:
        x, L = music()
        print("old synth music seconds", round(L, 2))
    elif "cork" in sys.argv[1:]:
        cork_pop()   # v0.5.2: only the new cork pop, leaves the other SFX untouched
    else:
        sfx()
        cork_pop()
