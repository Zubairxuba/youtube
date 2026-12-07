"""Original score for "Every Kid In This Town Has A Receipt": synthesized (numpy). Run: python score.py -> final/score.wav + .mp3.
A tense low pulse that quickens toward the countdown (ticks 31-32), a held silence at the stamp, a soft minor chord at the walk out."""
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
T0, TC, TS, TE = 0.0, EV["lift23"], EV["tick31_0"], EV["stamp34"]
# drone: grows from the first clerk beep to the stamp
grow = np.clip((t - T0) / max(1, TS - T0), 0.25, 1)
x += (0.10 * np.sin(2 * np.pi * 55 * t) + 0.04 * np.sin(2 * np.pi * 82.4 * t + 0.4 * np.sin(2 * np.pi * 0.3 * t))) * grow * win(T0, TE, 0.6)
# pulse that speeds up toward the countdown
at = max(EV["beep1"], 1.0)
while at < TS:
    i = int(at * SR); tt = np.arange(min(int(0.5 * SR), N - i)) / SR
    x[i:i + len(tt)] += 0.06 * np.sin(2 * np.pi * 220 * tt) * np.exp(-tt * 9)
    at += max(0.45, 1.3 - 0.85 * (at - T0) / max(1, TS - T0))
def hit(a, f=70, amp=0.5, dec=6):
    i = int(a * SR); tt = np.arange(min(int(1.2 * SR), N - i)) / SR
    x[i:i + len(tt)] += amp * np.sin(2 * np.pi * f * tt * np.exp(-tt * 3)) * np.exp(-tt * dec)
for k, f, a in [("lift23", 70, 0.55), ("slam25", 60, 0.5), ("land28", 50, 0.6), ("count31", 60, 0.6), ("drop35", 44, 0.9)]:
    hit(EV[k], f, a)
def chord(a, b, notes, amp):
    global x
    x += amp * win(a, b, 0.8) * sum(np.sin(2 * np.pi * f * t) for f in notes) / len(notes)
chord(EV["drop35"] + 0.2, END, (220.0, 261.6, 329.6), 0.12)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
