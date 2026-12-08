#!/usr/bin/env python3
"""Builds assets/audio/music.ogg (v0.1.3): a Mazandarani-style folk tune played with REAL
instrument samples (all CC0, see assets/audio/LICENSE-music.txt and tools/samples/).

- melody: written for this game in the idiom of the old anonymous Mazandarani melodic types
  (Amiri / Katuli contour, Shur on D with koron E, 6/8 dance metre). It quotes no recorded song.
- lead 1 "laleva": CC0 ney recording (aliaref, Freesound 580759) looped + re-pitched
- lead 2 kamancheh: CC0 spike-fiddle recording (mrsjones, Freesound 365184) looped + re-pitched
- dotar: Karplus-Strong plucked string (two strings, drone + melody root)
- dayereh: CC0 frame drum hits (cabled_mess 345636, HarpDave 518943, subax 548258)
Output: 44.1 kHz stereo, seamless loop (everything wraps circularly, reverb included),
high-passed so the phone speaker does not boom, peak <= 0.85, Vorbis q4.
Usage: python3 tools/folk_music.py   (numpy + scipy + ffmpeg)
"""
import os, subprocess
import numpy as np
import scipy.io.wavfile as wav
from scipy.signal import butter, sosfilt, sosfiltfilt

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
SMP = os.path.join(HERE, "samples")
OUT = os.path.join(HERE, "..", "assets", "audio", "music.ogg")
rng = np.random.default_rng(1403)

BPM = 92.0                       # dotted quarter
EIGHTH = 60.0 / BPM / 3.0
BAR = EIGHTH * 6
D4 = 293.66
SCALE = [0, 150, 300, 500, 700, 800, 1000]   # Shur on D: D, E-koron, F, G, A, Bb, C


def hz(deg):
    o, d = divmod(deg, 7)
    return D4 * 2 ** ((SCALE[d] + 1200 * o) / 1200.0)


def load(name):
    sr, x = wav.read(os.path.join(SMP, name + ".wav"))
    x = x.astype(np.float64) / 32768.0
    if x.ndim > 1:
        x = x.mean(axis=1)
    return x


def f0_of(x):
    x = x - x.mean()
    c = np.fft.irfft(np.abs(np.fft.rfft(x * np.hanning(len(x)), 2 * len(x))) ** 2)[: len(x)]
    lo, hi = SR // 1000, SR // 150
    i = lo + int(np.argmax(c[lo:hi]))
    a, b, cc = c[i - 1], c[i], c[i + 1]
    return SR / (i + 0.5 * (a - cc) / (a - 2 * b + cc))


