"""Original background score for "Never Wave Back", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
assemble.py audio mixes final/score.wav under the voice automatically (ducked while words are spoken).
For a new story: keep the instruments and the motif, rewrite the sections A-F for your own beats and event ids.

Channel motif: a music-box lullaby in D minor. Here it is the ritual: "Pockets?" (question, ends up on A) / "Pockets." (answer, ends on D).
Every section boundary and hit is read from shots.json / events.json, so the music follows the same clock as the picture.
"""
import json
from pathlib import Path

import numpy as np
import soundfile as sf

HERE = Path(__file__).resolve().parent
SR = 44100
SHOTS = json.loads((HERE / "shots.json").read_text())
EV = {e["id"]: (e["frame"] - 1) / 30 for e in json.loads((HERE / "events.json").read_text())}
END = round(SHOTS[-1]["end"] * 30) / 30
N = int(END * SR)
rng = np.random.default_rng(7)


def line(n):  # start of a script line's shot (s)
    return SHOTS[n - 1]["start"]


def hz(note):  # "D5", "C#4", "Bb3" -> Hz
    names = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
    s = names[note[0]] + (1 if "#" in note else -1 if "b" in note[1:-1] else 0)
    return 440.0 * 2 ** ((s + 12 * (int(note[-1]) + 1) - 69) / 12)


def add(bus, t0, sig):
    i = int(t0 * SR)
    if i >= N:
        return
    sig = sig[: N - i]
    bus[i:i + len(sig)] += sig


def bell(f, amp=0.25, dur=2.6, detune=0.0):
    """Music box tine: bright attack, inharmonic partials, long ring."""
    t = np.arange(int(dur * SR)) / SR
    f = f * (1 + detune)
    x = (np.sin(2 * np.pi * f * t) * np.exp(-t * 2.2)
         + 0.35 * np.sin(2 * np.pi * f * 2.76 * t) * np.exp(-t * 5)
         + 0.18 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 9)
         + 0.08 * np.sin(2 * np.pi * f * 8.9 * t) * np.exp(-t * 16))
    return amp * x * np.minimum(t / 0.003, 1)


def piano(f, amp=0.4, dur=4.0):
    """Soft low piano-ish note for hits."""
    t = np.arange(int(dur * SR)) / SR
    x = sum(np.sin(2 * np.pi * f * k * t) * np.exp(-t * (0.9 + 0.8 * k)) / k for k in range(1, 6))
    return amp * x * np.minimum(t / 0.006, 1)


def pad(notes, dur, amp=0.08, att=2.0, rel=2.0):
    """Slow string-like pad: detuned sines + a little 2nd/3rd harmonic, breathing LFO."""
    t = np.arange(int(dur * SR)) / SR
    x = np.zeros_like(t)
    for n in notes:
        f = hz(n)
        for d in (-0.004, 0.0, 0.0043):
            ph = rng.uniform(0, 6.28)
            x += np.sin(2 * np.pi * f * (1 + d) * t + ph) + 0.25 * np.sin(4 * np.pi * f * (1 + d) * t + ph) + 0.08 * np.sin(6 * np.pi * f * (1 + d) * t)
    x *= (1 + 0.15 * np.sin(2 * np.pi * 0.17 * t)) / (3 * len(notes))
    env = np.minimum(1, t / att) * np.minimum(1, (dur - t) / rel)
    return amp * x * np.clip(env, 0, 1)


def thump(amp=0.35):
    """Low heartbeat-like pulse (D2 + sub), audible on phone speakers through its 2nd harmonic."""
    t = np.arange(int(0.6 * SR)) / SR
    f = 73.4 * (1 + 0.6 * np.exp(-t * 40))
    return amp * (np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.4 * np.sin(4 * np.pi * np.cumsum(f) / SR)) * np.exp(-t * 9) * np.minimum(t / 0.004, 1)


def tension(dur, amp=0.05):
    """Two high tones a semitone apart (E6/F6): beating dread, fades in over the whole span."""
    t = np.arange(int(dur * SR)) / SR
    trem = 0.7 + 0.3 * np.sin(2 * np.pi * 5.5 * t)
    x = (np.sin(2 * np.pi * hz("E6") * t) + np.sin(2 * np.pi * hz("F6") * t)) * trem
    return amp * x * (t / dur) ** 1.5 * np.minimum(1, (dur - t) / 0.08)


