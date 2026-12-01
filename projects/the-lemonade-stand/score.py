"""Original background score for "The Lemonade Stand", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
assemble.py audio mixes final/score.wav under the voice automatically (ducked while words are spoken).
For a new story: keep the instruments and the motif, rewrite the sections A-F for your own beats and event ids.

The story's own tune: THE ICE CREAM TRUCK JINGLE (original, 3/4 music box + bright bells). It arrives cheerful, slows and detunes as the song pulls Juno in, STOPS dead when Mr. Whip's smile melts, and comes back slightly wrong with the new truck.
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



def ev(i, default=None):
    return EV.get(i, default if default is not None else 0.0)


def bell_w(f, amp=0.2, dur=1.6, wob=0.0, rate=5.0):
    t = np.arange(int(dur * SR)) / SR
    ph = 2 * np.pi * np.cumsum(f * (1 + wob * np.sin(2 * np.pi * rate * t))) / SR
    x = (np.sin(ph) * np.exp(-t * 2.4) + 0.35 * np.sin(ph * 2.76) * np.exp(-t * 6) + 0.15 * np.sin(ph * 5.4) * np.exp(-t * 11))
    return amp * x * np.minimum(t / 0.003, 1)


def pluck(f, amp=0.2, dur=0.5):
    t = np.arange(int(dur * SR)) / SR
    x = (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(4 * np.pi * f * t)) * np.exp(-t * 9)
    return amp * x * np.minimum(t / 0.004, 1)


# THE LEMONADE TUNE (3/4, major, sweet): 16 notes. Each memory Juno sells REMOVES one note from the tune (a gap where a memory was).
TUNE = [("G5", 0), ("E5", 1), ("C5", 2), ("D5", 3), ("E5", 4), ("G5", 5), ("A5", 6), ("G5", 7), ("E5", 8), ("D5", 9), ("C5", 10), ("D5", 11), ("E5", 12), ("D5", 13), ("C5", 14), ("C5", 15)]


def tune(bus, t0, beat=0.42, amp=0.2, missing=(), detune=0.0, wob=0.0, dur=1.6, notes=TUNE):
    for k, (n, b) in enumerate(notes):
        if k in missing:
            continue
        f = hz(n) * (1 + detune)
        add(bus, t0 + b * beat, bell_w(f, amp, dur, wob) if wob else bell(f, amp, dur))
    return t0 + (notes[-1][1] + 3) * beat


bus = np.zeros(N)
dry = np.zeros(N)
env = np.ones(N)
chord_c, chord_f, chord_g, chord_a = ["C3", "G3", "E4"], ["F3", "C4", "A4"], ["G3", "D4", "B4"], ["A2", "E3", "C4"]

# A. the rule + the stand (lines 1-6): the full sweet tune, nothing missing, under a warm pad
add(bus, 0.0, pad(chord_c, line(7) + 1.0, 0.05, att=1.5))
add(dry, ev("rule_sting"), piano(hz("A1"), 0.2, 2.5))
tune(bus, line(2) + 0.1, beat=0.44, amp=0.2)
tune(bus, line(5) + 0.1, beat=0.46, amp=0.12)
add(dry, ev("zest_sting"), bell(hz("A5"), 0.08, detune=-0.015)); add(dry, ev("line_sting"), piano(hz("E2"), 0.22, 2.5))
# B. Juno and Biscuit (lines 7-11): a gentle waltz bass, then the music thins to one pad when Biscuit dies
for k in range(int((line(8) - line(7)) / 0.44)):
    add(dry, line(7) + k * 0.44, pluck(hz(["C3", "G3", "G3"][k % 3]), 0.1, 0.5))
tune(bus, line(7) + 0.1, beat=0.46, amp=0.1)
add(dry, ev("died"), piano(hz("D1"), 0.4, 5.0))
add(bus, line(8), pad(["A2", "E3", "C4"], line(12) - line(8) + 0.8, 0.06, att=1.0))
add(dry, ev("awning_sting"), bell(hz("E5"), 0.07, detune=-0.03))
# C. the cups (lines 12-18): every memory sold takes a note away from the tune
add(bus, line(12), pad(chord_f, line(19) - line(12), 0.05, att=0.8))
tune(bus, ev("photo_a") - 0.2, beat=0.45, amp=0.16, missing=(3,))
tune(bus, ev("two") - 0.2, beat=0.45, amp=0.14, missing=(3, 6, 9))
tune(bus, line(17) + 0.1, beat=0.45, amp=0.14, missing=(1, 3, 5, 6, 9, 11, 12))
add(dry, ev("clear"), bell(hz("C6"), 0.1)); add(dry, ev("nine"), piano(hz("C2"), 0.28, 2.5)); add(dry, ev("combo"), piano(hz("Gb1"), 0.25, 2.5))
# D. the stranger (lines 19-22): almost no tune: a lone cold bell, a low drone
add(bus, line(19), pad(["A2", "E3", "Bb3"], line(23) - line(19) + 0.5, 0.06, att=0.8))
add(dry, ev("new"), piano(hz("E2"), 0.3, 3.0)); add(dry, ev("stranger"), piano(hz("D1"), 0.4, 4.0))
add(bus, line(20) + 0.3, bell_w(hz("C6"), 0.12, 3.0, 0.015))
add(dry, ev("stitched"), piano(hz("Ab1"), 0.3, 2.5))
# E. the trade (lines 23-30): tension builds under the haggling, then the whole tune plays once more, slow, through the cup
h0, h1 = line(23), line(31)
t = h0 + 0.1
while t < h1 - 0.1:
    add(dry, t, thump(0.2 + 0.14 * (t - h0) / (h1 - h0)))
    t += 60 / (78 + 36 * (t - h0) / (h1 - h0))
add(bus, h0, tension(h1 - h0, 0.05))
add(dry, ev("goback"), piano(hz("D1"), 0.3, 2.5)); add(dry, ev("traded"), piano(hz("Bb1"), 0.34, 3.0)); add(dry, ev("met"), bell(hz("E5"), 0.12))
add(dry, ev("slid"), bell(hz("G5"), 0.1))
# F. the cup crosses the street (31-34): the tune returns whole and slow, glass-soft; the memory comes back
tune(bus, line(31) + 0.1, beat=0.62, amp=0.17, dur=2.4)
add(bus, line(31), pad(chord_c, line(35) - line(31), 0.06, att=0.8))
add(dry, ev("cupdrop"), bell(hz("C6"), 0.14, dur=3.0))
# G. the hug (35-37): warm, full tune, major
add(bus, line(35), pad(chord_c, line(38) - line(35) + 0.5, 0.07, att=0.6))
tune(bus, line(35) + 0.1, beat=0.46, amp=0.2); tune(bus, line(37) + 0.1, beat=0.5, amp=0.1, missing=(), dur=2.0)
add(dry, ev("hugged"), bell(hz("E6"), 0.1, dur=2.5))
add(dry, ev("remember"), bell_w(hz("A4"), 0.1, 2.5, 0.015))
# H. why it is sweet (38-39): the tune plays a little wrong, Ms. Zest smiles
add(bus, line(38), pad(["A2", "E3", "C4"], line(40) - line(38), 0.06, att=0.8))
tune(bus, line(38) + 0.1, beat=0.5, amp=0.14, detune=-0.03, wob=0.006)
add(dry, ev("sweet"), bell(hz("G5"), 0.1, detune=-0.03)); add(dry, ev("smiles"), piano(hz("E2"), 0.3, 3.0))
# I. the ending (40-42): one note is missing from the tune, and nothing replaces it; a final cold hit on the question
add(bus, line(40), pad(["A2", "E3", "C4"], END - line(40), 0.07, att=1.0, rel=2.5))
add(bus, line(40), tension(END - line(40), 0.04))
tune(bus, line(40) + 0.4, beat=0.62, amp=0.13, missing=(0, 4), dur=2.4)
add(dry, ev("count"), piano(hz("Gb1"), 0.28, 3.0))
for k in range(int((END - line(40)) / 1.2)):
    add(dry, line(40) + k * 1.2, thump(0.2 + 0.03 * k))
add(dry, ev("tag_boom"), piano(hz("D1"), 0.45, 5.0))
add(bus, END - 2.2, bell(hz("E5"), 0.1, dur=2.2, detune=-0.04))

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
