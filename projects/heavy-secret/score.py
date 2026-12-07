"""Original score for "Every Secret Gets Heavier By The Hour": synthesized (numpy). Run: python score.py -> final/score.wav + .mp3.
A slow two-note weight (heavier and lower each time the number goes up), ticking like a scale, silence before the confession,
warm chords when the needle falls to zero, then one low hit when the front step splits."""
import json, subprocess
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).resolve().parent
SR = 44100
END = json.loads((HERE / "shots.json").read_text())[-1]["end"]
EV = {e["id"]: e["frame"] / 30 for e in json.loads((HERE / "events.json").read_text())}
N = int(END * SR)
t = np.arange(N) / SR
x = np.zeros(N)
def win(a, b, fade=0.4): return np.clip((t - a) / fade, 0, 1) * np.clip((b - t) / fade, 0, 1)
def tone(at, f, amp, dec, length=1.2):
    i = int(at * SR); tt = np.arange(max(0, min(int(length * SR), N - i))) / SR
    x[i:i + len(tt)] += amp * np.sin(2 * np.pi * f * tt) * np.exp(-tt * dec)
# the weight: stages follow the number on the scale
STAGES = [(0.0, "thirty7", 65.4, 1.6), ("thirty7", "fifty11", 61.7, 1.4), ("fifty11", "buckle18", 55.0, 1.2),
          ("buckle18", "burst25", 49.0, 0.95), ("burst25", "nine34", 43.7, 0.75)]
for a, b, f, step in STAGES:
    a, b = (EV[a] if isinstance(a, str) else a), EV[b]
    x += 0.07 * np.sin(2 * np.pi * f * t) * win(a, b, 0.5)
    for k, at in enumerate(np.arange(a, b - 0.2, step)):
        tone(at, f * (2 if k % 2 == 0 else 1.78), 0.12, 4)
        tone(at + step / 2, 1400, 0.025, 60, 0.1)   # the scale's tick
for key, f, a in [("open", 58, 0.6), ("face10", 50, 0.6), ("sink12", 70, 0.4), ("two20", 46, 0.7), ("burst25", 44, 0.8), ("drop30", 40, 0.9), ("split39", 38, 1.0)]:
    tone(EV[key], f, a, 3.5)
def chord(a, b, notes, amp):
    global x
    x += amp * win(a, b, 0.7) * sum(np.sin(2 * np.pi * f * t) for f in notes) / len(notes)
chord(EV["light17"], EV["buckle18"] - 0.1, (392.0, 523.3, 659.3), 0.09)
chord(EV["zero36"], EV["split39"] - 1.8, (261.6, 329.6, 392.0), 0.15)
x += 0.11 * np.sin(2 * np.pi * 41 * t) * win(EV["split39"], END, 0.2)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
