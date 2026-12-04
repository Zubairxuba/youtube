"""Original background score for "An Empty Chair Gets Filled At Six", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A small music-box supper tune (original): minor while the chair is taken, silence before six, major once Sam is back, the ticking returns at the end.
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

# arrangement: a hit on the rule, a thin lonely tune while nobody sees him, ticking toward every six o'clock, silence, the steam, home, the scrape
bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# A. the rule and the Guest (1-4)
add(dry, 0.0, piano(hz("D2"), 0.3, 3.0))
add(bus, 0.0, pad(["D2", "A2", "F3"], line(5) + 0.3, 0.06, att=0.3))
ticks(0.2, line(2) - 0.2, 0.5, 0.08)
hit("guest3", "Bb1", 0.34, 2.4)
# B. nobody sees him (5-9): the supper tune, sour
add(bus, line(5), pad(["Bb2", "F3", "D4"], line(10) - line(5) + 0.2, 0.06, att=0.5))
jingle(line(5) + 0.2, line(9) - 0.2, MINOR, 0.42, 0.055, wob=0.006, dur=1.8)
hit("grin9", "D1", 0.42, 2.6)
# C. the plan (10-14): walking pluck and ticks into the yank, then it backfires
add(bus, line(10), pad(["D2", "A2", "F3"], line(15) - line(10) + 0.2, 0.065, att=0.4))
ticks(line(10), ev("yank11") - 0.4, 0.4, 0.085)
bounce(line(10), ev("yank11") - 0.4, ("D3", "A3", "Bb3", "A3"), 0.4, 0.09)
hush("yank11", 0.35); hit("yank11", "D1", 0.42, 2.6)
hit("wink14", "Ab1", 0.3, 2.4)
# D. the lag, the third night (15-18): thin and low
add(bus, line(15), pad(["G2", "D3", "Bb3"], line(19) - line(15) + 0.2, 0.065, att=0.8))
jingle(line(15) + 0.3, line(18), MINOR, 0.55, 0.045, wob=0.01, dur=2.0)
hit("lag16", "Eb2", 0.28, 2.4)
# E. leading it out (19-24): silence, then a ticking build and the run
add(bus, line(19), pad(["Bb2", "F3", "D4"], line(25) - line(19) + 0.2, 0.06, att=0.8))
add(bus, line(21), tension(max(0.4, ev("six25") - line(21)), 0.045))
ticks(line(19), ev("spin23") - 0.1, 0.5, 0.085)
ticks(ev("spin23"), ev("six25") - 0.45, 0.22, 0.095)
bounce(ev("spin23"), ev("six25") - 0.45, ("D3", "A3", "D4", "A3"), 0.2, 0.11)
hit("door21", "D2", 0.26, 2.0)
hush("six25", 0.45); hit("six25", "D1", 0.46, 3.0)
hit("slip26", "A1", 0.3, 2.4)
hit("steam27", "D2", 0.36, 2.4)
# F. home (28-30): major
add(bus, line(28), pad(["G2", "D3", "B3"], line(31) - line(28) + 0.2, 0.07, att=0.6))
jingle(line(28) + 0.2, line(31) - 0.2, MAJOR, 0.36, 0.065, dur=1.6)
# G. the sting (31-32)
add(bus, line(31), pad(["D3", "A3", "Eb4"], END - line(31), 0.06, att=0.8, rel=1.2))
ticks(line(32), ev("scrape32") - 0.4, 0.5, 0.09)
hush("scrape32", 0.4); hit("scrape32", "D1", 0.4, 2.4)
hit("end_swell", "D2", 0.3, 1.6)

assert all(e in EV for e in ("guest3", "grin9", "yank11", "wink14", "lag16", "door21", "spin23", "six25", "slip26", "steam27", "scrape32", "end_swell"))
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
