"""Original background score for "The Slide", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
The story's own tune: THE SLIDE SONG (original, music box). Every phrase glides DOWN like a ride; during the push it climbs back UP one
step per birthday. Silent for a breath before the name "Dottie". Every hit is read from shots.json / events.json.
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



# THE SLIDE SONG (4/4): (note, beat). SL1 steps down the slide; SL2 answers and lands on D.
SL1 = [("D6", 0), ("C6", 0.5), ("A5", 1), ("G5", 1.5), ("F5", 2), ("D5", 3), ("A5", 4), ("G5", 4.5), ("F5", 5), ("E5", 5.5), ("C5", 6), ("A4", 7)]
SL2 = [("F5", 0), ("A5", 1), ("G5", 2), ("E5", 3), ("F5", 4), ("E5", 4.5), ("D5", 5)]
UP = ["D4", "E4", "F4", "A4", "C5", "D5", "E5", "F5", "A5", "C6", "D6"]

bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)


def run_notes(t0, notes, gap=0.07, amp=0.1, dur=0.7):
    for i, n in enumerate(notes):
        add(bus, t0 + i * gap, bell(hz(n), amp, dur=dur))


def down(t0, amp=0.11):
    run_notes(t0, UP[::-1], 0.075, amp)


def ticks(t0, t1, gap=0.5, amp=0.1):
    k, t = 0, t0
    while t < t1:
        add(dry, t, pluck(hz("A5" if k % 2 == 0 else "E5"), amp, 0.25)); t += gap; k += 1


# A. the cold open (lines 1-3): the ride, then the question
down(ev("ride1"), 0.13)
add(dry, ev("intro_drop"), piano(hz("D2"), 0.3, 3.0))
add(bus, 0.0, pad(["D3", "A3", "F4"], line(4) + 0.4, 0.06, att=0.6))
add(dry, ev("nineteen"), piano(hz("Bb1"), 0.36, 3.0)); add(dry, ev("candles"), bell_w(hz("E6"), 0.1, 1.6, 0.03)); add(dry, ev("gone"), piano(hz("A1"), 0.3, 2.5))
ticks(line(3), line(4) - 0.1, 0.42, 0.09)
# B. three friends (lines 4-6): the tune plain and bright, then the sign
add(bus, line(4), pad(["F2", "C3", "A3"], line(6) - line(4) + 0.5, 0.055, att=0.6))
jingle(bus, line(4) + 0.1, beat=0.38, amp=0.12, phrases=(SL1, SL2))
add(dry, ev("april"), piano(hz("D2"), 0.24, 2.5)); add(dry, ev("dottie1"), bell_w(hz("A5"), 0.12, 2.2, 0.025))
add(dry, ev("oclock"), bell(hz("D4"), 0.22, dur=3.0))
# C. the rides (lines 7-10): climbing the ladder, falling faster each time
add(bus, line(7), pad(["A2", "E3", "C4"], line(11) - line(7) + 0.4, 0.065, att=0.4))
run_notes(line(7) + 0.1, UP[:7], 0.16, 0.09)
down(ev("ride2"), 0.13); down(ev("ride3"), 0.15)
add(dry, ev("knees"), piano(hz("C2"), 0.34, 2.5)); add(dry, ev("grey"), piano(hz("A1"), 0.42, 3.5)); add(dry, ev("grey"), bell_w(hz("Eb6"), 0.1, 2.5, 0.035))
jingle(bus, line(10) + 0.2, beat=0.62, amp=0.1, detune=-0.04, wob=0.012, phrases=(SL2,), dur=2.4)
# D. the Bench Lady and the clues (lines 11-20)
add(bus, line(11), pad(["Bb2", "F3", "D4"], line(17) - line(11) + 0.4, 0.06, att=0.5))
add(dry, ev("stood"), piano(hz("Bb1"), 0.3, 2.5)); add(dry, ev("atone"), bell(hz("D4"), 0.2, dur=2.5)); add(dry, ev("stick"), piano(hz("D1"), 0.4, 3.0))
ticks(line(13), line(17) - 0.1, 0.55, 0.075)
for k in ["c1", "c2", "c3"]:
    add(dry, ev(k), pluck(hz("D4"), 0.24, 0.5))
add(dry, ev("sammy"), bell_w(hz("F5"), 0.14, 2.2, 0.025))
add(bus, line(17), pad(["G2", "D3", "Bb3"], line(21) - line(17) + 0.4, 0.07, att=0.5))
add(dry, ev("pays"), piano(hz("G1"), 0.36, 3.0)); add(dry, ev("cost"), bell_w(hz("D5"), 0.12, 2.0, 0.02))
jingle(bus, line(20) + 0.1, beat=0.5, amp=0.09, phrases=(SL2,), dur=2.2)
# E. the push (lines 21-27): one step UP per birthday paid; the heartbeat lives in the sound-effects track
add(bus, line(21), pad(["D3", "A3", "D4"], line(25) - line(21) + 0.3, 0.065, att=0.5))
add(bus, line(25), pad(["F2", "C3", "A3"], line(28) - line(25) + 0.3, 0.075, att=0.5))
ticks(line(21), ev("a38") - 0.1, 0.45, 0.09)
add(dry, ev("t1254"), bell(hz("D4"), 0.18, dur=2.0)); add(dry, ev("pushed"), piano(hz("D2"), 0.3, 2.0))
for i, k in enumerate(["a38", "a35", "a30", "a27", "a21", "a24"]):
    run_notes(ev(k), UP[i:i + 4], 0.09, 0.1 + 0.012 * i, 1.2)
add(bus, line(23), tension(ev("a24") - line(23), 0.04))
add(dry, ev("popped"), piano(hz("Bb1"), 0.3, 2.0))
run_notes(ev("a24") + 0.2, ["D5", "F#5", "A5", "D6"], 0.18, 0.15, 2.2)
# F. what it cost (lines 28-30)
add(bus, line(28), pad(["D3", "A3", "F#4"], line(31) - line(28) + 0.4, 0.07, att=0.8, rel=0.8))
jingle(bus, line(28) + 0.2, beat=0.6, amp=0.11, phrases=(SL2,), dur=2.4)
jingle(bus, line(29) + 0.2, beat=0.5, amp=0.09, detune=-0.03, wob=0.01, phrases=(SL1,), dur=2.0)
add(dry, ev("never_ten"), piano(hz("B1"), 0.28, 3.0))
# G. the photo and the name (lines 31-35)
add(bus, line(31), pad(["B2", "F#3", "D4"], ev("dottie") - line(31), 0.065, att=0.5, rel=0.2))
add(dry, ev("photo"), bell(hz("A5"), 0.14, dur=2.5)); add(dry, ev("her"), piano(hz("B1"), 0.32, 2.5))
c1 = ev("dottie")
cut(env, c1 - 0.55, c1 - 0.05, fade=0.04)   # one breath of silence before the name
add(dry, c1, piano(hz("D1"), 0.45, 4.0)); add(dry, c1, bell_w(hz("F5"), 0.14, 3.0, 0.03))
add(bus, c1, pad(["D3", "F3", "A3"], line(36) - c1 + 0.3, 0.07, att=0.3, rel=0.6))
jingle(bus, line(34) + 0.2, beat=0.66, amp=0.11, phrases=(SL2,), dur=2.6)
add(dry, ev("busy"), piano(hz("G1"), 0.4, 3.5))
# H. the truck and the question (lines 36-38)
add(bus, line(36), pad(["A2", "E3", "C4"], END - line(36), 0.07, att=0.4, rel=2.5))
add(bus, line(36), tension(END - line(36), 0.045))
ticks(line(36) + 0.1, END - 1.2, 0.5, 0.12)
add(dry, ev("t1258"), bell(hz("D4"), 0.2, dur=3.0)); add(dry, ev("sleeves"), piano(hz("D2"), 0.28, 2.0))
jingle(bus, line(38) + 0.2, beat=0.46, amp=0.12, detune=-0.05, wob=0.016, phrases=(SL1,), dur=2.2)
add(dry, ev("birthdays"), piano(hz("D1"), 0.42, 4.0)); add(dry, ev("birthdays"), bell_w(hz("E6"), 0.1, 2.5, 0.03))
add(bus, END - 2.2, bell(hz("D5"), 0.12, dur=2.2, detune=-0.02))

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