class Looped:
    """A sustained sample: the steadiest part is cut to a whole number of periods and
    crossfaded into a seamless loop, so it can be held and re-pitched for any length."""

    def __init__(self, name):
        x = load(name)
        x = x / (np.sqrt((x[len(x) // 4: 3 * len(x) // 4] ** 2).mean()) + 1e-9) * 0.2
        self.f0 = f0_of(x[len(x) // 4: len(x) // 4 + 4096])
        per = SR / self.f0
        n = int(round(int(len(x) * 0.7 / per) * per))
        st = (len(x) - n) // 2
        core = x[st: st + n].copy()
        xf = min(int(0.04 * SR), n // 3)
        fade = np.linspace(0, 1, xf)
        core[:xf] = core[:xf] * fade + x[st + n: st + n + xf] * (1 - fade) if st + n + xf <= len(x) else core[:xf]
        self.loop = core
        self.attack = x[: st]

    def render(self, freq_curve):
        """freq_curve: target Hz per output sample."""
        ratio = freq_curve / self.f0
        pos = np.cumsum(ratio)
        L = len(self.loop)
        idx = np.mod(pos, L)
        i0 = idx.astype(int)
        fr = idx - i0
        return self.loop[i0] * (1 - fr) + self.loop[(i0 + 1) % L] * fr


KAM = [Looped("kam_299"), Looped("kam_392"), Looped("kam_466")]
NEY = [Looped("ney_493"), Looped("ney_656")]
HITS = {k: load(k) for k in ("dum", "dum2", "tak", "tak2", "tak3", "slap")}
for k in HITS:
    h = HITS[k]
    HITS[k] = h / (np.abs(h).max() + 1e-9)
    env = np.ones(len(h))
    env[-int(0.05 * SR):] = np.linspace(1, 0, int(0.05 * SR))
    HITS[k] *= env


def nearest(bank, f):
    return min(bank, key=lambda s: abs(np.log2(f / s.f0)))


TOTAL_BARS = 48
N = int(round(TOTAL_BARS * BAR * SR))
mixL = np.zeros(N)
mixR = np.zeros(N)


def add(sig, t0, gain, pan):
    """Adds sig at t0 seconds, wrapping around the loop end (circular = seamless seam)."""
    s0 = int(round(t0 * SR)) % N
    idx = (np.arange(len(sig)) + s0) % N
    l = np.cos((pan + 1) * np.pi / 4) * gain
    r = np.sin((pan + 1) * np.pi / 4) * gain
    np.add.at(mixL, idx, sig * l)
    np.add.at(mixR, idx, sig * r)


def lead_note(bank, f, prev_f, dur, vib_c, vib_hz, glide, att, rel):
    n = int((dur + rel) * SR)
    t = np.arange(n) / SR
    fc = np.full(n, f)
    if prev_f:
        g = int(glide * SR)
        if g > 0:
            g = min(g, n)
            fc[:g] = prev_f * (f / prev_f) ** (np.linspace(0, 1, g) ** 0.6)
    depth = vib_c * np.clip((t - 0.12) / 0.25, 0, 1)
    fc = fc * 2 ** (depth * np.sin(2 * np.pi * vib_hz * t + rng.uniform(0, 6)) / 1200.0)
    sig = nearest(bank, f).render(fc)
    env = np.ones(n)
    a = int(att * SR)
    env[:a] = np.linspace(0, 1, a) ** 1.5
    r = int(rel * SR)
    env[-r:] *= np.linspace(1, 0, r) ** 2
    sw = 1 + 0.12 * np.sin(np.pi * np.clip(t / max(dur, 0.05), 0, 1))  # bow / breath swell
    return sig * env * sw


def play_line(bank, notes, t0, gain, pan, oct_shift=0, kind="kam", ornament=True):
    t = t0
    prev = None
    for deg, n8 in notes:
        dur = n8 * EIGHTH
        if deg is None:
            t += dur
            prev = None
            continue
        f = hz(deg + 7 * oct_shift)
        if kind == "kam":
            s = lead_note(bank, f, prev, dur, 16, 5.6, 0.05, 0.035, 0.12)
        else:
            s = lead_note(bank, f, prev, dur, 10, 5.0, 0.03, 0.02, 0.08)
            if ornament and n8 >= 2:  # laleva grace note from above (tekyeh)
                g = lead_note(bank, f * 2 ** (150 / 1200), None, 0.06, 0, 5, 0, 0.005, 0.02)
                add(g, t - 0.03, gain * 0.55, pan)
        add(s, t, gain, pan)
        prev = f
        t += dur


def pluck(f, dur, bright=0.5):
    n = int((dur + 0.6) * SR)
    p = int(SR / f)
    buf = rng.uniform(-1, 1, p)
    buf = sosfilt(butter(1, 1500 + 3500 * bright, fs=SR, output="sos"), buf)
    out = np.zeros(n)
    y = np.concatenate([buf, np.zeros(n)])
    for i in range(p, n + p):
        y[i] = 0.996 * 0.5 * (y[i - p] + y[i - p - 1 if i - p - 1 >= 0 else 0])
    out = y[p: n + p]
    body = sosfilt(butter(2, [180, 3000], btype="band", fs=SR, output="sos"), out)
    return (0.6 * out + 0.8 * body) * np.exp(-np.arange(n) / SR * 2.2)


PLK = {}


def dotar(deg, t, gain, pan, dur=0.9):
    key = (deg, round(dur, 2))
    if key not in PLK:
        PLK[key] = pluck(hz(deg), dur)
    add(PLK[key], t, gain, pan)


def hit(name, t, gain, pan):
    add(HITS[name], t, gain, pan)


# ---------------- the tune (degrees: 0 = D4, 7 = D5; None = rest; lengths in eighths)
A = [[(4, 3), (3, 1), (2, 1), (3, 1)], [(4, 2), (5, 1), (4, 1), (3, 1), (2, 1)],
     [(3, 3), (2, 1), (1, 1), (2, 1)], [(0, 6)],
     [(2, 2), (3, 1), (4, 2), (5, 1)], [(6, 2), (5, 1), (4, 2), (3, 1)],
     [(4, 3), (3, 1), (2, 1), (1, 1)], [(0, 5), (-1, 1)]]
B = [[(7, 3), (6, 1), (5, 1), (6, 1)], [(7, 2), (8, 1), (7, 2), (6, 1)],
     [(5, 2), (4, 1), (5, 2), (6, 1)], [(4, 6)],
     [(3, 2), (4, 1), (5, 2), (4, 1)], [(3, 2), (2, 1), (3, 2), (4, 1)],
     [(2, 3), (1, 1), (0, 1), (1, 1)], [(0, 6)]]
C = [[(4, 1), (4, 1), (3, 1), (4, 3)], [(None, 6)], [(5, 1), (5, 1), (4, 1), (5, 3)], [(None, 6)],
     [(7, 1), (6, 1), (5, 1), (4, 1), (3, 1), (2, 1)], [(3, 3), (4, 3)],
     [(2, 2), (1, 1), (2, 2), (1, 1)], [(0, 6)]]
# answers of the kamancheh in the C section (call and response)
C_ANS = [[(None, 6)], [(4, 1), (3, 1), (2, 1), (3, 3)], [(None, 6)], [(5, 1), (4, 1), (3, 1), (4, 3)],
         [(None, 6)], [(None, 6)], [(None, 6)], [(None, 6)]]
INTRO = [[(0, 6)], [(4, 6)], [(5, 3), (4, 3)], [(3, 3), (2, 1), (1, 1), (0, 1)]]
OUTRO = [[(0, 6)], [(None, 6)], [(4, 3), (3, 3)], [(2, 2), (1, 1), (0, 2), (-1, 1)]]


def flat(bars):
    return [n for b in bars for n in b]


# form: intro 4 | A laleva 8 | A kamancheh 8 | B both 8 | C call/response 8 | A tutti 8 | outro 4
sec = {"intro": 0, "A1": 4, "A2": 12, "B": 20, "C": 28, "A3": 36, "outro": 44}
bt = lambda b: b * BAR

play_line(KAM, flat(INTRO), bt(sec["intro"]), 0.30, -0.15, kind="kam")
play_line(NEY, flat(A), bt(sec["A1"]), 0.30, 0.2, oct_shift=1, kind="ney")
play_line(KAM, flat(A), bt(sec["A2"]), 0.34, -0.15, kind="kam")
play_line(NEY, [(d, n) if i % 3 == 0 else (None, n) for i, (d, n) in enumerate(flat(A))], bt(sec["A2"]), 0.12, 0.35, oct_shift=1, kind="ney")
play_line(NEY, flat(B), bt(sec["B"]), 0.26, 0.2, kind="ney")
play_line(KAM, flat(B), bt(sec["B"]) + 0.012, 0.24, -0.2, oct_shift=0, kind="kam")
play_line(NEY, flat(C), bt(sec["C"]), 0.30, 0.25, kind="ney")
play_line(KAM, flat(C_ANS), bt(sec["C"]), 0.34, -0.2, kind="kam")
play_line(NEY, flat(A), bt(sec["A3"]), 0.24, 0.2, kind="ney")
play_line(KAM, flat(A), bt(sec["A3"]) + 0.01, 0.26, -0.2, kind="kam")
play_line(KAM, flat(OUTRO), bt(sec["outro"]), 0.28, -0.1, kind="kam")

# dotar: drone D/A in 6/8 (root on 1, fifth on 3, octave on 4, fifth on 6); G/C where the tune sits there
ROOT = {}
for b in range(TOTAL_BARS):
    ROOT[b] = -7  # D3
for s in ("A1", "A2", "A3"):
    ROOT[sec[s] + 5] = -4   # G3 under bar 6
for b in (sec["B"] + 2, sec["B"] + 3):
    ROOT[b] = -3            # A3
for b in range(TOTAL_BARS):
    t = bt(b)
    r = ROOT[b]
    soft = 0.6 if b < 4 or b >= 44 else 1.0
    dotar(r, t, 0.22 * soft, -0.35)
    dotar(r + 4, t + 2 * EIGHTH, 0.13 * soft, -0.3)
    dotar(r + 7, t + 3 * EIGHTH, 0.16 * soft, -0.3)
    dotar(r + 4, t + 5 * EIGHTH, 0.12 * soft, -0.3)
    if b % 2 == 1 and soft == 1.0:
        dotar(r + 7, t + 4 * EIGHTH, 0.08, -0.25, 0.4)

# dayereh: dum on 1 and 4, tak on 3, 5, 6; fills every 8th bar; quieter in intro/outro and C half-time
for b in range(TOTAL_BARS):
    t = bt(b)
    lvl = 0.7 if (b < 4 or b >= 44) else 1.0
    hit("dum", t, 0.55 * lvl, 0.0)
    hit("tak", t + 2 * EIGHTH, 0.16 * lvl, 0.15)
    hit("dum2" if b % 4 == 3 else "dum", t + 3 * EIGHTH, 0.42 * lvl, 0.0)
    hit("tak2", t + 4 * EIGHTH, 0.12 * lvl, 0.2)
    hit("tak3", t + 5 * EIGHTH, 0.13 * lvl, 0.2)
    if b % 8 == 7 and lvl == 1.0:   # fill: rolls of taks into the next phrase
        for k in range(6):
            hit("tak" if k % 2 else "tak2", t + 3 * EIGHTH + k * EIGHTH / 2, 0.12 + 0.02 * k, 0.1 * (k % 3 - 1))
        hit("slap", t + 5.5 * EIGHTH, 0.22, -0.1)

# ---------------- mix: circular reverb, phone-friendly EQ, peak normalisation
mix = np.stack([mixL, mixR])
ir_n = int(1.6 * SR)
t = np.arange(ir_n) / SR
for ch in range(2):
    ir = rng.standard_normal(ir_n) * np.exp(-t / 0.42)
    ir = sosfilt(butter(1, 4000, fs=SR, output="sos"), ir)
    ir /= np.sqrt((ir ** 2).sum())
    irp = np.zeros(N)
    irp[:ir_n] = ir
    wet = np.real(np.fft.ifft(np.fft.fft(mix[ch]) * np.fft.fft(irp)))  # circular: tail wraps
    mix[ch] = mix[ch] + 0.22 * wet
hp = butter(4, 95, btype="high", fs=SR, output="sos")      # no boom on phone speakers
lp = butter(2, 6000, fs=SR, output="sos")
for ch in range(2):
    ext = np.concatenate([mix[ch][-SR:], mix[ch], mix[ch][:SR]])  # filter around the seam
    ext = sosfiltfilt(lp, sosfiltfilt(hp, ext))
    mix[ch] = ext[SR:-SR]
mix = np.tanh(mix / np.abs(mix).max() * 1.3) / np.tanh(1.3) * 0.82
tmp = OUT + ".wav"
wav.write(tmp, SR, (mix.T * 32767).astype(np.int16))
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", OUT], check=True)
os.remove(tmp)
print("music.ogg", round(N / SR, 2), "s, peak", round(float(np.abs(mix).max()), 3))
