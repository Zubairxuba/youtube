"""Original background score for "The Family Tree", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
The story's own tune: THE LEAF WALTZ (original, 3/4 music box, every phrase falls). Warm at home, sour at the diner, silent while the
last leaf hangs, climbing again when it floats back, and wrong once more over Juno's tree. Every hit is read from shots.json / events.json.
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
    """Music-box tine with a pitch wobble (wob = fraction, e.g. 0.02): the sour, drunk version of the tune."""
    t = np.arange(int(dur * SR)) / SR
    ph = 2 * np.pi * np.cumsum(f * (1 + wob * np.sin(2 * np.pi * rate * t))) / SR
    x = (np.sin(ph) * np.exp(-t * 2.4) + 0.35 * np.sin(ph * 2.76) * np.exp(-t * 6) + 0.15 * np.sin(ph * 5.4) * np.exp(-t * 11))
    return amp * x * np.minimum(t / 0.003, 1)


def pluck(f, amp=0.2, dur=0.5):
    t = np.arange(int(dur * SR)) / SR
    x = (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(4 * np.pi * f * t)) * np.exp(-t * 9)
    return amp * x * np.minimum(t / 0.004, 1)


# THE JINGLE (3/4): (note, beat). Two phrases, 24 beats.
J1 = [("E5", 0), ("G5", 1), ("C6", 2), ("B5", 3), ("G5", 4), ("E5", 5), ("D5", 6), ("F5", 7), ("A5", 8), ("G5", 9), ("E5", 10), ("C5", 11)]
J2 = [("C5", 0), ("E5", 1), ("G5", 2), ("A5", 3), ("G5", 4), ("F5", 5), ("E5", 6), ("D5", 7), ("E5", 8), ("C5", 9)]


def jingle(bus, t0, beat=0.38, amp=0.22, detune=0.0, wob=0.0, phrases=(J1, J2), dur=1.5):
    """Play the tune from t0; detune = pitch offset (-0.06 = nearly a semitone flat), wob = vibrato depth, beat = seconds per quarter note."""
    t = t0
    for ph in phrases:
        for n, b in ph:
            f = hz(n) * (1 + detune)
            sig = bell_w(f, amp, dur, wob) if wob else bell(f, amp, dur)
            add(bus, t + b * beat, sig)
        t += (ph[-1][1] + 3) * beat
    return t


def lowpass(x, secs=0.0004):
    k = max(1, int(SR * secs))
    return np.convolve(x, np.ones(k) / k, mode="same")



# THE LEAF WALTZ (3/4): (note, beat). Each phrase steps down like a falling leaf; LF2 answers and lands on D.
LF1 = [("A5", 0), ("F#5", 1), ("D5", 2), ("G5", 3), ("E5", 4), ("C#5", 5), ("F#5", 6), ("D5", 7), ("B4", 8), ("E5", 9), ("C#5", 10), ("A4", 11)]
LF2 = [("B4", 0), ("D5", 1), ("F#5", 2), ("E5", 3), ("D5", 4), ("B4", 5), ("C#5", 6), ("E5", 7), ("C#5", 8), ("D5", 9)]

bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)
c0, c1 = ev("halfway") - 0.2, ev("heart_off") - 0.15   # DEAD SILENCE while the last leaf hangs


def cascade(t0, t1, gap=0.16, amp=0.07, notes=("D6", "B5", "A5", "F#5", "E5", "D5", "B4", "A4")):
    """Quick falling plucks: the leaves coming down."""
    k, t = 0, t0
    while t < t1:
        add(bus, t, pluck(hz(notes[k % len(notes)]), amp, 0.45)); t += gap; k += 1


# A. the cold open and the ladder (lines 1-5)
add(dry, ev("intro_drop"), piano(hz("D2"), 0.3, 3.0))
add(bus, 0.0, pad(["D3", "A3", "F4"], line(6) + 0.5, 0.055, att=0.8))
cascade(0.1, line(2), 0.19, 0.08)
add(dry, ev("vanish"), piano(hz("A1"), 0.34, 2.5))
jingle(bus, line(2) + 0.1, beat=0.42, amp=0.08, phrases=(LF1,))
for i, k in enumerate(["n1", "n2", "n4", "n8", "n16"]):
    add(dry, ev(k), pluck(hz(["D5", "E5", "F#5", "A5", "B5"][i]), 0.18, 0.5))
add(dry, ev("n32"), piano(hz("C2"), 0.36, 3.0)); add(dry, ev("thirty"), bell_w(hz("A5"), 0.12, 2.0, 0.02))
# B. the Parkers (lines 6-7): sparse and cold
add(bus, line(6), pad(["B2", "F#3", "D4"], line(8) - line(6) + 0.5, 0.055, att=0.6))
add(dry, ev("bare"), piano(hz("B1"), 0.3, 3.0)); add(dry, ev("fourth"), bell_w(hz("F#5"), 0.14, 2.4, 0.015))
# C. home and Juno's (lines 8-12): the waltz plain and bright
add(bus, line(8), pad(["D3", "A3", "F#4"], line(10) - line(8) + 0.4, 0.055, att=0.8))
add(bus, line(10), pad(["G2", "D3", "B3"], line(13) - line(10) + 0.4, 0.055, att=0.5))
jingle(bus, line(8) + 0.2, beat=0.44, amp=0.12, phrases=(LF1, LF2))
jingle(bus, line(10) + 0.1, beat=0.36, amp=0.13, phrases=(LF1, LF2))
add(dry, ev("candles"), bell(hz("D6"), 0.1))
# D. some things never made sense (lines 13-18)
add(bus, line(13), pad(["A2", "E3", "C4"], line(19) - line(13) + 0.5, 0.065, att=0.6))
jingle(bus, line(13) + 0.1, beat=0.52, amp=0.1, detune=-0.03, wob=0.008, phrases=(LF2,))
for k in ["one", "two", "three"]:
    add(dry, ev(k), pluck(hz("G4"), 0.22, 0.5))
add(dry, ev("changing"), bell_w(hz("B5"), 0.1, 1.5, 0.02))
t = line(16)
while t < ev("closed") - 0.1:
    add(dry, t, thump(0.18)); t += 0.62
add(dry, ev("closed"), piano(hz("D1"), 0.4, 3.0)); add(dry, ev("monday"), piano(hz("Bb1"), 0.42, 3.5)); add(dry, ev("monday"), bell_w(hz("E6"), 0.1, 2.0, 0.03))
# E. the run and the fading (lines 19-25): heartbeat, tension, the leaves pouring
h0 = line(19)
t = h0
while t < ev("heart_on") - 0.1:   # from heart_on the sound-effects track carries the heartbeat: two at once clash
    add(dry, t, thump(0.18 + 0.18 * (t - h0) / max(1, c0 - h0)))
    t += 60 / (86 + 46 * (t - h0) / max(1, c0 - h0))
add(bus, h0, tension(c0 - h0, 0.055))
add(dry, ev("promised"), bell_w(hz("Bb5"), 0.12, 1.8, 0.03)); add(dry, ev("ran"), piano(hz("D2"), 0.3, 2.0))
cascade(ev("rain"), line(22), 0.13, 0.1)
add(dry, ev("twelve"), pluck(hz("C6"), 0.2, 0.4)); add(dry, ev("five"), piano(hz("A1"), 0.34, 2.0))
add(dry, ev("alone_mom"), piano(hz("E2"), 0.26, 2.5)); add(dry, ev("through"), piano(hz("D1"), 0.42, 3.5)); add(dry, ev("through"), bell_w(hz("F5"), 0.12, 2.5, 0.035))
add(dry, ev("six"), bell(hz("D4"), 0.2, dur=3.0)); add(dry, ev("sit"), piano(hz("G2"), 0.22, 2.0))
# F. THE HANGING LEAF (line 26): silence, then the waltz climbs back up
cut(env, c0, c1, fade=0.03)
for i, n in enumerate(["A4", "D5", "F#5", "A5", "D6"]):
    add(bus, c1 + 0.05 + i * 0.17, bell(hz(n), 0.16, dur=2.4))
# G. home again (lines 27-34): slow, warm, full
add(bus, line(27), pad(["D3", "A3", "F#4"], line(30) - line(27) + 0.5, 0.06, att=1.2, rel=1.2))
add(bus, line(30), pad(["G2", "D3", "B3"], line(35) - line(30) + 0.3, 0.065, att=0.8, rel=0.6))
jingle(bus, line(27) + 0.4, beat=0.64, amp=0.1, phrases=(LF2,), dur=2.4)
add(dry, ev("handwriting"), bell(hz("F#5"), 0.12, dur=2.5)); add(dry, ev("knew"), bell(hz("A5"), 0.1, dur=2.5))
jingle(bus, line(31) + 0.2, beat=0.56, amp=0.12, phrases=(LF1,), dur=2.4)
jingle(bus, ev("juno_back") + 0.1, beat=0.4, amp=0.13, phrases=(LF1, LF2))
for i, n in enumerate(["F#5", "A5", "D6"]):
    add(dry, ev("grew") + i * 0.3, bell(hz(n), 0.14, dur=2.0))
# H. the ending (lines 35-37): one leaf down the street
add(bus, line(35), pad(["A2", "E3", "C4"], END - line(35), 0.07, att=0.5, rel=2.5))
add(bus, line(35), tension(END - line(35), 0.05))
for k in range(int((END - line(35)) / 0.95)):
    add(dry, line(35) + k * 0.95, thump(0.18 + 0.025 * k))
add(dry, ev("fell"), bell_w(hz("A5"), 0.14, 2.0, 0.025)); add(dry, ev("alone_end"), piano(hz("D1"), 0.45, 4.0))
add(dry, ev("run_end"), piano(hz("A1"), 0.28, 2.0))
jingle(bus, line(37) + 0.1, beat=0.6, amp=0.12, detune=-0.05, wob=0.016, phrases=(LF1,), dur=2.4)
add(dry, ev("tonight"), piano(hz("D1"), 0.42, 4.0)); add(dry, ev("tonight"), bell_w(hz("E6"), 0.1, 2.5, 0.03))
add(bus, END - 2.2, bell(hz("A4"), 0.1, dur=2.2, detune=-0.03))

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
