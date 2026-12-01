"""Original background score for "The Footprints", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A winter music box: a stepping tune for the rule, dread on the ice with a pulse, silence before the crack, warm release when he lies down.
Every hit is read from shots.json / events.json.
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


# THE CLOUD TUNE (original): major = the rule and the warm ending; minor = the lies and the rain.
MAJOR = [("E4", 0), ("G4", 1), ("A4", 2), ("B4", 3), ("A4", 4), ("G4", 5), ("E4", 6), ("D4", 8), ("E4", 9), ("G4", 10), ("A4", 11), ("G4", 12), ("E4", 13), ("D4", 14)]
MINOR = [("E4", 0), ("G4", 1), ("Bb4", 2), ("A4", 3), ("G4", 4), ("Eb4", 5), ("E4", 6), ("D4", 8), ("Eb4", 9), ("G4", 10), ("Bb4", 11), ("A4", 12), ("G4", 13), ("D4", 14)]


def jingle(t0, t1, tune=MAJOR, beat=0.3, amp=0.1, detune=0.0, wob=0.0, dur=1.4):
    t = t0
    while t < t1 - beat:
        for n, b in tune:
            if t + b * beat >= t1:
                return
            f = hz(n) * (1 + detune)
            add(bus, t + b * beat, bell_w(f, amp, dur, wob) if wob else bell(f, amp, dur))
        t += (tune[-1][1] + 2) * beat


def bounce(t0, t1, notes=("C3", "G3", "A3", "G3"), gap=0.45, amp=0.12):
    k, t = 0, t0
    while t < t1:
        add(dry, t, pluck(hz(notes[k % len(notes)]), amp, 0.4)); t += gap; k += 1


def ticks(t0, t1, gap=0.5, amp=0.08):
    k, t = 0, t0
    while t < t1:
        add(dry, t, pluck(hz("A5" if k % 2 == 0 else "E5"), amp, 0.25)); t += gap; k += 1


def hit(i, note, amp=0.4, dur=3.0):
    add(dry, ev(i), piano(hz(note), amp, dur))


def hush(i, before=0.4):
    cut(env, ev(i) - before, ev(i), fade=0.02)


bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# arrangement
def beats(t0, t1, gap, amp=0.22):
    t = t0
    while t < t1:
        add(dry, t, thump(amp)); add(dry, t + 0.22, thump(amp * 0.6)); t += gap


# A. the rule (1-2): bright, stepping music box
add(dry, 0.0, piano(hz("C2"), 0.2, 3.0))
add(bus, 0.0, pad(["C3", "G3", "E4"], line(3) + 0.3, 0.06, att=0.3))
jingle(0.1, line(3) - 0.2, MAJOR, 0.28, 0.09)
# B. they stop on the pond (3-5)
add(bus, line(3), pad(["A2", "E3", "C4"], line(6) - line(3) + 0.2, 0.065, att=0.4))
hush("stop3", 0.25); hit("stop3", "A1", 0.42)
jingle(line(4) + 0.05, line(6) - 0.2, MINOR, 0.44, 0.065, dur=2.0)
# C. Juno's clue, planted bright (6) and Tuesday indoors (7-8)
jingle(line(6) + 0.05, line(7) - 0.15, MAJOR, 0.34, 0.075, dur=1.6)
add(bus, line(7), pad(["D3", "A3", "F4"], line(9) - line(7) + 0.2, 0.055, att=0.5))
ticks(line(7) + 0.1, ev("crack8") - 0.3, 0.5, 0.08)
hush("crack8", 0.45); hit("crack8", "C1", 0.44)
# D. Pip alone, the shore (9-13): dread
add(bus, line(9), pad(["C2", "G2", "Eb3"], line(14) - line(9) + 0.2, 0.085, att=0.4))
add(bus, line(9), tension(max(0.4, line(11) - line(9)), 0.04))
beats(line(11), line(13) - 0.1, 0.8, 0.2)
hit("him12", "C2", 0.3, 2.0)
hush("dont13", 0.2); hit("dont13", "G1", 0.38, 2.4)
# E. the idea (14-16): hope with a pulse
add(bus, line(14), pad(["F3", "C4", "A4"], line(17) - line(14) + 0.2, 0.065, att=0.4))
jingle(line(15) + 0.05, line(16) - 0.1, MAJOR, 0.26, 0.095, dur=1.4)
bounce(line(16), line(17), ("C3", "E3", "G3", "C4"), 0.22, 0.13)
# F. on the ice (17-19): heartbeat quickening, then silence for the crack
add(bus, line(17), pad(["A2", "E3", "C4"], line(20) - line(17) + 0.2, 0.055, att=0.5))
beats(line(17), ev("crack18") - 0.45, 0.72, 0.24)
add(bus, line(18), tension(max(0.4, ev("flat20") - line(18)), 0.05))
hush("crack18", 0.4); hit("crack18", "C1", 0.46)
beats(line(19), ev("flat20") - 0.35, 0.55, 0.28)
# G. the dive and the haul (20-23): drive
hush("flat20", 0.3); hit("flat20", "F2", 0.34, 2.0)
add(bus, line(20), pad(["D3", "A3", "F4"], line(24) - line(20) + 0.2, 0.065, att=0.2))
bounce(line(20), ev("split22") - 0.3, ("D3", "A3", "D4", "A3"), 0.19, 0.14)
hush("split22", 0.3); hit("split22", "A0" if False else "A1", 0.5, 3.0)
bounce(ev("split22") + 0.2, ev("shore23"), ("D3", "F3", "A3", "D4"), 0.17, 0.15)
# H. safe, the twist (24-26): warm, hush, bells on "lay down"
add(bus, line(24), pad(["C3", "G3", "E4"], line(27) - line(24) + 0.2, 0.07, att=0.8))
jingle(line(24) + 0.1, line(25) - 0.1, MAJOR, 0.36, 0.075, dur=2.0)
hush("lay25", 0.5)
add(dry, ev("lay25"), bell(hz("C5"), 0.24, dur=2.4)); add(dry, ev("lay25") + 0.3, bell(hz("E5"), 0.2, dur=2.4)); add(dry, ev("lay25") + 0.6, bell(hz("G5"), 0.18, dur=2.8))
# I. next morning (27-29): the tune comes home; one tiny high echo for Pip
cut(env, line(27) - 0.2, line(27), fade=0.02)
add(bus, line(27), pad(["F3", "C4", "A4"], END - line(27), 0.075, att=0.8, rel=1.2))
jingle(line(27) + 0.1, ev("tiny29") - 0.2, MAJOR, 0.42, 0.08, dur=2.2)
hush("tiny29", 0.2)
jingle(ev("tiny29"), END - 1.2, [(n[:-1] + str(int(n[-1]) + 1), b) for n, b in MAJOR], 0.28, 0.07, dur=1.6)
add(dry, END - 1.2, bell(hz("C5"), 0.2, dur=1.2))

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
