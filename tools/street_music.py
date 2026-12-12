"""Original upbeat 'street runner' loop for Naghi Mamooli (owner asked for something in the mood of
endless-runner phone games). 108 bpm, E minor, swung boom-bap drums, rubbery bass, marimba plucks and
a whistle lead. Every note and sound is made here by code: no samples, no one else's melody.
Usage: python3 tools/street_music.py out.wav"""
import sys, numpy as np

SR = 44100
BPM = 108.0
BEAT = 60.0 / BPM
STEP = BEAT / 4.0
SWING = 0.18   # off 16ths pushed late
BARS = 32
N = int(round(BARS * 4 * BEAT * SR))
L = np.zeros(N); R = np.zeros(N)
rng = np.random.default_rng(7)

def t_of(bar, step):   # step: 0..15 sixteenths in a bar
    s = bar * 16 + step
    t = s * STEP
    if step % 2 == 1:
        t += SWING * STEP
    return t

def add(sig, t, pan=0.0, gain=1.0):
    i = int(t * SR) % N
    sig = sig * gain
    n = len(sig)
    for (buf, g) in ((L, 1.0 - max(pan, 0)), (R, 1.0 + min(pan, 0))):
        end = i + n
        if end <= N:
            buf[i:end] += sig * g
        else:   # wrap: seamless loop
            k = N - i
            buf[i:] += sig[:k] * g
            buf[:n - k] += sig[k:] * g

def env(n, a, d):
    e = np.exp(-np.arange(n) / (d * SR))
    ai = int(a * SR)
    if ai > 0:
        e[:ai] *= np.linspace(0, 1, ai)
    return e

def hz(m):
    return 440.0 * 2 ** ((m - 69) / 12.0)

def kick():
    n = int(0.35 * SR); t = np.arange(n) / SR
    f = 50 + 110 * np.exp(-t * 28)
    ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) * np.exp(-t * 9) * 0.95 + rng.normal(0, 1, n) * np.exp(-t * 300) * 0.15

def snare():
    n = int(0.25 * SR); t = np.arange(n) / SR
    nz = rng.normal(0, 1, n)
    nz = np.diff(np.concatenate([[0], nz]))   # brighter
    body = np.sin(2 * np.pi * 190 * t) * np.exp(-t * 25)
    clap = np.zeros(n)
    for o in (0.0, 0.009, 0.019):
        k = int(o * SR); clap[k:] += rng.normal(0, 1, n - k) * np.exp(-np.arange(n - k) / SR * 45)
    return (nz * np.exp(-t * 22) * 0.35 + body * 0.4 + clap * 0.25) * 0.8

def hat(open_=False):
    n = int((0.18 if open_ else 0.05) * SR); t = np.arange(n) / SR
    nz = np.diff(np.concatenate([[0], np.diff(np.concatenate([[0], rng.normal(0, 1, n)]))]))
    return nz * np.exp(-t * (14 if open_ else 70)) * 0.09

def bass(m, dur):
    n = int(dur * SR); t = np.arange(n) / SR
    f = hz(m)
    ph = 2 * np.pi * f * t
    s = np.sin(ph) + 0.45 * np.sin(2 * ph + 0.3 * np.sin(ph)) + 0.2 * np.sin(3 * ph)
    e = env(n, 0.004, 0.22) * 0.8 + 0.2
    e[-int(0.02 * SR):] *= np.linspace(1, 0, int(0.02 * SR))
    return s * e * 0.32

def marimba(m, dur=0.4):
    n = int(dur * SR); t = np.arange(n) / SR
    f = hz(m)
    s = np.sin(2 * np.pi * f * t) * np.exp(-t * 9) + 0.35 * np.sin(2 * np.pi * f * 3.98 * t) * np.exp(-t * 30) \
        + 0.15 * np.sin(2 * np.pi * f * 9.9 * t) * np.exp(-t * 60)
    a = int(0.002 * SR); s[:a] *= np.linspace(0, 1, a)
    return s * 0.17

