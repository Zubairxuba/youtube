"""Original score for "Never Let Ten Fingers Point At You": synthesized (numpy), nothing to copyright-claim.
Run: python score.py -> final/score.wav + final/score.mp3. A low drone that rises with the count, a pulse under every lock/hit
in events.json, a thinner bed for the Counter scenes, and a warm major chord on the ending.  Hits are read from events.json."""
import json
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).resolve().parent
SR = 44100
END = json.loads((HERE / "shots.json").read_text())[-1]["end"]
EV = {e["id"]: e["frame"] / 30 for e in json.loads((HERE / "events.json").read_text())}
N = int(END * SR)
t = np.arange(N) / SR
rise = np.clip(t / (EV["ten21"] + 1), 0, 1)
x = 0.10 * np.sin(2 * np.pi * 55 * t) * (0.5 + 0.5 * rise) + 0.05 * np.sin(2 * np.pi * 82.4 * t + 0.4 * np.sin(2 * np.pi * 0.2 * t)) * rise
x *= np.where(t > EV["break34"], np.clip(1 - (t - EV["break34"]) / 3, 0.15, 1), 1)
def hit(at, f=70, amp=0.5, dec=6):
    i = int(at * SR); tt = np.arange(min(int(1.2 * SR), N - i)) / SR
    x[i:i + len(tt)] += amp * np.sin(2 * np.pi * f * tt * np.exp(-tt * 3)) * np.exp(-tt * dec)
for k, f, a in [("lock3", 90, 0.35), ("lock4", 90, 0.35), ("tap8", 110, 0.3), ("clang9", 140, 0.45), ("scare17", 48, 0.9), ("lock19", 90, 0.4),
                ("swing20", 100, 0.4), ("ten21", 52, 0.8), ("hit27", 70, 0.55), ("hit29", 70, 0.55), ("take30", 80, 0.5), ("shake32", 130, 0.3), ("fall33", 60, 0.5)]:
    hit(EV[k], f, a)
for k in ("open",):
    hit(EV[k], 60, 0.6)
i0 = int(EV["end_swell"] * SR); tt = np.arange(N - i0) / SR   # warm major chord: C E G
env = np.clip(tt / 1.5, 0, 1) * np.clip((END - EV["end_swell"] - tt) / 0.8, 0, 1)
x[i0:] += 0.12 * env * (np.sin(2 * np.pi * 261.6 * tt) + np.sin(2 * np.pi * 329.6 * tt) + np.sin(2 * np.pi * 392 * tt)) / 3
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
import subprocess; subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
