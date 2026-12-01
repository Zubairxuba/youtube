"""Original background score for "The Calendar", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A music-box waltz with sleigh bells: warm on December first, sour once door nine holds Mom, silent just before each scare. Every hit is read from shots.json / events.json.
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


# THE DOOR NINE WALTZ (original): (note, beat). Minor = tonight; major = December first and the "sister" mornings.
MINOR = [("D5", 0), ("A5", 1), ("F5", 2), ("E5", 3), ("G5", 4), ("C#5", 5), ("D5", 6), ("F5", 7), ("A5", 8), ("Bb5", 9), ("A5", 11),
         ("F5", 12), ("E5", 13), ("D5", 14), ("C5", 15), ("E5", 16), ("G5", 17), ("F5", 18), ("D5", 19), ("A4", 20), ("C#5", 21), ("D5", 23)]
MAJOR = [("F5", 0), ("A5", 1), ("C6", 2), ("A5", 3), ("Bb5", 4), ("G5", 5), ("A5", 6), ("F5", 7), ("C5", 8), ("E5", 9), ("G5", 11),
         ("A5", 12), ("C6", 13), ("F6", 14), ("D6", 15), ("Bb5", 16), ("G5", 17), ("C6", 18), ("A5", 19), ("G5", 20), ("E5", 21), ("F5", 23)]


def jingle(t0, t1, tune=MINOR, beat=0.34, amp=0.1, detune=0.0, wob=0.0, dur=1.6):
    """Loop the waltz from t0 until t1; detune = pitch offset (-0.06 = nearly a semitone flat), wob = vibrato depth."""
    t = t0
    while t < t1 - beat:
        for n, b in tune:
            if t + b * beat >= t1:
                return
            f = hz(n) * (1 + detune)
            add(bus, t + b * beat, bell_w(f, amp, dur, wob) if wob else bell(f, amp, dur))
        t += (tune[-1][1] + 1) * beat


def sleigh(t0, t1, gap=0.34, amp=0.04):
    """Sleigh bells: short bright metallic shakes, strong-weak-weak like the waltz."""
    k, t = 0, t0
    while t < t1:
        tt = np.arange(int(0.22 * SR)) / SR
        x = sum(np.sin(2 * np.pi * f * tt + rng.uniform(0, 6.28)) for f in (3520, 4435, 5274, 6645)) / 4
        x = (x + 0.5 * rng.standard_normal(len(tt))) * np.exp(-tt * 22) * np.minimum(tt / 0.002, 1)
        add(bus, t, amp * (1.0 if k % 3 == 0 else 0.45) * x); t += gap; k += 1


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

# A. the hook (lines 1-3): the waltz already wrong, a low strike on "mom", the clock
add(dry, ev("intro_drop"), piano(hz("D2"), 0.28, 3.0))
jingle(0.05, line(4) - 0.2, MINOR, 0.32, 0.09, detune=-0.012)
add(bus, 0.0, pad(["D3", "A3", "F4"], line(4) + 0.3, 0.05, att=0.4))
hit("mom1", "D1", 0.42); hit("six3", "A2", 0.24, 2.0)
# B. December first (lines 4-7): warm and bright, sleigh bells
add(bus, line(4), pad(["F3", "C4", "A4"], line(8) - line(4) + 0.3, 0.06, att=0.5))
jingle(line(4) + 0.05, line(8) - 0.2, MAJOR, 0.30, 0.10)
sleigh(line(4), line(8) - 0.2, 0.30, 0.04)
# C. that night (lines 8-10): ticking over a low pad, hits on the hat and the snapping axes
add(bus, line(8), pad(["D2", "A2", "F3"], line(11) - line(8) + 0.3, 0.08, att=0.5))
ticks(line(8), ev("snap10") - 0.4, 0.42, 0.07)
add(bus, line(10), tension(ev("snap10") - line(10), 0.04))
hit("hat8", "A1", 0.36); hush("snap10", 0.3); hit("snap10", "C2", 0.44)
# D. Mom and her twin (lines 11-17): the waltz slow and sour; silence before the stomp and the fresh one
add(bus, line(11), pad(["Bb2", "F3", "D4"], line(18) - line(11) + 0.3, 0.065, att=0.7))
jingle(line(11) + 0.1, ev("rip13") - 0.2, MINOR, 0.48, 0.075, detune=-0.03, wob=0.012, dur=2.0)
hush("stomp13", 0.3); hit("stomp13", "C#2", 0.4)
jingle(line(14) + 0.05, ev("same14"), MINOR, 0.36, 0.08, detune=-0.045, wob=0.016)
hit("same14", "Ab1", 0.36, 2.5)
add(bus, line(16), tension(line(18) - line(16), 0.032))
sleigh(line(15), line(18) - 0.2, 0.45, 0.022)
# E. three things (lines 18-21): one rising bell per clue, ticking
add(bus, line(18), pad(["G2", "D3", "Bb3"], line(22) - line(18) + 0.3, 0.07, att=0.4))
ticks(line(18), ev("scared20"), 0.4, 0.06)
for i, n in (("c1", "D5"), ("c2", "F5"), ("c3", "A5")):
    add(dry, ev(i), bell(hz(n), 0.18, dur=2.0))
hit("most21", "G1", 0.4)
# F. the card (lines 22-27): almost nothing, then M, O, M falling, then hope on the gold letters
add(bus, line(22), pad(["A2", "E3", "C4"], line(26) - line(22) + 0.3, 0.06, att=0.5, rel=0.5))
for i, n in (("m23", "A5"), ("o23", "F5"), ("mm23", "C#5")):
    add(dry, ev(i), bell(hz(n), 0.2, dur=1.8))
hit("mm23", "C#2", 0.34)
jingle(line(25) + 0.2, line(26) - 0.1, MAJOR, 0.52, 0.07, dur=2.2)
add(bus, line(26), pad(["D2", "A2", "F3"], line(28) - line(26) + 0.3, 0.07, att=0.4))
hit("strike26", "D2", 0.3, 2.5)
jingle(ev("gold26"), line(28) - 0.1, MAJOR, 0.30, 0.07)
# G. the swaps (lines 28-35): ticking tightens toward midnight, silence before the scream and before the slam
add(bus, line(28), pad(["D2", "Bb2", "F3"], ev("scream34") - line(28), 0.08, att=0.8, rel=0.2))
ticks(line(28), line(32) - 0.05, 0.38, 0.075)
ticks(line(32), ev("scream34") - 0.55, 0.22, 0.095)
add(bus, line(31), tension(ev("scream34") - line(31), 0.045))
hit("off28", "Bb1", 0.3, 2.0); hit("stuck31", "F2", 0.28, 2.0)
hush("scream34", 0.5); hit("scream34", "C#2", 0.36); hit("stuck34", "D1", 0.46)
add(bus, line(34) + 1.7, pad(["D3", "F3", "A3", "D4"], line(36) - line(34) - 1.4, 0.08, att=0.4, rel=0.2))
hush("slam35", 0.35); hit("slam35", "C1", 0.48); hit("inside35", "Ab1", 0.3, 2.5)
# H. inside door nine (line 36): a tiny, slow, muffled box
jingle(line(36) + 0.05, line(37) - 0.1, MINOR, 0.5, 0.07, detune=-0.02, dur=1.4)
add(bus, line(36), pad(["D2", "A2"], line(37) - line(36) + 0.3, 0.07, att=0.2))
# I. two weeks later (lines 37-39): the major waltz, drifting flat as she learns
add(bus, line(37), pad(["F3", "C4", "A4"], line(40) - line(37) + 0.3, 0.055, att=0.8))
jingle(line(37) + 0.1, line(38) + 1.9, MAJOR, 0.40, 0.085)
jingle(line(38) + 2.0, line(40) - 0.2, MAJOR, 0.46, 0.08, detune=-0.035, wob=0.014, dur=2.0)
hit("sister38", "Bb1", 0.26, 2.0)
# J. the red crayon and the question (lines 40-41)
hush("crayon40", 0.35); hit("crayon40", "D1", 0.42)
add(bus, line(40), pad(["D2", "A2", "F3"], END - line(40), 0.075, att=0.3, rel=1.2))
add(bus, line(41), tension(ev("calendar41") - line(41), 0.035))
jingle(line(41) + 0.05, END - 0.8, MINOR, 0.34, 0.09, detune=-0.04, wob=0.012)
sleigh(line(41), END - 0.9, 0.34, 0.03)
hit("calendar41", "D1", 0.44, 3.0)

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
