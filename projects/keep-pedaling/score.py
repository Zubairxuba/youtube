"""Original score for "Keep Pedaling": synthesized (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
Only a thin music box under lines 11-15; nothing under lines 1-10.
"""
import json, subprocess
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).resolve().parent
SR = 44100
shots = json.loads((HERE / "shots.json").read_text())
END = shots[-1]["end"]
E = {e["id"]: (e["frame"] - 1) / 30 for e in json.loads((HERE / "events.json").read_text())}
N = int(END * SR)
t = np.arange(N) / SR
x = np.zeros(N)
midi = lambda m: 440 * 2 ** ((m - 69) / 12)  # noqa: E731


def bell(at, f, amp, dec=3.2, length=2.2):
    i = int(at * SR)
    if i >= N:
        return
    tt = np.arange(min(int(length * SR), N - i)) / SR
    x[i:i + len(tt)] += amp * (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2.76 * f * tt) * np.exp(-tt * 4)) * np.exp(-tt * dec)


def lullaby(a, b, beat, shift=0, amp=0.2, detune=1.0, slow=0.0):
    """3/4, a rocking C major figure (own tune): up, up, down; bar after bar. slow: each bar a little later."""
    tune = [0, 4, 7, 12, 7, 4, 9, 12, 16, 12, 9, 7, 4, 7, 2, 5, 9, 7]
    at, k = a, 0
    while at < b - 0.05:
        m = 60 + shift + tune[k % len(tune)]
        bell(at, midi(m) * (detune if k % 3 == 1 else 1.0), amp * (1.0 if k % 3 == 0 else 0.7))
        if k % 3 == 0:
            bell(at, midi(m - 24), amp * 0.6, 1.6, 2.6)
        at += beat * (1 + slow * k / 12) if slow else beat
        k += 1


def drone(a, b, f, amp, fade=0.8):
    w = np.clip((t - a) / fade, 0, 1) * np.clip((b - t) / fade, 0, 1)
    global x
    x += amp * w * (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 1.06 * t))


def hit(at, f, amp, dec=2.6, length=2.0):
    i = int(at * SR)
    tt = np.arange(max(0, min(int(length * SR), N - i))) / SR
    x[i:i + len(tt)] += amp * np.sin(2 * np.pi * f * tt) * np.exp(-tt * dec)


L11, L13 = shots[10]["start"], shots[12]["start"]
lullaby(L11, E["snatch12"] - 0.15, 0.7, 0, 0.09)                        # thin music box under lines 11-12 only: the climb back
lullaby(L13 + 0.1, E["chew14"] - 0.1, 0.6, -2, 0.08)                    # and while the Mouth turns on them
for m_ in (60, 64, 67, 72):                                             # warm end
    bell(E["end_swell"], midi(m_), 0.1, 0.9, END - E["end_swell"])
x *= np.clip((END - t) / 0.6, 0, 1)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
