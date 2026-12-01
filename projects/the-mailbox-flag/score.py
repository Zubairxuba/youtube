"""Original background score for "The Mailbox Flag", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
assemble.py audio mixes final/score.wav under the voice automatically (ducked while words are spoken).
For a new story: keep the instruments and the motif, rewrite the sections A-F for your own beats and event ids.

Channel motif: a music-box lullaby in D minor. Here it is the ritual: "Ready or not." (question, ends up on A) / "I'll find you." (answer, ends on D).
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


# the channel motif: (note, beat)
Q = [("D5", 0), ("A5", 1), ("F5", 2), ("E5", 3), ("D5", 4.5), ("E5", 5), ("F5", 5.5), ("A4", 6.5)]   # "Still on?"
A = [("D5", 0), ("A5", 1), ("F5", 2), ("E5", 3), ("C#5", 4.5), ("E5", 5), ("D5", 6)]               # "Still on."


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


bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# A. the rule and the town habit (lines 1-7): music box over a pad, the flag snaps and the door creaks (cold open)
chords = [(0.0, ["D3", "A3", "F4"]), (line(3), ["Bb2", "F3", "D4"]), (line(5), ["G2", "D3", "Bb3"]), (line(7), ["D3", "A3", "F4"])]
for k, (t0, notes) in enumerate(chords):
    t1 = chords[k + 1][0] if k + 1 < len(chords) else line(8)
    add(bus, t0, pad(notes, t1 - t0 + 1.5, 0.065 if k else 0.055, att=1.2 if k else 2.0))
motif(bus, 0.4, Q, beat=0.55)
add(dry, EV["flag_snap"], bell(hz("A5"), 0.12))
add(dry, EV["stamp_row"], piano(hz("A1"), 0.2, 2.5))

# B. Leo and his joke (lines 8-10): warmer, friendly motif
add(bus, line(8), pad(["D3", "F#3", "A3", "D4"], line(11) - line(8) + 1.0, 0.06, att=1.5))
motif(bus, line(8) + 0.3, A, beat=0.5, amp=0.15)

# C. the flag goes up, the note, "the box keeps me" (lines 11-19): uneasy
add(dry, EV["leo_flag_boom"], piano(hz("D2"), 0.3, 3.5))
add(bus, line(11), pad(["Bb2", "F3", "Db4"], line(15) - line(11) + 0.8, 0.06, att=1.0))
add(dry, EV["door_squeak"], bell(hz("A6"), 0.12, detune=0.02))
add(bus, line(15), pad(["G2", "D3", "B3"], line(20) - line(15) + 0.6, 0.06, att=1.0))
add(dry, EV["note_read"], bell(hz("D6"), 0.15))

# D. the sun sinks (line 20): one falling bell per clock tick, tension builds to the door
add(dry, EV["clock_415"], bell(hz("F5"), 0.2)); add(dry, EV["clock_530"], bell(hz("E5"), 0.2)); add(dry, EV["clock_640"], bell(hz("D5"), 0.22))
f0, stop = line(20), EV["box_swings"]
add(bus, f0, tension(stop - f0, 0.05))
add(bus, f0, pad(["D2", "A2", "Eb3"], stop - f0 + 0.3, 0.07, att=1.5, rel=0.2))

# E. the arm (lines 22-29): silence, then the hit; a heartbeat accelerates from the arm to Leo's smile
cut(env, line(22) + 0.45, EV["box_swings"], fade=0.05)
add(dry, EV["box_swings"], piano(hz("D1"), 0.4, 6.0) + piano(hz("Ab1"), 0.25, 6.0))
add(dry, EV["sam_scream"], piano(hz("D1"), 0.35, 3.0))
h0, h1 = EV["arm_slides"], EV["leo_smile"]
add(bus, h0, tension(h1 - h0, 0.045))
t = h0 + 0.2
while t < h1 - 0.2:
    add(dry, t, thump(0.22 + 0.22 * (t - h0) / (h1 - h0)))
    t += 60 / (76 + 44 * (t - h0) / (h1 - h0))
add(dry, EV["pull"], piano(hz("D2"), 0.3, 2.5))

# F. Leo smiles (lines 30-31): everything falls away, then the music box, tender (the twist)
cut(env, line(30) - 0.35, EV["leo_smile"], fade=0.08)
add(bus, EV["leo_smile"], pad(["D3", "F3", "A3", "D4"], line(32) - EV["leo_smile"] + 0.6, 0.06, att=1.4))
motif(bus, EV["leo_smile"] + 0.15, A, beat=0.55, amp=0.2)
add(dry, line(31) + 0.05, bell(hz("D6"), 0.15) + bell(hz("F6"), 0.1))

# G. the slam (line 32): a hard silence and the hit; the stamp blooms
cut(env, line(32) + 0.3, EV["door_slam"], fade=0.05)
add(dry, EV["door_slam"], piano(hz("D1"), 0.45, 6.0) + piano(hz("Ab1"), 0.3, 6.0))
add(dry, EV["stamp_bloom"], bell(hz("A6"), 0.2, detune=0.02))
add(bus, line(33), pad(["G2", "D3", "B3"], line(35) - line(33) + 0.5, 0.05, att=1.2))

# H. morning and the notes (lines 35-39): gentle, the motif returns
add(bus, line(35), pad(["D3", "A3", "F4"], line(40) - line(35) + 0.8, 0.055, att=1.5))
motif(bus, line(35) + 0.2, Q, beat=0.6, amp=0.13)
add(dry, EV["note_slides"], bell(hz("F6"), 0.1))
add(dry, EV["morning_chime"], bell(hz("A5"), 0.1))

# I. the ending (lines 40-41): the lullaby resolves on D, a last bell on "pockets"
add(bus, line(40), pad(["D3", "F#3", "A3", "D4"], END - line(40), 0.065, att=1.2, rel=2.5))
motif(bus, line(40) + 0.1, A, beat=0.6, amp=0.17)
add(bus, END - 2.2, bell(hz("D5"), 0.12, dur=2.2))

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
