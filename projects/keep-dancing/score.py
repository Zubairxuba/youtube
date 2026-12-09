"""Original score for "Keep Dancing": a synthesized music-box tune (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
The box plays under the whole video at the dancers' tempo, twice as fast from twice10 to slow16, slows to a stop at slow16, is silent until out17, then resumes.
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
x = np.zeros(N)
midi = lambda m: 440 * 2 ** ((m - 69) / 12)  # noqa: E731


def bell(at, f, amp, dec=3.4, length=2.0):
    i = int(at * SR)
    if i >= N: return
    tt = np.arange(min(int(length * SR), N - i)) / SR
    x[i:i + len(tt)] += amp * (np.sin(2 * np.pi * f * tt) + 0.3 * np.sin(2 * np.pi * 2.76 * f * tt) * np.exp(-tt * 4)) * np.exp(-tt * dec)


TUNE = [0, 4, 7, 12, 7, 4, 9, 12, 16, 12, 9, 7, 4, 7, 2, 5, 9, 7]   # own tune, C major
k = 0
def play(a, b, beat, amp, slow=0.0):
    global k
    at, n = a, 0
    while at < b - 0.05:
        m = 72 + TUNE[k % len(TUNE)]
        bell(at, midi(m), amp * (1.0 if k % 3 == 0 else 0.7))
        if k % 3 == 0: bell(at, midi(m - 24), amp * 0.5, 1.8, 2.4)
        at += beat * (1 + slow * n)
        k += 1; n += 1

play(0.3, E["twice10"] + 0.35, 1 / 1.7 * 1.0, 0.09)
play(E["twice10"] + 0.35, E["slow16"] - 0.4, 1 / 3.4 * 1.0, 0.08)
play(E["slow16"] - 0.4, E["slow16"] + 1.1, 0.30, 0.08, slow=0.45)
play(E["out17"] + 0.4, E["end_swell"], 1 / 1.7, 0.09)
for m_ in (72, 76, 79, 84):
    bell(E["end_swell"], midi(m_), 0.09, 0.9, END - E["end_swell"])
t = np.arange(N) / SR
x *= np.clip((END - t) / 0.6, 0, 1)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
