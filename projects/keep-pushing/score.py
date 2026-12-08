"""Original score for "Keep Pushing": synthesized (numpy), nothing to claim. Run: python score.py -> final/score.wav + .mp3.
A hauling drum with a slow bass line (everyone pushes together), faster once the logs go down, cut dead at the edge,
a thin high chord while it teeters, then the first warm, still chords when the town lies down."""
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


haul(0.0, L(6), 0.62, 73.4, 0.34)
haul(L(6), L(9), 0.78, 65.4, 0.24)                        # evening: tired
haul(L(9), L(10), 0.46, 82.4, 0.32)
haul(L(10), EV["edge11"] - 0.5, 0.31, 98.0, 0.38)         # flying
chord(L(8), L(9), (155.6, 164.8), 0.10, 0.3)              # the whisper: two notes that rub
chord(EV["edge11"] + 0.2, L(13), (293.7, 370.0, 440.0), 0.13)
chord(L(13), EV["creak15"], (587.3, 622.3), 0.07, 1.2)    # teetering
x += 0.09 * np.sin(2 * np.pi * 49 * t) * win(L(13), EV["creak15"], 1.0)
for at, f, a in [(0.0, 49, 0.6), (EV["eyes2"], 44, 0.55), (EV["fast8"], 41, 0.5), (EV["edge11"], 38, 0.85), (EV["stop15"], 55, 0.7)]:
    hit(at, f, a, 2.6, 2.0)
chord(EV["stop15"], EV["go16"] + 0.4, (261.6, 329.6), 0.08, 0.5)
chord(EV["go16"], L(17), (261.6, 329.6, 392.0), 0.15, 1.0)
chord(L(17), END, (349.2, 440.0, 523.3), 0.15, 1.0)
for k, f in enumerate((523.3, 659.3, 784.0, 1046.5)):
    hit(EV["end_swell"] + k * 0.28, f, 0.12, 1.8, 2.0)
x *= np.clip((END - t) / 0.5, 0, 1)
x = x / max(1e-6, np.abs(x).max()) * 0.8
(HERE / "final").mkdir(exist_ok=True)
sf.write(HERE / "final" / "score.wav", x, SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "final" / "score.wav"), str(HERE / "final" / "score.mp3")], check=True)
print("score", round(END, 1), "s")