def motif(bus, t0, notes, beat=0.5, amp=0.22, detune=0.0):
    for k, (n, b) in enumerate(notes):
        dt = detune * (1 if k % 2 else -1)
        add(bus, t0 + b * beat, bell(hz(n), amp, detune=dt))


# the channel motif: (note, beat)
Q = [("D5", 0), ("A5", 1), ("F5", 2), ("E5", 3), ("D5", 4.5), ("E5", 5), ("F5", 5.5), ("A4", 6.5)]   # "Still on?"
A = [("D5", 0), ("A5", 1), ("F5", 2), ("E5", 3), ("C#5", 4.5), ("E5", 5), ("D5", 6)]               # "Still on."


def reverb(x, secs=2.8, wet=0.35):
    t = np.arange(int(secs * SR)) / SR
    ir = rng.standard_normal(len(t)) * np.exp(-t / 0.7)
    ir = np.convolve(ir, np.ones(24) / 24, mode="same")  # darker tail
    ir /= np.sqrt(np.sum(ir ** 2))
    n = 1 << int(np.ceil(np.log2(len(x) + len(ir))))
    y = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(ir, n), n)[: len(x)]
    return (1 - wet) * x + wet * y * 0.6


def cut(env, a, b, fade=0.05):
    """Silence env between a and b with short fades (a hard horror cut, not a drift)."""
    i, j, f = int(a * SR), int(b * SR), int(fade * SR)
    env[i:j] = 0
    env[max(0, i - f):i] *= np.linspace(1, 0, i - max(0, i - f))
    env[j:j + f] *= np.linspace(0, 1, len(env[j:j + f]))


bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# A. the rule, the wavers, Leo (lines 1-11): bright but wrong music box over a pad
chords = [(0.0, ["D3", "A3", "F4"]), (line(3), ["Bb2", "F3", "D4"]), (line(5), ["G2", "D3", "Bb3"]),
          (line(7), ["D3", "A3", "F4"]), (line(9), ["F3", "C4", "A4"]), (line(10), ["C3", "G3", "E4"])]
for k, (t0, notes) in enumerate(chords):
    t1 = chords[k + 1][0] if k + 1 < len(chords) else line(12)
    add(bus, t0, pad(notes, t1 - t0 + 1.5, 0.065 if k else 0.055, att=1.2 if k else 2.0))
motif(bus, 0.4, Q, beat=0.55)                      # Leo waving at the lens
add(dry, EV["wave_back"], piano(hz("D2"), 0.25))
motif(bus, line(7) + 0.2, A, beat=0.65, amp=0.16)  # "My big brother Leo"
add(dry, EV["smack"], piano(hz("A1"), 0.2, 2.0))

# B. June, the ritual (lines 12-19): the motif turns warm (major)
add(bus, line(12), pad(["D3", "F#3", "A3", "D4"], line(20) - line(12) + 1.0, 0.06, att=1.5))
motif(bus, line(12) + 0.3, A, beat=0.5, amp=0.15)
motif(bus, line(18), Q, amp=0.21)                  # "Pockets?"
motif(bus, line(19), A, amp=0.21)                  # "Pockets."

# C. the bus-driver dad, Mrs. Pell, the clues (lines 20-31): detuned single notes, a slow two-note bass
add(bus, line(20), pad(["A2", "E3", "C4"], line(25) - line(20) + 0.8, 0.055, att=1.0))
for n, ln in [("A5", 21), ("F5", 22), ("E5", 23)]:
    add(bus, line(ln) + 0.3, bell(hz(n), 0.16, detune=0.006))
add(dry, EV["fence_smack"], piano(hz("D2"), 0.3, 2.5))
add(bus, line(25), pad(["F2", "C3", "Ab3"], line(32) - line(25) + 0.8, 0.055, att=1.2))
t = line(25) + 0.2
while t < line(32) - 0.3:
    add(bus, t, bell(hz("A5"), 0.045, dur=0.6)); t += 0.75     # ticking investigation