def whistle(m, dur, slide_from=None):
    n = int(dur * SR); t = np.arange(n) / SR
    f = np.full(n, hz(m))
    if slide_from is not None:
        k = min(n, int(0.06 * SR))
        f[:k] = np.linspace(hz(slide_from), hz(m), k)
    vib = 1 + 0.012 * np.sin(2 * np.pi * 5.5 * t) * np.clip((t - 0.12) * 6, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    s = np.sin(ph) + 0.08 * np.sin(2 * ph) + rng.normal(0, 1, n) * 0.025
    e = np.ones(n)
    a = int(0.025 * SR); e[:a] = np.linspace(0, 1, a)
    r = min(n, int(0.06 * SR)); e[-r:] *= np.linspace(1, 0, r)
    return s * e * 0.16

def pad(ms, dur):
    n = int(dur * SR); t = np.arange(n) / SR
    s = np.zeros(n)
    for m in ms:
        for d in (-0.08, 0.08):
            f = hz(m) * 2 ** (d / 12)
            s += 2 * ((f * t) % 1.0) - 1
    s = np.convolve(s, np.ones(24) / 24, mode="same")   # soften
    e = np.ones(n); a = int(0.3 * SR); e[:a] = np.linspace(0, 1, a); e[-a:] *= np.linspace(1, 0, a)
    return s * e * 0.018

# --- harmony: Em  C  G  D  (i VI III VII), one chord a bar
CH = [(52, [64, 67, 71]), (48, [64, 67, 72]), (55, [62, 67, 71]), (50, [62, 66, 69])]
# bass rhythm (16ths): root/oct pattern, bouncy
BASS_PAT = [(0, 0, 3), (3, 12, 1), (6, 0, 2), (8, 7, 2), (10, 0, 1), (11, 12, 1), (14, 10, 2)]
# marimba arpeggio offsets per 16th (index into chord tones, -1 = rest)
ARP = [0, -1, 1, 2, -1, 1, 0, -1, 2, -1, 1, 0, -1, 2, 1, -1]

# whistle hook: (bar_in_4, step, midi, len_in_16ths)  - an original tune
HOOK_A = [(0, 0, 76, 2), (0, 2, 79, 2), (0, 4, 76, 1), (0, 6, 74, 2), (0, 8, 71, 4), (0, 13, 74, 1), (0, 14, 76, 2),
          (1, 0, 79, 3), (1, 3, 76, 1), (1, 4, 74, 2), (1, 6, 72, 2), (1, 8, 71, 6),
          (2, 0, 74, 2), (2, 2, 79, 2), (2, 4, 83, 3), (2, 8, 81, 2), (2, 10, 79, 2), (2, 12, 78, 4),
          (3, 0, 76, 2), (3, 2, 78, 1), (3, 4, 79, 2), (3, 6, 81, 2), (3, 8, 78, 6), (3, 14, 74, 2)]
HOOK_B = [(0, 0, 83, 3), (0, 3, 81, 1), (0, 4, 79, 2), (0, 6, 76, 2), (0, 8, 79, 2), (0, 10, 76, 2), (0, 12, 74, 4),
          (1, 0, 76, 4), (1, 4, 72, 2), (1, 6, 74, 2), (1, 8, 76, 6),
          (2, 0, 79, 3), (2, 3, 81, 1), (2, 4, 83, 2), (2, 6, 86, 2), (2, 8, 83, 4), (2, 12, 79, 4),
          (3, 0, 78, 2), (3, 2, 79, 2), (3, 4, 81, 4), (3, 8, 78, 4), (3, 12, 76, 4)]

for bar in range(BARS):
    sec = bar // 8          # 0 intro-groove, 1 hook A, 2 hook B, 3 hook A + full
    root, tones = CH[bar % 4]
    # drums
    full = sec > 0 or bar >= 4
    for st in range(16):
        t = t_of(bar, st)
        if st in (0, 10) or (st == 7 and bar % 2 == 1) or (st == 3 and sec == 2):
            add(kick(), t, gain=1.0)
        if full and st in (4, 12):
            add(snare(), t, pan=0.05)
        if st % 2 == 0 or (sec >= 1 and st % 4 == 3):
            add(hat(open_=(st == 14 and bar % 2 == 0)), t, pan=0.3, gain=1.0 if st % 4 == 0 else 0.7)
    if bar % 8 == 7:   # fill: snare roll at the end of each section
        for st in (13, 14, 15):
            add(snare(), t_of(bar, st), gain=0.45 + 0.15 * (st - 13))
    # bass
    if bar >= 2:
        for (st, off, ln) in BASS_PAT:
            add(bass(root - 12 + off + 12, ln * STEP * 0.92), t_of(bar, st), gain=1.0)
    # marimba
    for st, k in enumerate(ARP):
        if k >= 0:
            add(marimba(tones[k] + (12 if sec == 2 and st % 4 == 0 else 0)), t_of(bar, st), pan=-0.35 if st % 2 else 0.25)
    # pad
    if sec >= 1:
        add(pad(tones, 4 * BEAT), t_of(bar, 0), gain=1.0)
    # whistle lead
    if sec in (1, 2, 3):
        hook = HOOK_B if sec == 2 else HOOK_A
        prev = None
        for (b4, st, m, ln) in hook:
            if b4 == bar % 4:
                add(whistle(m, ln * STEP * 0.95, slide_from=(m - 2 if ln >= 4 else None)), t_of(bar, st), pan=-0.1)
        if sec == 3:   # an octave-down double for the last section
            for (b4, st, m, ln) in hook:
                if b4 == bar % 4:
                    add(whistle(m - 12, ln * STEP * 0.95), t_of(bar, st), pan=0.2, gain=0.45)

mix = np.stack([L, R], 1)
# gentle bus compression + limiter
peak = np.max(np.abs(mix))
mix = np.tanh(mix / peak * 1.6) / np.tanh(1.6) * 0.89
import wave
pcm = (mix * 32767).astype("<i2")
with wave.open(sys.argv[1], "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
print("seconds", N / SR)
