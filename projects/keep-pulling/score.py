"""Original score for "Keep Pulling": synthesized (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
A low heartbeat that quickens as the sun grins, bare minor bells over it, silence from the axe to the drop, then a warm major bell tune once the road is cool."""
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
midi = lambda m: 440 * 2 ** ((m - 69) / 12)  # noqa: E731


def add(at, sig):
    i = int(at * SR)
    if 0 <= i < N: x[i:i + len(sig)] += sig[:N - i]


def thump(at, amp):
    tt = np.arange(int(0.5 * SR)) / SR
    add(at, amp * np.sin(2 * np.pi * (48 + 40 * np.exp(-tt * 18)) * tt) * np.exp(-tt * 9))


def bell(at, f, amp, dec=3.2, length=2.2):
    tt = np.arange(int(length * SR)) / SR
    add(at, amp * (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2.76 * f * tt) * np.exp(-tt * 4)) * np.exp(-tt * dec))


# heartbeat: 1.3 s apart, tightening to 0.8 s by "grinning", stopping at the axe
t, gap = 0.4, 1.3
while t < E["swung14"]:
    thump(t, 0.5); thump(t + 0.28, 0.3)
    gap = max(0.8, gap - 0.012) if t > E["scratch2"] else gap
    t += gap
# bare minor bells (A minor) over the first 14 s of trouble, then sparser
MIN = [57, 60, 64, 60, 57, 55, 60, 64]
k, at = 0, 1.0
while at < E["swung14"] - 0.5:
    bell(at, midi(MIN[k % len(MIN)] + 12), 0.07 if k % 2 == 0 else 0.05)
    at += 2.4 if at < E["grinning7"] else 1.6
    k += 1
# warm major bells after the cool-down
MAJ = [0, 4, 7, 12, 7, 4, 9, 12, 16, 12, 9, 7]
k, at = 0, E["cool15"] + 0.2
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
