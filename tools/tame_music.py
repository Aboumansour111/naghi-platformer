#!/usr/bin/env python3
"""v0.1.3b music: tools/music_src/music-sporty-demo.ogg (owner-supplied original demo, 144 bpm, D major)
-> assets/audio/music.ogg. Tames the hi-hats for phone speakers (energy above 8 kHz 42% -> 9%) and
removes sub-bass below 75 Hz. All filters run on a circularly padded copy, so the loop stays seamless.
Usage: python3 tools/tame_music.py   (numpy + scipy + ffmpeg)"""
import os, subprocess, numpy as np, scipy.io.wavfile as w
from scipy.signal import butter, sosfiltfilt
H = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(H, "music_src", "music-sporty-demo.ogg")
OUT = os.path.join(H, "..", "assets", "audio", "music.ogg")
tmp = "/tmp/_music_src.wav"
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", SRC, tmp], check=True)
sr, x = w.read(tmp)
x = x.astype(float) / 32768
pad = sr
out = np.zeros_like(x)
for c in range(2):
    e = np.concatenate([x[-pad:, c], x[:, c], x[:pad, c]])
    hi = sosfiltfilt(butter(2, 6500, "high", fs=sr, output="sos"), e)
    e = e - 0.65 * hi                                            # ~ -9 dB above 6.5 kHz
    e = sosfiltfilt(butter(2, 12000, fs=sr, output="sos"), e)
    e = sosfiltfilt(butter(2, 75, "high", fs=sr, output="sos"), e)  # no phone boom
    out[:, c] = e[pad:-pad]
out = out / np.abs(out).max() * 0.82
w.write(tmp, sr, (out * 32767).astype(np.int16))
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", OUT], check=True)
os.remove(tmp)
print("music.ogg", round(len(out) / sr, 2), "s")
