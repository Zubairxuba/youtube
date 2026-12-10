"""Original score for "Keep Shoveling": synthesized (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
A soft shovel-scrape pulse with sparse minor bells, a low drone while the giant digs, a hush while the town stands still, warm major bells when the sun comes out."""
import json, subprocess
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).resolve().parent
SR = 44100
END = json.loads((HERE / "shots.json").read_text())[-1]["end"]
E = {e["id"]: (e["frame"] - 1) / 30 for e in json.loads((HERE / "events.json").read_text())}
N = int(END * SR)
x = np.zeros(N)
rng = np.random.default_rng(5)
midi = lambda m: 440 * 2 ** ((m - 69) / 12)  # noqa: E731


def add(at, sig):
    i = int(at * SR)
    if 0 <= i < N: x[i:i + len(sig)] += sig[:N - i]


def brush(at, amp):
    n = int(0.32 * SR); tt = np.arange(n) / SR
    noise = rng.standard_normal(n)
    noise = np.convolve(noise, np.ones(40) / 40, mode="same")  # soft, low-passed
    add(at, amp * noise * np.sin(np.pi * tt / 0.32) ** 2)


def bell(at, f, amp, dec=3.2, length=2.2):
    tt = np.arange(int(length * SR)) / SR
    add(at, amp * (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2.76 * f * tt) * np.exp(-tt * 4)) * np.exp(-tt * dec))


t = 0.2
while t < E["still13"] - 0.3:
    brush(t, 0.55 if int(t / 0.64) % 2 == 0 else 0.4)
    t += 0.64
MIN = [57, 60, 64, 60, 57, 55, 60, 64]
k, at = 0, 1.4
while at < E["still13"] - 0.3:
    bell(at, midi(MIN[k % len(MIN)] + 12), 0.07 if k % 2 == 0 else 0.05)
    at += 2.6 if at < E["giant7"] else 1.7
    k += 1
d0, d1 = E["giant7"], E["leaned14"] + 0.8   # low drone while the giant digs
tt = np.arange(int((d1 - d0) * SR)) / SR
env = np.clip(tt / 3, 0, 1) * np.clip((d1 - d0 - tt) / 1.2, 0, 1)
add(d0, 0.16 * env * (np.sin(2 * np.pi * 55 * tt) + 0.5 * np.sin(2 * np.pi * 82.4 * tt)))
MAJ = [0, 4, 7, 12, 7, 4, 9, 12, 16, 12, 9, 7]
k, at = 0, E["sun15"] + 0.1
while at < E["end_swell"] - 0.05:
    bell(at, midi(72 + MAJ[k % len(MAJ)]), 0.09 if k % 3 == 0 else 0.065)
    at += 0.6; k += 1
for m_ in (72, 76, 79, 84):
    bell(E["end_swell"], midi(m_), 0.09, 0.9, END - E["end_swell"])
tt = np.arange(N) / SR
x *= np.clip((END - tt) / 0.6, 0, 1)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
