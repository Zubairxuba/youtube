"""Original score for "Whoever Is Ignored All Day Gets Erased": synthesized (numpy). Run: python score.py -> final/score.wav + .mp3.
A thin lonely pulse under the school day, a low drone that grows to the doorway, silence before the answer, warm chords after the crack,
then the drone returns under the second crumb. Hits are read from events.json."""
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
# drone: opening, then growing from the chalk snapping shut to Mia's silence
x += 0.09 * np.sin(2 * np.pi * 55 * t) * win(0, EV["chalk3"] + 6)
grow = np.clip((t - EV["snap8"]) / (EV["door17"] - EV["snap8"]), 0.3, 1)
x += (0.11 * np.sin(2 * np.pi * 49 * t) + 0.05 * np.sin(2 * np.pi * 73.4 * t + 0.5 * np.sin(2 * np.pi * 0.3 * t))) * grow * win(EV["snap8"], EV["beg22"] + 1.2)
# a small plucked pulse (lonely) through the school day
for k, at in enumerate(np.arange(EV["chalk3"], EV["door17"], 0.8)):
    i = int(at * SR); tt = np.arange(min(int(0.7 * SR), N - i)) / SR
    x[i:i + len(tt)] += 0.07 * np.sin(2 * np.pi * (440, 523.3, 415.3, 392)[(k // 2) % 4] * tt) * np.exp(-tt * 7)
def hit(at, f=70, amp=0.5, dec=6):
    i = int(at * SR); tt = np.arange(min(int(1.2 * SR), N - i)) / SR
    x[i:i + len(tt)] += amp * np.sin(2 * np.pi * f * tt * np.exp(-tt * 3)) * np.exp(-tt * dec)
for k, f, a in [("open", 60, 0.6), ("rise4", 55, 0.5), ("snap8", 100, 0.45), ("scream14", 80, 0.4), ("door17", 46, 0.9), ("run18", 90, 0.45),
                ("stop26", 60, 0.5), ("two31", 44, 0.9)]:
    hit(EV[k], f, a)
def chord(a, b, notes, amp):
    global x
    x += amp * win(a, b, 0.8) * sum(np.sin(2 * np.pi * f * t) for f in notes) / len(notes)
chord(EV["crack24"], EV["stop26"], (261.6, 329.6, 392.0), 0.14)
chord(EV["answer28"] - 0.5, EV["two31"] - 2.5, (349.2, 440.0, 523.3), 0.11)
x += 0.12 * np.sin(2 * np.pi * 52 * t) * win(EV["two31"] - 2.5, END, 1.0)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
