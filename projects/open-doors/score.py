"""Original background score for "Open Doors", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A light "balloon" tune: bouncy for the rule and the lunch, sour for the lie, rising for the float, tender for the twist. Every hit is read from shots.json / events.json.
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
# A. the rule (lines 1-3): bright, a key-chime tune
add(dry, 0.0, piano(hz("C2"), 0.2, 3.0))
add(bus, 0.0, pad(["C3", "G3", "E4"], line(4) + 0.3, 0.06, att=0.3))
jingle(0.1, line(4) - 0.2, MAJOR, 0.3, 0.09)
hit("snap1", "C3", 0.22, 2.0)
# B. my key, Mom's "I'll get it", Leo's snaps (lines 4-7)
add(bus, line(4), pad(["A2", "E3", "C4"], line(8) + 0.2, 0.06, att=0.5))
jingle(line(4) + 0.05, line(8) - 0.2, MINOR, 0.42, 0.07, dur=2.0)
for i in ("snap6", "snap7"): add(dry, ev(i), bell(hz("G5"), 0.18, dur=1.4))
# C. Friday: Mom's three teeth (lines 8-10)
add(bus, line(8), pad(["C2", "G2", "Eb3"], line(11) + 0.1, 0.08, att=0.4))
hush("teeth9", 0.25); hit("teeth9", "C2", 0.4)
ticks(line(9), line(11) - 0.1, 0.5, 0.07)
# D. that night (lines 11-12): the second snap
add(bus, line(11), pad(["A2", "E3", "C4"], line(13) + 0.2, 0.055, att=0.5))
hush("snap11", 0.25); hit("snap11", "A1", 0.4, 3.0)
# E. Saturday: one tooth left, no house, nowhere (lines 13-16)
add(bus, line(13), pad(["D3", "A3", "F4"], line(17) + 0.1, 0.06, att=0.4))
hush("snap13", 0.25); hit("snap13", "G1", 0.44, 3.0)
add(bus, line(14), tension(max(0.4, ev("nowhere16") - line(14)), 0.045))
ticks(line(14), ev("nowhere16") - 0.2, 0.38, 0.075)
hush("nowhere16", 0.3); hit("nowhere16", "C1", 0.46, 3.0)
# F. the porch, the cold (lines 17-19): small and sad
add(bus, line(17), pad(["A2", "E3", "C4"], line(20) - line(17) + 0.2, 0.06, att=0.5))
jingle(line(17) + 0.1, line(20) - 0.15, MINOR, 0.46, 0.065, dur=2.2)
# G. the rule comes back (lines 20-21): hush, then one bell
cut(env, line(20) - 0.15, ev("rule20"), fade=0.02)
add(dry, ev("rule20"), bell(hz("G5"), 0.24, dur=2.2)); add(dry, ev("nothing21"), bell(hz("C6"), 0.24, dur=2.4))
add(bus, line(21), pad(["F3", "C4", "A4"], line(22) - line(21) + 0.2, 0.065, att=0.3))
# H. the screwdriver and the hinges (lines 22-25): hope, a pulse
add(bus, line(22), pad(["C3", "G3", "E4"], line(26) - line(22) + 0.2, 0.065, att=0.5))
bounce(line(22), line(25) + 1.0, ("C3", "E3", "G3", "C4"), 0.24, 0.12)
jingle(line(23) + 0.05, line(26) - 0.2, MAJOR, 0.26, 0.085)
hit("hinges24", "C2", 0.34, 2.0)
# I. through the doorway (lines 26-28): nothing snaps, she cries
add(dry, ev("through27"), bell(hz("C5"), 0.22, dur=2.2)); add(dry, ev("through27") + 0.3, bell(hz("G5"), 0.18, dur=2.4))
add(bus, ev("through27"), pad(["F3", "C4", "A4"], line(29) - ev("through27") + 0.2, 0.06, att=0.5))
# J. Mom's truth, Sam's answer (lines 29-30)
add(bus, line(29), pad(["A2", "E3", "C4"], line(31) - line(29) + 0.2, 0.055, att=0.4))
hit("thousand29", "F2", 0.24, 3.0)
# K. every door off (lines 31-35): light, a little funny
add(bus, line(31), pad(["C3", "G3", "E4"], line(36) - line(31) + 0.2, 0.06, att=0.4))
jingle(line(31) + 0.05, line(34) - 0.1, MAJOR, 0.3, 0.085, dur=1.6)
bounce(line(31), line(34), gap=0.3)
hit("one35", "A2", 0.26, 2.0)
# L. the street, the last tooth, the porch (lines 36-42): warm, resolved
cut(env, line(36) - 0.2, line(36), fade=0.02)
add(bus, line(36), pad(["F3", "C4", "A4"], END - line(36), 0.075, att=0.8, rel=1.2))
hit("tooth37", "C3", 0.22, 3.0)
jingle(line(37) + 0.1, line(41) - 0.2, MAJOR, 0.42, 0.075, dur=2.2)
jingle(ev("glows40"), ev("open42") - 0.3, MAJOR, 0.42, 0.08, dur=2.2)
hush("open42", 0.25)
add(dry, ev("open42"), bell(hz("C5"), 0.2, dur=2.2)); add(dry, ev("open42") + 0.4, bell(hz("G5"), 0.16, dur=2.6))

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