for n, ev in [("D5", "pairs"), ("F5", "shoo"), ("A4", "shoulder"), ("C5", "turn")]:
    add(bus, EV[ev], bell(hz(n), 0.15, detune=0.004))

# D. the plan (lines 32-34): thin and hopeful
add(bus, line(32), pad(["F3", "C4", "A4"], line(35) - line(32) + 0.5, 0.05, att=1.0))
motif(bus, line(34), A, beat=0.6, amp=0.13)

# E. Friday, the walk, the Tall One (lines 35-43): heartbeat accelerating, silence on her wave
f0 = EV["heart_on"]
stop = EV["waved_back"] - 0.2
add(bus, f0, pad(["D2", "A2", "Eb3"], stop - f0 + 0.3, 0.075, att=1.5, rel=0.2))
add(bus, f0, tension(stop - f0, 0.045))
t = f0 + 0.2
while t < stop - 0.2:
    add(dry, t, thump(0.22 + 0.22 * (t - f0) / (stop - f0)))
    t += 60 / (78 + 40 * (t - f0) / (stop - f0))       # 78 -> 118 bpm
add(dry, EV["tall"], piano(hz("D1"), 0.32, 5.0) + piano(hz("Eb2"), 0.18, 5.0))
cut(env, stop, EV["cloud"], fade=0.05)                   # she smiles... nothing
add(dry, EV["waved_back"], piano(hz("D1"), 0.35, 6.0) + piano(hz("Ab1"), 0.2, 6.0))

# F. the cloud, she is gone (lines 44-45): a low drone in the dark, a hit when the sun returns
add(dry, EV["cloud"], pad(["D1", "D2"], EV["gone"] - EV["cloud"] + 0.5, 0.06, att=0.4, rel=0.3))
add(dry, EV["gone"], piano(hz("D2"), 0.3, 5.0))

# G. the truth, Mrs. Pell, the promise (lines 46-49): the motif comes home, slow and sad
g0 = EV["truth"]
for t0, notes in [(g0, ["D3", "A3", "F4"]), (line(47), ["Bb2", "F3", "D4"]), (line(48), ["G2", "D3", "Bb3"]), (line(49), ["A2", "E3", "C#4"])]:
    add(bus, t0, pad(notes, 4.0, 0.075, att=1.0))
motif(bus, g0 + 0.3, A, beat=0.8, amp=0.19)
motif(bus, line(49), Q, beat=0.75, amp=0.16)

# H. June waves now (lines 50-52), the last walk (53-59): dread rising into the hard cut
add(bus, line(50), pad(["D2", "A2", "Eb3"], line(53) - line(50) + 0.5, 0.06, att=1.0))
add(dry, EV["june_waver"], piano(hz("D2"), 0.28, 4.0))
i0 = line(53)
add(bus, i0, pad(["D2", "A2", "Eb3", "F3"], END - i0 + 0.5, 0.06, att=1.5, rel=0.01))
add(bus, i0, tension(EV["whisper"] - i0, 0.05))
motif(bus, i0 + 0.2, Q, beat=0.5, amp=0.12, detune=0.006)
cut(env, EV["breath"] - 0.2, EV["breath"] + 0.05, fade=0.15)
add(dry, EV["breath"], piano(hz("Eb2"), 0.2, 3.0))
cut(env, EV["whisper"] - 0.5, END, fade=0.2)                    # silence for the whisper

mix = reverb(bus) * env + dry * np.where(env > 0, 1, 0.0)
mix[-int(0.004 * SR):] *= np.linspace(1, 0, int(0.004 * SR))
mix *= 10 ** (-1.0 / 20) / np.max(np.abs(mix))
st = np.stack([mix, np.roll(mix, int(0.011 * SR))], 1)
out = HERE / "final" / "score.wav"
out.parent.mkdir(exist_ok=True)
sf.write(out, st.astype(np.float32), SR, subtype="PCM_24")
import subprocess  # noqa: E402
subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(out), "-b:a", "320k", str(out.with_suffix(".mp3"))], check=True)
print(f"{out}  {END:.2f}s")
