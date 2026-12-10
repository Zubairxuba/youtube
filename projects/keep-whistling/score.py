"""Original score for "Keep Whistling": synthesized (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
A whistled street tune (sine + vibrato) that the lamps dance to, slowing into the lullaby and stopping when they lie down;
a hush, warm morning bells, and one low held whistle when the last lamp leans over the window."""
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


def whistle(at, f, dur, amp):
    tt = np.arange(int(dur * SR)) / SR
    vib = 1 + 0.012 * np.sin(2 * np.pi * 5.5 * tt) * np.clip(tt / 0.15, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    env = np.clip(tt / 0.04, 0, 1) * np.clip((dur - tt) / 0.08, 0, 1)
    add(at, amp * env * (np.sin(ph) + 0.08 * np.sin(2 * ph)))


def bell(at, f, amp, dec=3.2, length=2.2):
    tt = np.arange(int(length * SR)) / SR
    add(at, amp * (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2.76 * f * tt) * np.exp(-tt * 4)) * np.exp(-tt * dec))


TUNE = [(79, 1), (81, 1), (83, 2), (79, 1), (76, 1), (74, 2), (76, 1), (79, 1), (81, 1), (79, 1), (76, 4)]   # a plain G-major street tune
k, at = 0, 0.15
stop = E["lay12"]
while at < stop - 0.2:
    if E["sneeze2"] - 0.05 <= at < E["whistled3"]:            # the sneeze cuts the whistling; it comes back with "whistled"
        at = E["whistled3"]; continue
    beat = 0.26 if at < E["slowest11"] else 0.26 + 0.34 * min(1, (at - E["slowest11"]) / max(0.1, stop - E["slowest11"]))
    if at > E["lullaby11"]: beat = max(beat, 0.38)
    m, n = TUNE[k % len(TUNE)]
    whistle(at, midi(m - (5 if E["fifty4"] <= at < E["turned5"] else 0)), beat * n * 0.92, 0.11 if E["louder7"] <= at < E["lullaby11"] else 0.07)
    at += beat * n; k += 1
MAJ = [0, 4, 7, 12, 7, 4, 9, 12]
k, at = 0, E["morning14"] + 0.1
while at < E["lamp16"] - 0.1:
    bell(at, midi(72 + MAJ[k % len(MAJ)]), 0.07 if k % 3 == 0 else 0.05)
    at += 0.65; k += 1
whistle(E["leans16"], midi(67), END - E["leans16"] - 0.2, 0.06)   # one low held whistle as it leans over the window
tt = np.arange(int((END - E["lamp16"]) * SR)) / SR
add(E["lamp16"], 0.08 * np.clip(tt / 1.5, 0, 1) * np.sin(2 * np.pi * 55 * tt))
tt = np.arange(N) / SR
x *= np.clip((END - tt) / 0.6, 0, 1)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
