"""Original background score for "Ready or Not", synthesized from scratch (numpy): nothing to copyright-claim.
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

# A. the rule, the count, the posters, the Extra (lines 1-6): music box over a dark pad
chords = [(0.0, ["D3", "A3", "F4"]), (line(3), ["Bb2", "F3", "D4"]), (line(4), ["G2", "D3", "Bb3"]), (line(6), ["D3", "A3", "F4"])]
for k, (t0, notes) in enumerate(chords):
    t1 = chords[k + 1][0] if k + 1 < len(chords) else line(7)
    add(bus, t0, pad(notes, t1 - t0 + 1.5, 0.065 if k else 0.055, att=1.2 if k else 2.0))
motif(bus, 0.4, Q, beat=0.55)
add(dry, EV["rule_boom"], piano(hz("D2"), 0.25))
add(dry, EV["extra_still"], piano(hz("A1"), 0.2, 2.5))

# B. Juno, the clues, the pinky promise (lines 7-11): the motif turns warm; "Ready or not" = question, "I'll find you" = answer
add(bus, line(7), pad(["D3", "F#3", "A3", "D4"], line(12) - line(7) + 1.0, 0.06, att=1.5))
motif(bus, line(7) + 0.3, A, beat=0.5, amp=0.15)
add(bus, EV["button"], bell(hz("A5"), 0.12, detune=0.006))
motif(bus, line(11), Q, amp=0.19)
motif(bus, EV["pinky1"] + 0.5, A, amp=0.19)

# C. Ava finds the extra (lines 12-17): heartbeat accelerating, a hard silence before "Found you", the fold
add(bus, line(12), pad(["A2", "E3", "C4"], EV["heart_on"] - line(12) + 0.4, 0.055, att=1.0))
f0, stop = EV["heart_on"], EV["heart_off"]
add(bus, f0, pad(["D2", "A2", "Eb3"], stop - f0 + 0.3, 0.075, att=1.5, rel=0.2))
add(bus, f0, tension(stop - f0, 0.045))
t = f0 + 0.2
while t < stop - 0.2:
    add(dry, t, thump(0.22 + 0.22 * (t - f0) / (stop - f0)))
    t += 60 / (78 + 40 * (t - f0) / (stop - f0))
cut(env, line(16) + 0.9, EV["found_ava"], fade=0.08)        # silence, then "Found you."
add(dry, EV["found_ava"], piano(hz("D1"), 0.35, 6.0) + piano(hz("Ab1"), 0.2, 6.0))
add(dry, EV["gone_ava"], piano(hz("D1"), 0.3, 4.0))

# D. the poster, Juno's secret (lines 18-26): slow, sad minor; detuned bells; the answer motif lifts on the promise
add(bus, line(18), pad(["F2", "C3", "Ab3"], line(20) - line(18) + 0.6, 0.055, att=1.2))
add(dry, EV["poster_new"], piano(hz("D2"), 0.22, 3.0))
add(bus, line(20), pad(["D3", "F3", "A3"], line(26) - line(20) + 0.5, 0.06, att=1.5))
motif(bus, line(21) + 0.3, A, beat=0.8, amp=0.13)
add(dry, EV["vanished"], piano(hz("D2"), 0.2, 3.0))
add(dry, EV["in_there"], piano(hz("D1"), 0.25, 4.0))
add(bus, line(26), pad(["D3", "F#3", "A3"], EV["found_juno"] - line(26) + 0.2, 0.06, att=0.8))
motif(bus, line(26), Q, amp=0.17)
motif(bus, EV["pinky2"] + 0.5, A, amp=0.19)

# E. Juno goes in, Sam counts slow, the shade, Mia (lines 27-33)
add(dry, EV["found_juno"], piano(hz("D1"), 0.35, 6.0) + piano(hz("Ab1"), 0.2, 6.0))
cut(env, EV["fold_juno"] + 0.3, line(29), fade=0.08)         # silence while the shade closes
t = line(29) + 0.3
while t < line(30):
    add(bus, t, bell(hz("A5"), 0.05, dur=0.6)); t += 0.5      # Sam counts, slow
add(bus, line(30), pad(["D2", "A2", "Eb3"], EV["found_mia"] - line(30) + 0.3, 0.07, att=0.8))
add(bus, line(30), tension(EV["found_mia"] - line(30), 0.04))
add(bus, EV["found_mia"], pad(["D3", "F#3", "A3", "D4"], line(36) - EV["found_mia"] + 1.0, 0.085, att=0.4))
add(bus, EV["found_mia"], bell(hz("D6"), 0.18) + bell(hz("A5"), 0.12))
motif(bus, line(33) + 0.2, A, beat=0.5, amp=0.17)

# F. sunrise, the new rule, the epilogue (lines 34-40): warm; the motif one last time; resolves on D major and fades
add(bus, line(36), pad(["G2", "D3", "B3"], line(38) - line(36) + 0.8, 0.06, att=1.2))
add(bus, line(38), pad(["D3", "F#3", "A3", "D4"], END - line(38), 0.065, att=1.2, rel=2.5))
motif(bus, line(39) + 0.1, Q, beat=0.6, amp=0.15)
motif(bus, line(40), A, beat=0.6, amp=0.17)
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
