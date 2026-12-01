"""Original background score for "The Last Tooth", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
assemble.py audio mixes final/score.wav under the voice automatically (ducked while words are spoken).
For a new story: keep the instruments and the motif, rewrite the sections A-F for your own beats and event ids.

The story's own tune: THE TOOTH LULLABY (original music-box waltz, 3/4). It begins as a lullaby; the fairy turns it sour; it falls silent at the click; it returns as Mom's sad lullaby. (Header text from The Menu kept below: THE ICE CREAM TRUCK JINGLE (original, 3/4 music box + bright bells). It arrives cheerful, slows and detunes as the song pulls Juno in, STOPS dead when Mr. Whip's smile melts, and comes back slightly wrong with the new truck.
Every section boundary and hit is read from shots.json / events.json, so the music follows the same clock as the picture.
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



# THE TOOTH LULLABY (3/4): two phrases (original). LU2 answers LU1 and settles on C.
LU1 = [("G5", 0), ("E5", 1), ("G5", 2), ("C6", 3), ("B5", 4), ("G5", 5), ("A5", 6), ("F5", 7), ("A5", 8), ("G5", 9), ("E5", 10), ("D5", 11)]
LU2 = [("E5", 0), ("G5", 1), ("A5", 2), ("G5", 3), ("E5", 4), ("C5", 5), ("D5", 6), ("E5", 7), ("D5", 8), ("C5", 9)]

bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)
c0, c1 = ev("click"), ev("click") + 1.5          # DEAD SILENCE at the click: the smile is gone

# A. the strange fact + the ladder (lines 1-5): a low drone, the lullaby far away, a tick per price, a hit on $500
add(dry, ev("intro_drop"), piano(hz("D2"), 0.28, 3.0))
add(bus, 0.0, pad(["D3", "A3", "F4"], line(6) + 0.5, 0.05, att=1.2))
add(dry, ev("flat_sting"), piano(hz("A1"), 0.2, 2.5))
jingle(bus, line(2) + 0.1, beat=0.42, amp=0.07, phrases=(LU1,))
for i, k in enumerate(["p1", "p5", "p20", "p100"]):
    add(dry, ev(k), pluck(hz(["C5", "D5", "E5", "G5"][i]), 0.16, 0.5))
add(dry, ev("p500"), piano(hz("C2"), 0.34, 3.0)); add(dry, ev("p500"), bell(hz("C6"), 0.12))
add(dry, ev("pell_in"), bell_w(hz("E5"), 0.12, 2.0, 0.02))
# B. Juno + Mom + the wobbly tooth (lines 6-10): warm and bright, the lullaby plain
add(bus, line(6), pad(["C3", "G3", "E4"], line(11) - line(6) + 0.5, 0.06, att=0.8))
jingle(bus, line(6) + 0.2, beat=0.46, amp=0.12, phrases=(LU1, LU2))
add(dry, ev("rent"), piano(hz("E2"), 0.24, 2.0))
# C. some things never made sense (lines 11-14): uneasy, a flat tune, one tick per clue
add(bus, line(11), pad(["A2", "E3", "C4"], line(15) - line(11) + 0.5, 0.06, att=0.6))
jingle(bus, line(11) + 0.1, beat=0.5, amp=0.1, detune=-0.03, wob=0.008, phrases=(LU2,))
for k in ["one", "two", "three"]:
    add(dry, ev(k), pluck(hz("G4"), 0.2, 0.5))
add(dry, ev("any"), piano(hz("D1"), 0.4, 3.0)); add(dry, ev("any"), bell_w(hz("B5"), 0.12, 2.0, 0.02))
# D. Thursday / Friday (lines 15-16): bright, then the van (17-18): the lullaby slows and sours
add(bus, line(15), pad(["F3", "C4", "A4"], line(17) - line(15) + 0.4, 0.05, att=0.5))
add(dry, ev("env_thu"), bell(hz("A5"), 0.1)); add(dry, ev("apple"), pluck(hz("E4"), 0.2, 0.6))
add(bus, line(17), pad(["G2", "D3", "Bb3"], line(19) - line(17), 0.06, att=0.6))
jingle(bus, ev("van_in") + 0.1, beat=0.52, amp=0.14, detune=-0.04, wob=0.012, phrases=(LU1,))
# E. the collection (lines 19-25): heartbeat, tension, a sour tune, hits on every beat of the exchange
h0 = line(19)
t = h0
while t < c0 - 0.1:
    add(dry, t, thump(0.2 + 0.2 * (t - h0) / max(1, c0 - h0)))
    t += 60 / (84 + 40 * (t - h0) / max(1, c0 - h0))
add(bus, h0, tension(c0 - h0, 0.06))
add(dry, ev("ding"), bell(hz("E6"), 0.2, dur=2.5)); add(dry, ev("ding"), bell(hz("C6"), 0.2, dur=2.5))
add(dry, ev("glove"), piano(hz("A1"), 0.3, 2.5))
add(dry, ev("fingers"), bell_w(hz("Bb5"), 0.12, 1.8, 0.03))
add(dry, ev("wait"), piano(hz("D2"), 0.34, 2.0))
add(dry, ev("pull"), piano(hz("Bb1"), 0.3, 2.0)); add(dry, ev("pop"), pluck(hz("C6"), 0.3, 0.3))
add(dry, ev("fairy"), piano(hz("E2"), 0.3, 2.5)); add(dry, ev("bag"), piano(hz("D1"), 0.3, 2.5))
jingle(bus, line(20) + 0.1, beat=0.44, amp=0.15, detune=-0.06, wob=0.022, phrases=(LU1, LU2))
# F. THE CLICK (line 24): silence, then one low note
cut(env, c0, c1, fade=0.03)
add(dry, c1 - 0.1, piano(hz("D1"), 0.42, 4.0))
add(dry, ev("nothing"), piano(hz("D1"), 0.45, 4.0))
# G. aftermath (lines 26-30): Mom's sad lullaby: low, slow, minor colour, one hit on "spent"
add(bus, line(26), pad(["A2", "E3", "C4"], line(31) - line(26) + 0.5, 0.07, att=1.5, rel=1.5))
jingle(bus, line(26) + 0.3, beat=0.62, amp=0.12, detune=-0.015, phrases=(LU2,), dur=2.4)
add(dry, ev("cried"), bell(hz("E5"), 0.12, dur=2.5, detune=-0.02))
add(dry, ev("spent"), piano(hz("D1"), 0.4, 4.0)); add(dry, ev("held"), bell(hz("C6"), 0.1))
# H. the ending (lines 31-33): the lullaby comes back wrong, a heartbeat, a swell on the last question
add(bus, line(31), pad(["A2", "E3", "C4"], END - line(31), 0.07, att=0.8, rel=2.5))
add(bus, line(31), tension(END - line(31), 0.05))
for k in range(int((END - line(31)) / 1.2)):
    add(dry, line(31) + k * 1.2, thump(0.18 + 0.03 * k))
add(dry, ev("env_mon"), bell_w(hz("A5"), 0.12, 2.0, 0.02))
jingle(bus, line(32) + 0.1, beat=0.7, amp=0.12, detune=-0.05, wob=0.016, phrases=(LU1,), dur=2.6)
add(dry, ev("wider"), piano(hz("D1"), 0.45, 5.0)); add(dry, ev("wider"), bell_w(hz("E6"), 0.1, 2.5, 0.03))
add(bus, END - 2.2, bell(hz("E5"), 0.1, dur=2.2, detune=-0.03))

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
