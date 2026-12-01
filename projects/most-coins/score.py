"""Original background score for "Never Hold The Most Coins At Noon", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A small music-box coin tune (original): minor while somebody has to hold the most, silence before each blow, major once noon takes nobody.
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


# THE COIN TUNE (original): minor = the rule, major = enough for everybody.
MINOR = [("D5", 0), ("A4", 1), ("F5", 2), ("E5", 3), ("D5", 4), ("A4", 6), ("Bb4", 8), ("A4", 9), ("F4", 10), ("G4", 11), ("A4", 12), ("C#5", 14)]
MAJOR = [("D5", 0), ("A4", 1), ("F#5", 2), ("E5", 3), ("D5", 4), ("B4", 6), ("G4", 8), ("A4", 9), ("B4", 10), ("D5", 11), ("E5", 12), ("D5", 14)]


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
bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# A. the rule and the pour (1-4)
add(dry, 0.0, piano(hz("D2"), 0.28, 3.0))
add(bus, 0.0, pad(["D2", "A2", "F3"], line(5) + 0.3, 0.06, att=0.3))
jingle(0.1, line(5) - 0.2, MINOR, 0.28, 0.085)
hit("pour3", "Bb1", 0.28, 2.4)
# B. the world (5-12): a walking pluck under the tune; silence before the shoes
add(bus, line(5), pad(["D2", "A2", "F3"], line(13) - line(5) + 0.2, 0.065, att=0.4))
bounce(line(5), line(13) - 0.2, ("D3", "A3", "Bb3", "A3"), 0.46, 0.10)
jingle(line(7), line(13) - 0.2, MINOR, 0.34, 0.06, wob=0.008, dur=1.5)
hush("shoes6", 0.35); hit("shoes6", "D2", 0.36, 2.4)
hit("board7", "A1", 0.25, 2.0)
# C. the one coin and Dad (13-14): warm, then the grab
add(bus, line(13), pad(["Bb2", "F3", "D4"], line(14) - line(13) + 0.2, 0.07, att=0.4))
jingle(line(13) + 0.1, line(14) - 0.3, MAJOR, 0.42, 0.065, dur=2.0)
add(bus, line(14), pad(["G2", "D3", "Bb3"], line(15) - line(14) + 0.2, 0.07, att=0.3))
add(bus, line(14), tension(max(0.4, ev("grab14") - line(14)), 0.04))
hush("grab14", 0.3); hit("grab14", "G1", 0.42, 2.6)
# D. the morning gets worse (15-24): clock ticks that quicken
add(bus, line(15), pad(["D2", "A2", "F3"], line(22) - line(15) + 0.2, 0.06, att=0.5))
ticks(line(15), line(22) - 0.1, 0.5, 0.07)
bounce(line(15), line(17) - 0.2, ("D3", "D3", "F3", "E3"), 0.3, 0.10)
hush("slam17", 0.45); hit("slam17", "D1", 0.45, 2.4)
hit("lock18", "C#2", 0.28, 2.0)
hit("coins19", "Bb1", 0.28, 2.4)
add(bus, line(22), pad(["D3", "A3", "Eb4"], line(25) - line(22) + 0.2, 0.065, att=0.3))
ticks(line(22), ev("took24") - 0.5, 0.32, 0.08)
add(bus, line(23), tension(max(0.4, ev("took24") - line(23)), 0.045))
hush("took24", 0.5); hit("took24", "D1", 0.45, 3.0); hit("took24", "Ab1", 0.28, 3.0)
# E. the bag and Mom (25-28): the sound-effects heartbeat takes over the pulse; silence before "No", one chord for the twist
add(bus, line(25), pad(["D2", "A2"], line(27) - line(25) + 0.2, 0.05, att=0.4))
add(bus, line(25), tension(max(0.4, ev("no26") - line(25)), 0.045))
hush("no26", 0.5); hit("no26", "Bb1", 0.3, 2.6)
add(bus, line(27), pad(["Bb2", "F3", "D4"], line(29) - line(27) + 0.3, 0.07, att=0.6))
jingle(line(27) + 0.1, ev("turn28") - 0.2, MINOR, 0.44, 0.055, dur=2.2)
hit("turn28", "D2", 0.4, 3.0); hit("turn28", "A3", 0.2, 3.0)
# F. the idea and the rally (29-35): a figure that speeds up into the major tune
add(bus, line(29), pad(["G2", "D3", "B3"], line(36) - line(29) + 0.2, 0.065, att=0.5))
bounce(line(29), ev("shout30") - 0.3, ("G3", "D4", "G3", "D4"), 0.42, 0.08)
hush("shout30", 0.3); hit("shout30", "G1", 0.35, 2.4)
bounce(ev("shout30") + 0.3, ev("reach33"), ("G3", "B3", "D4", "E4"), 0.3, 0.10)
add(bus, line(33), tension(max(0.4, ev("reach33") - line(33)), 0.035))
jingle(ev("reach33"), line(36) - 0.1, MAJOR, 0.24, 0.08, dur=1.4)
bounce(ev("reach33"), line(36), ("D3", "A3", "B3", "A3"), 0.24, 0.10)
# G. thirty seconds (36-39): ticking down, silence before "eleven"
add(bus, line(36), pad(["D3", "A3", "Eb4"], line(40) - line(36), 0.06, att=0.4))
ticks(line(36), ev("eleven38") - 0.5, 0.36, 0.085)
hush("eleven38", 0.5); hit("eleven38", "D1", 0.42, 3.0)
add(bus, ev("eleven38"), tension(max(0.4, line(40) - ev("eleven38")), 0.05))
# H. the coin sinks, noon takes nobody (40-42): silence, then warmth around the bells
hush("splash40", 0.8)
add(bus, ev("sink41"), pad(["D3", "A3", "F#4"], line(43) - ev("sink41") + 0.4, 0.075, att=0.8))
add(dry, ev("sink41"), bell(hz("D5"), 0.18, dur=2.6))
hit("bell42_0", "D2", 0.2, 3.4)
# I. every morning (43-44): the tune, slow, in major
add(bus, line(43), pad(["D2", "A2", "F#3", "D4"], END - line(43), 0.075, att=0.6, rel=1.2))
jingle(line(43) + 0.1, END - 1.7, MAJOR, 0.44, 0.075, dur=2.2)
hit("end_swell", "D2", 0.3, 1.6)
add(dry, END - 1.2, bell(hz("D5"), 0.16, dur=1.2))

assert all(e in EV for e in ("pour3", "shoes6", "grab14", "took24", "no26", "turn28", "eleven38", "splash40", "end_swell"))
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
