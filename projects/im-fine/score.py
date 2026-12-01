"""Original background score for "I'm Fine", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A music-box lullaby in 3/4: warm for the family rule and the end, sour for the hidden arm, silent just before each reveal. Every hit is read from shots.json / events.json.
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


# GIVE IT HERE (original lullaby, 3/4): major = the family rule and the warm end; minor = the hidden arm.
MAJOR = [("C5", 0), ("E5", 1), ("G5", 2), ("A5", 3), ("G5", 5), ("F5", 6), ("A5", 7), ("C6", 8), ("B5", 9), ("G5", 11),
         ("C5", 12), ("E5", 13), ("A5", 14), ("G5", 15), ("E5", 17), ("D5", 18), ("F5", 19), ("E5", 20), ("D5", 21), ("C5", 23)]
MINOR = [("C5", 0), ("Eb5", 1), ("G5", 2), ("Ab5", 3), ("G5", 5), ("F5", 6), ("Ab5", 7), ("C6", 8), ("B5", 9), ("G5", 11),
         ("C5", 12), ("Eb5", 13), ("Ab5", 14), ("G5", 15), ("Eb5", 17), ("D5", 18), ("F5", 19), ("Eb5", 20), ("D5", 21), ("C5", 23)]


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

# A. the hook (lines 1-2): midnight, the lullaby already wrong
add(dry, ev("intro_drop"), piano(hz("C2"), 0.28, 3.0))
add(bus, 0.0, pad(["C3", "G3", "Eb4"], line(3) + 0.3, 0.06, att=0.4))
jingle(0.1, line(3) - 0.2, MINOR, 0.34, 0.085, detune=-0.02, wob=0.012)
hit("spread1", "C2", 0.34); hit("dead2", "Ab1", 0.4)
# B. the rule and the gumballs (lines 3-7): bright
add(bus, line(3), pad(["F3", "C4", "A4"], line(8) - line(3) + 0.3, 0.055, att=0.5))
jingle(line(3) + 0.05, line(8) - 0.2, MAJOR, 0.27, 0.095)
hit("twice3", "C2", 0.26, 2.0)
# C. the fall and the night (lines 8-11)
add(bus, line(8), pad(["D3", "A3", "F4"], line(11) - line(8) + 0.3, 0.07, att=0.4))
add(bus, line(8), tension(max(0.4, ev("snap8") - line(8)), 0.04))
hit("snap8", "C2", 0.42)
jingle(line(9) + 0.05, line(11) - 0.15, MAJOR, 0.46, 0.075, dur=2.0)
jingle(line(11) + 0.05, line(12) - 0.1, MAJOR, 0.24, 0.09)
# D. long sleeves (lines 12-16): the tune goes sour, then silence at the door
add(bus, line(12), pad(["Bb2", "F3", "D4"], line(15) - line(12) + 0.3, 0.065, att=0.6))
jingle(line(12) + 0.05, ev("plate14") - 0.3, MINOR, 0.44, 0.08, detune=-0.03, wob=0.014, dur=2.0)
hush("plate14", 0.3); hit("plate14", "C#2", 0.36)
add(bus, line(15), pad(["C2", "G2", "Eb3"], ev("black16") - line(15), 0.08, att=0.5, rel=0.2))
add(bus, line(15), tension(max(0.4, ev("black16") - line(15)), 0.045))
hush("black16", 0.35); hit("black16", "C1", 0.48); hit("neck16", "C#2", 0.34)
# E. the math and the refusal (lines 17-21): ticking
add(bus, line(17), pad(["G2", "D3", "Bb3"], line(22) - line(17) + 0.3, 0.07, att=0.4))
ticks(line(17), line(21) - 0.1, 0.4, 0.07)
hit("sixty19", "G1", 0.34); hit("kill19", "Ab1", 0.38); hit("eleven20", "D2", 0.26, 2.0); hit("kill21", "G1", 0.34)
# F. the loophole and the flood (lines 22-27): hope, then a rush
add(bus, line(22), pad(["C3", "G3", "E4"], line(28) - line(22) + 0.3, 0.065, att=0.5))
add(dry, ev("equal22"), bell(hz("G5"), 0.2, dur=2.0)); add(dry, ev("bruise23"), bell(hz("C6"), 0.2, dur=2.0))
jingle(line(24) + 0.05, line(28) - 0.15, MAJOR, 0.21, 0.1)
# G. toward midnight (lines 28-34): heartbeat comes from the sound effects; ticking tightens, silence before "it hurts"
add(bus, line(28), pad(["C2", "Ab2", "Eb3"], max(0.5, ev("hurts35") - line(28)), 0.08, att=0.8, rel=0.2))
ticks(line(28), line(32) - 0.05, 0.4, 0.07)
ticks(line(32), line(35) - 0.5, 0.22, 0.095)
add(bus, line(31), tension(max(0.4, line(35) - line(31)), 0.045))
hit("froze32", "D1", 0.38); hit("grow33", "C#2", 0.38); hit("minute34", "C2", 0.3)
# H. everyone takes a piece (lines 35-40): near silence, then the warm tune swells
cut(env, line(35) - 0.45, line(35), fade=0.02)
add(bus, line(35), pad(["C3", "E4", "G4"], line(41) - line(35) + 0.3, 0.075, att=1.2))
jingle(ev("give36"), ev("ow38") - 0.15, MAJOR, 0.36, 0.09, dur=2.2)
hush("ow38", 0.25); hit("ow38", "C2", 0.3, 2.0)
jingle(line(39) + 0.2, line(41) - 0.15, MAJOR, 0.50, 0.08, dur=2.4)
# I. rain, the last dinner and the question (lines 41-44)
add(bus, line(41), pad(["F3", "C4", "A4"], END - line(41), 0.06, att=0.5, rel=1.2))
jingle(line(41) + 0.05, line(44) - 0.2, MAJOR, 0.38, 0.085)
add(bus, line(44), tension(max(0.4, ev("two44") - line(44)), 0.035))
jingle(line(44) + 0.1, END - 0.8, MINOR, 0.34, 0.09, detune=-0.03, wob=0.012)
hit("hiding44", "C1", 0.44, 3.0)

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
