"""Original background score for "The Liar", synthesized from scratch (numpy): nothing to copyright-claim.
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


# THE BALLOON TUNE (original): major = the rule, lunch and the ending; minor = the lie and the float.
MAJOR = [("G4", 0), ("C5", 1), ("E5", 2), ("D5", 3), ("C5", 4), ("A4", 5), ("C5", 6), ("G4", 8), ("A4", 9), ("C5", 10), ("F5", 11), ("E5", 12), ("D5", 13), ("C5", 14)]
MINOR = [("G4", 0), ("C5", 1), ("Eb5", 2), ("D5", 3), ("C5", 4), ("Ab4", 5), ("C5", 6), ("G4", 8), ("Ab4", 9), ("C5", 10), ("F5", 11), ("Eb5", 12), ("D5", 13), ("C5", 14)]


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

# A. the rule (lines 1-5): floating, bright
add(dry, 0.0, piano(hz("C2"), 0.22, 3.0))
add(bus, 0.0, pad(["C3", "G3", "E4"], line(6) + 0.3, 0.06, att=0.3))
jingle(0.1, line(6) - 0.2, MAJOR, 0.27, 0.09)
bounce(line(2), line(6) - 0.1)
# B. Leo (lines 6-9): slower, a shadow
add(bus, line(6), pad(["A2", "E3", "C4"], line(10) - line(6) + 0.3, 0.065, att=0.5))
jingle(line(6) + 0.05, line(8) - 0.2, MINOR, 0.4, 0.075, dur=2.0)
add(bus, line(8), tension(max(0.4, ev("down8") - line(8)), 0.04)); hit("down8", "C2", 0.34)
# C. lunch (lines 10-12): warm
add(bus, line(10), pad(["F3", "C4", "A4"], line(13) - line(10) + 0.3, 0.055, att=0.5))
jingle(line(10) + 0.05, line(13) - 0.15, MAJOR, 0.34, 0.085, dur=1.8)
# D. the window and the lie (lines 13-18): a rush, silence at the crash, then dread
jingle(line(13) + 0.05, ev("crash14") - 0.25, MAJOR, 0.17, 0.095)
bounce(line(13), ev("crash14") - 0.2, gap=0.22)
hush("crash14", 0.3); hit("crash14", "C#2", 0.4)
add(bus, line(15), pad(["C2", "G2", "Eb3"], line(19) - line(15) + 0.2, 0.08, att=0.4))
ticks(line(15), ev("broke17") - 0.4, 0.42, 0.07)
hush("broke17", 0.3); hit("broke17", "Ab1", 0.42); hit("let18", "G1", 0.3)
# E. that night (line 19): the tune, drunk and small
add(bus, line(19), pad(["D3", "A3", "F4"], line(20) - line(19) + 0.3, 0.065, att=0.4))
jingle(line(19) + 0.1, line(20) - 0.15, MINOR, 0.4, 0.07, detune=-0.025, wob=0.012, dur=2.0)
# F. sunrise (line 20) into the shoelace (21): peace, then the floor drops
add(bus, line(20), pad(["F3", "C4", "A4"], ev("lace21") - line(20), 0.055, att=0.5, rel=0.15))
jingle(line(20) + 0.05, ev("lace21") - 0.35, MAJOR, 0.34, 0.07)
hush("lace21", 0.3); hit("lace21", "C1", 0.46)
# G. floating away (lines 22-26): rising dread
add(bus, line(22), pad(["C2", "Ab2", "Eb3"], line(27) - line(22) + 0.2, 0.085, att=0.4, rel=0.2))
ticks(line(22), line(24), 0.38, 0.07); ticks(line(24), line(26) - 0.05, 0.24, 0.09)
add(bus, line(22), tension(max(0.4, line(26) - line(22)), 0.045))
hit("nine24", "D2", 0.3, 2.0)
cut(env, line(26) - 0.25, line(26), fade=0.02)
# H. the loophole and the throw (lines 27-30): hope, a rush, silence, the smash
add(bus, line(26), pad(["C3", "G3", "E4"], line(31) - line(26) + 0.2, 0.065, att=0.8))
add(dry, ev("which27"), bell(hz("G5"), 0.22, dur=2.0))
bounce(ev("which27"), ev("smash30") - 0.25, ("C3", "E3", "G3", "C4"), 0.2, 0.13)
jingle(line(28) + 0.05, ev("smash30") - 0.3, MAJOR, 0.18, 0.09)
hush("smash30", 0.28); hit("smash30", "C2", 0.34)
add(dry, ev("pop30"), bell(hz("C6"), 0.24, dur=2.0))
# I. coming down and the price (lines 31-35)
add(bus, line(31), pad(["F3", "C4", "A4"], line(36) - line(31) + 0.2, 0.065, att=0.5, rel=0.3))
jingle(line(31) + 0.05, line(33) - 0.15, MAJOR, 0.4, 0.08, dur=2.0)
jingle(line(33) + 0.05, line(35) - 0.15, MAJOR, 0.3, 0.075)
# J. the twist (lines 36-38): almost nothing under the heartbeat
cut(env, line(36) - 0.3, line(36), fade=0.02)
add(bus, line(36), pad(["A2", "E3", "C4"], line(39) - line(36) + 0.3, 0.06, att=0.3))
hit("thirteen36", "A2", 0.22, 3.0); hit("lost36", "F2", 0.3, 3.0); hit("lunch38", "C3", 0.24, 3.0)
# K. the loaf, the pops, the ending (lines 39-44)
add(bus, line(39), pad(["F3", "C4", "A4"], ev("popa41") - line(39), 0.075, att=1.0, rel=0.15))
jingle(line(39) + 0.1, ev("popa41") - 0.3, MAJOR, 0.42, 0.08, dur=2.2)
hush("popa41", 0.25)
add(bus, ev("popa41"), pad(["C3", "E4", "G4"], END - ev("popa41"), 0.07, att=0.3, rel=1.2))
for k, i in enumerate(("popa41", "popb41", "popc41")):
    add(dry, ev(i), bell(hz(("C5", "E5", "G5")[k]), 0.2, dur=1.8))
jingle(ev("gone41"), line(44) - 0.15, MAJOR, 0.28, 0.095)
bounce(ev("gone41"), line(44) - 0.1)
jingle(line(44) + 0.05, ev("hands44") - 0.3, MAJOR, 0.4, 0.075, dur=2.0)
hush("hands44", 0.25); hit("hands44", "C2", 0.36, 3.0)
add(dry, ev("hands44") + 0.5, bell(hz("G5"), 0.16, dur=2.4))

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
