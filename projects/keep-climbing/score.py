"""Original score for "Keep Climbing": synthesized (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
A climbing drum, one beat a step, that slows when Grandpa sits, doubles when the town runs, thins to a heartbeat while
they sit, stops dead with the wheels; silence, then the first warm chords for the meadow."""
import json, subprocess
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).resolve().parent
SR = 44100
shots = json.loads((HERE / "shots.json").read_text())
END = shots[-1]["end"]
EV = {e["id"]: (e["frame"] - 1) / 30 for e in json.loads((HERE / "events.json").read_text())}
L = lambda n: shots[n - 1]["start"]  # noqa: E731
N = int(END * SR)
t = np.arange(N) / SR
x = np.zeros(N)
rng = np.random.default_rng(3)


def win(a, b, fade=0.4):
    return np.clip((t - a) / fade, 0, 1) * np.clip((b - t) / fade, 0, 1)


def hit(at, f, amp, dec, length=1.2, click=0.0):
    i = int(at * SR)
    tt = np.arange(max(0, min(int(length * SR), N - i))) / SR
    x[i:i + len(tt)] += amp * (np.sin(2 * np.pi * f * tt) * np.exp(-tt * dec) + click * (rng.random(len(tt)) - 0.5) * np.exp(-tt * 60))


def chord(a, b, notes, amp, fade=0.8):
    global x
    x += amp * win(a, b, fade) * sum(np.sin(2 * np.pi * f * t) + 0.25 * np.sin(4 * np.pi * f * t) for f in notes) / len(notes)


def haul(a, b, beat, root, amp):
    """DUM . dum . : the push, with a bass note that walks up a minor scale."""
    for k, at in enumerate(np.arange(a, b - 0.1, beat)):
        hit(at, 62 if k % 2 == 0 else 92, amp * (1.0 if k % 2 == 0 else 0.55), 9, 0.6, 0.25)
        if k % 2 == 0:
            hit(at, root * [1, 1.122, 1.189, 1.335][(k // 2) % 4], amp * 0.55, 2.2, beat * 2)


haul(0.0, EV["sit4"], 0.60, 73.4, 0.32)
haul(EV["sit4"] + 0.3, EV["yank5"], 1.10, 65.4, 0.22)      # the stair slows
haul(EV["yank5"], L(7), 0.60, 73.4, 0.30)
haul(L(7), L(9), 0.34, 87.3, 0.36)                         # everybody run
haul(L(9), L(11), 0.28, 98.0, 0.38)
haul(L(11), EV["sit12"], 0.36, 87.3, 0.30)
haul(EV["sit12"] + 0.2, EV["cough14"] - 0.3, 0.80, 65.4, 0.24)   # sitting: slower and slower
chord(L(4), EV["yank5"], (220.0, 261.6), 0.07, 1.0)
chord(EV["catch10"], L(11), (587.3, 622.3), 0.07, 0.6)     # two notes that rub
x += 0.09 * np.sin(2 * np.pi * 49 * t) * win(L(9), L(11), 1.0)
for at, f, a in [(0.0, 49, 0.6), (EV["bite6"], 55, 0.6), (EV["fall9"], 44, 0.6), (EV["turn11"], 38, 0.85), (EV["stop14"], 41, 0.8)]:
    hit(at, f, a, 2.6, 2.0)
chord(L(15), EV["meadow15"], (261.6, 329.6), 0.08, 0.8)
chord(EV["meadow15"], L(16), (261.6, 329.6, 392.0), 0.17, 0.5)
chord(L(16), END, (349.2, 440.0, 523.3), 0.15, 1.0)
for k, f in enumerate((523.3, 659.3, 784.0, 1046.5)):
    hit(EV["meadow15"] + k * 0.22, f, 0.12, 1.8, 2.0)
x *= np.clip((END - t) / 0.5, 0, 1)
x *= 1 - win(EV["stop14"] + 1.4, L(15), 0.25)           # silence before line 15
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
