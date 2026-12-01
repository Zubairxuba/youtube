"""Original background score for "The Secret Santa", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
A music-box carol (original tune) that goes sour as the globes fill, stops dead before the twist, cracks open warm, and comes back slow and wrong on Monday.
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


# THE GLOBE CAROL (original): a waltzing music-box line; major = the party mood, minor = the shelf.
MAJOR = [("G4", 0), ("B4", 1), ("D5", 2), ("C5", 3), ("B4", 4), ("A4", 5), ("G4", 6), ("D4", 8), ("G4", 9), ("A4", 10), ("B4", 11), ("A4", 12), ("G4", 13), ("D4", 14)]
MINOR = [("G4", 0), ("Bb4", 1), ("D5", 2), ("C5", 3), ("Bb4", 4), ("A4", 5), ("G4", 6), ("D4", 8), ("G4", 9), ("A4", 10), ("Bb4", 11), ("A4", 12), ("F#4", 13), ("D4", 14)]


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


bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# A. the rule and the first globe (1-4): a sweet music box with a wrong note under it
add(dry, 0.0, piano(hz("G1"), 0.25, 3.0))
add(bus, 0.0, pad(["G2", "D3", "Bb3"], line(5) + 0.3, 0.06, att=0.3))
jingle(0.1, line(5) - 0.2, MAJOR, 0.36, 0.085, detune=0.0)
hit("empty3", "Eb2", 0.25, 2.5)
# B. the shelf fills (5-12): the carol goes minor and wobbles, dread rises to the photos
add(bus, line(5), pad(["G2", "D3", "Bb3"], line(13) - line(5) + 0.2, 0.07, att=0.4))
jingle(line(5) + 0.05, line(9) - 0.1, MINOR, 0.32, 0.075, wob=0.01, dur=1.5)
jingle(line(9), line(13) - 0.2, MINOR, 0.4, 0.07, wob=0.025, dur=1.8)
add(bus, line(9), tension(max(0.4, line(13) - line(9)), 0.04))
hit("shrank7", "D2", 0.3, 2.2); hit("sweater11", "Eb2", 0.32, 2.2); hit("older12", "G1", 0.4, 2.8)
# C. Friday, locked in (13-16): a clock tick and a low pulse, the plan forming
hush("locked13", 0.2); hit("locked13", "G1", 0.38, 2.4)
ticks(line(13) + 0.3, line(17) - 0.1, 0.5, 0.07)
add(bus, line(15), pad(["D3", "A3", "F4"], line(17) - line(15) + 0.2, 0.06, att=0.4))
# D. the party (17-20): the score's own pulse stops at heart_on (the sound-effects heartbeat takes over), silence before the reveal
add(bus, line(17), pad(["G2", "Db3", "G3"], ev("heart_off") - line(17), 0.08, att=0.3))
add(bus, line(17), tension(max(0.4, ev("tore18") - line(17)), 0.05))
hush("tore18", 0.5); hit("hale18", "G1", 0.45, 3.0); hit("hale18", "Db2", 0.3, 3.0)
hit("shrinking19", "F#1", 0.35, 2.6)
add(bus, ev("globe20"), tension(max(0.4, ev("heart_off") - ev("globe20")), 0.05))
# E. the globes crack (21-23): bells tumble down, a warm pad
add(bus, ev("cracked21"), pad(["G3", "B3", "D4"], line(24) - ev("cracked21"), 0.07, att=0.5))
for k, n in enumerate(["D6", "B5", "G5", "D5", "B4", "G4"]):
    add(dry, ev("cracked21") + k * 0.12, bell(hz(n), 0.16, dur=2.2))
jingle(ev("cracked22") + 0.3, line(24) - 0.2, MAJOR, 0.4, 0.07, dur=2.0)
# F. Monday (24-28): the carol again, slow and sour; the blank tag holds one note
add(bus, line(24), pad(["G2", "D3", "Bb3"], END - line(24), 0.07, att=0.6, rel=1.2))
jingle(line(24) + 0.2, ev("blank27") - 0.3, MINOR, 0.48, 0.07, wob=0.03, dur=2.0)
add(bus, ev("blank27"), tension(max(0.4, END - 1.0 - ev("blank27")), 0.04))
hit("yours28", "G1", 0.35, 2.4)
add(dry, END - 1.2, bell_w(hz("G5"), 0.18, dur=1.2, wob=0.03))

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
