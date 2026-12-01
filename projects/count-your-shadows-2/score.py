"""Original background score for "Count Your Shadows" (remake), synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
assemble.py audio mixes final/score.wav under the voice automatically (ducked while words are spoken).
For a new story: keep the instruments and the motif, rewrite the sections A-F for your own beats and event ids.

Channel motif: a music-box lullaby in D minor. Here it is the ritual: "Just one?" (question, ends up on A) / "Just one." (answer, ends on D).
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

# A. the town, the rule, the water tower, Milo (lines 1-14): music-box lullaby
chords = [(0.0, ["D3", "A3", "F4"]), (line(3), ["Bb2", "F3", "D4"]), (line(6), ["G2", "D3", "Bb3"]),
          (line(8), ["F3", "C4", "A4"]), (line(10), ["D3", "A3", "F4"]), (line(13), ["C3", "G3", "E4"])]
for k, (t0, notes) in enumerate(chords):
    t1 = chords[k + 1][0] if k + 1 < len(chords) else line(15)
    add(bus, t0, pad(notes, t1 - t0 + 1.5, 0.07 if k else 0.06, att=1.5 if k else 3.0))
motif(bus, 0.5, Q)                               # opening wide of the town
add(dry, EV["two1"], piano(hz("D2"), 0.25))      # "Two means..."
motif(bus, line(6) + 0.2, A, beat=0.6, amp=0.15) # the names on the tower
motif(bus, line(11), Q, amp=0.21)                # "Just one?"
motif(bus, line(12), A, amp=0.21)                # "Just one."
motif(bus, line(14) + 0.2, A, beat=0.55, amp=0.16)  # the orange beanie

# B. Milo is weird about sunsets (lines 15-19): the lullaby goes wrong, one detuned note per clue
add(bus, line(15), pad(["A2", "E3", "C4"], line(20) - line(15) + 1.0, 0.06, att=1.0))
for n, ln in [("A5", 15), ("F5", 16), ("E5", 17), ("D5", 18), ("C#5", 19)]:
    add(bus, line(ln) + 0.35, bell(hz(n), 0.17, detune=0.007))

# C. Mr. Hale (lines 20-23): low and gruff, a slow two-note bass
add(bus, line(20), pad(["D2", "A2", "C3"], line(24) - line(20) + 0.8, 0.06, att=1.2))
for t0 in (line(20) + 0.3, line(21) + 0.3, line(22) + 0.3, line(23) + 0.3):
    add(dry, t0, piano(hz("D2"), 0.16, 2.5)); add(dry, t0 + 0.9, piano(hz("Eb2"), 0.12, 2.0))

# D. the shadows get closer, Ava is taken (lines 24-29): pulse + dread, silence before the shadow stands
d0, d1 = line(24), EV["num32"] + 2.0
add(bus, d0, pad(["D2", "A2", "Eb3", "F3"], d1 - d0, 0.07, att=2.0, rel=0.6))
add(bus, d0, tension(EV["stand_up"] - d0, 0.035))
t = d0 + 0.3
while t < EV["stand_up"] - 1.0:
    add(dry, t, thump(0.2 + 0.15 * (t - d0) / (EV["stand_up"] - d0)))
    t += 60 / (70 + 20 * (t - d0) / (EV["stand_up"] - d0))
cut(env, EV["stand_up"] - 0.9, EV["stand_up"], fade=0.3)            # everything stops... her shadow stands
add(dry, EV["stand_up"], piano(hz("D1"), 0.32, 5.0) + piano(hz("Ab1"), 0.15, 5.0))
motif(bus, line(27) + 0.3, Q, beat=0.65, amp=0.13, detune=0.005)   # walked into the trees: the motif, wobbling
add(dry, EV["num32"], piano(hz("D2"), 0.3, 5.0))                    # Number 32

# E. watching Milo, the plan, the practice (lines 30-37): a ticking investigation
e0, e1 = line(30), line(38)
add(bus, e0, pad(["F2", "C3", "Ab3"], e1 - e0 + 0.5, 0.05, att=1.5))
t = e0 + 0.2
while t < e1 - 0.3:
    add(bus, t, bell(hz("A5"), 0.05, dur=0.6)); t += 0.75            # clock-like tick
for n, ev in [("D5", "photo"), ("F5", "dark"), ("A4", "p1"), ("C5", "p2"), ("E5", "p3")]:
    add(bus, EV[ev], bell(hz(n), 0.16, detune=0.004))

# F. the longest sunset, two shadows (lines 38-43): heartbeat to the reveal, dead silence on "don't look down"
f0 = EV["heart_on"]
add(bus, f0, pad(["D2", "A2", "Eb3"], EV["dont_look"] - f0 + 0.3, 0.075, att=1.5, rel=0.2))
add(bus, f0, tension(EV["dont_look"] - f0, 0.045))
t = f0 + 0.2
while t < EV["dont_look"] - 0.3:
    add(dry, t, thump(0.22 + 0.2 * (t - f0) / (EV["dont_look"] - f0)))
    t += 60 / (76 + 30 * (t - f0) / (EV["dont_look"] - f0))       # 76 -> 106 bpm
add(dry, EV["click_on"], piano(hz("D3"), 0.2, 2.0))
add(dry, EV["none"], piano(hz("D1"), 0.3, 4.0))
cut(env, EV["dont_look"], EV["looked"], fade=0.05)                   # "Don't look down." ... nothing
add(dry, EV["looked"], piano(hz("D1"), 0.35, 6.0) + piano(hz("Eb2"), 0.2, 6.0))
add(dry, EV["two_shadows"], piano(hz("A1"), 0.25, 5.0))

# G. Milo's confession, he walks it into the trees (lines 44-49): the motif comes home, slow and sad
g0 = EV["confess"]
for t0, notes in [(g0, ["D3", "A3", "F4"]), (line(46), ["Bb2", "F3", "D4"]), (line(47), ["G2", "D3", "Bb3"]), (line(48), ["A2", "E3", "C#4"]), (line(49), ["D3", "A3", "F4"])]:
    add(bus, t0, pad(notes, 4.0, 0.075, att=1.0))
motif(bus, g0 + 0.3, A, beat=0.8, amp=0.19)
motif(bus, line(47), Q, beat=0.75, amp=0.17)
add(dry, EV["into_trees"], piano(hz("D2"), 0.25, 5.0))

# H. one shadow again, Number 33, the flashlight (lines 50-52): thin and lonely
h0 = line(50)
add(bus, h0, pad(["F3", "C4", "A4"], line(53) - h0 + 0.8, 0.05, att=2.0))
add(bus, line(50) + 0.6, bell(hz("D5"), 0.13)); add(bus, line(50) + 1.7, bell(hz("A4"), 0.11))
add(dry, EV["num33"], piano(hz("D2"), 0.28, 5.0))

# I. the street looks down, the tug, the whisper (lines 53-56): dread rising into the hard cut
i0 = line(53)
add(bus, i0, pad(["D2", "A2", "Eb3", "F3"], END - i0 + 0.5, 0.06, att=1.5, rel=0.01))
add(bus, i0, tension(EV["whisper"] - i0, 0.05))
motif(bus, i0 + 0.2, Q, beat=0.5, amp=0.12, detune=0.006)
cut(env, EV["tug"] - 0.2, EV["tug"] + 0.05, fade=0.15)
add(dry, EV["tug"], piano(hz("Eb2"), 0.2, 3.0))
cut(env, EV["whisper"] - 0.5, END, fade=0.2)                         # silence for the whisper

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
