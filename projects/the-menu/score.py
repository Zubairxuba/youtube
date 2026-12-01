"""Original background score for "The Menu", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
assemble.py audio mixes final/score.wav under the voice automatically (ducked while words are spoken).
For a new story: keep the instruments and the motif, rewrite the sections A-F for your own beats and event ids.

The story's own tune: THE ICE CREAM TRUCK JINGLE (original, 3/4 music box + bright bells). It arrives cheerful, slows and detunes as the song pulls Juno in, STOPS dead when Mr. Whip's smile melts, and comes back slightly wrong with the new truck.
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


bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)
stop_a, stop_b = ev("song_stop"), ev("song_stop") + 1.9    # SILENCE while Mr. Whip's smile melts

# A. the rule + price (lines 1-4): the truck is far away; the tune drifts in under a warm pad
add(bus, 0.0, pad(["C3", "G3", "E4"], line(5) - 0.0 + 1.0, 0.05, att=1.5))
add(dry, ev("rule_sting"), piano(hz("A1"), 0.2, 2.5))
jingle(bus, line(2) + 0.2, beat=0.40, amp=0.07, phrases=(J1,))
add(dry, ev("truck_in"), np.zeros(1))
# B. the ladder + the driver (lines 5-10): bright bed, soft plucks, the tune under the talk
add(bus, line(5), pad(["F3", "C4", "A4"], line(11) - line(5) + 0.8, 0.05, att=1.0))
for k in range(int((line(11) - line(5)) / 0.8)):
    add(dry, line(5) + k * 0.8, pluck(hz(["C3", "F3", "G3", "C3"][k % 4]), 0.1, 0.6))
add(dry, ev("sold_sting"), bell(hz("A4"), 0.07, detune=-0.02))
jingle(bus, line(6) + 0.1, beat=0.42, amp=0.06, phrases=(J2,))
# C. the truck is here (lines 11-15): the tune at full brightness, then it keeps playing under the names
t_end = jingle(bus, ev("ding_a") + 0.2, beat=0.36, amp=0.2)
jingle(bus, t_end + 0.2, beat=0.38, amp=0.08, phrases=(J1,))
add(bus, line(12), pad(["C3", "G3", "E4"], line(16) - line(12), 0.05, att=0.8))
# D. the wet sticker -> JUNO (lines 16-19): the tune goes flat, slow and wobbly; a low pulse starts
t = jingle(bus, line(16) + 0.1, beat=0.46, amp=0.16, detune=-0.035, wob=0.012, phrases=(J2,))
add(bus, line(16), pad(["A2", "E3", "C4"], line(20) - line(16) + 0.8, 0.06, att=0.8))
add(dry, ev("juno_sting"), piano(hz("E2"), 0.3, 3.0))
# E. the walk (lines 20-23): waltz bass 1-2-3 under a louder, sourer tune
for k in range(int((line(24) - line(20)) / 0.42)):
    add(dry, line(20) + k * 0.42, thump(0.16 if k % 3 else 0.28))
jingle(bus, line(20) + 0.1, beat=0.42, amp=0.2, detune=-0.05, wob=0.02, phrases=(J1, J2))
add(bus, line(20), tension(line(24) - line(20), 0.05))
add(dry, ev("twitch"), bell(hz("Bb5"), 0.1))
# F. the stickers come off (lines 24-30): hits, a heartbeat that speeds up, the tune breaks into pieces
add(dry, ev("rip"), piano(hz("D2"), 0.35, 2.0))
h0, h1 = line(24), ev("song_stop")
t = h0 + 0.1
while t < h1 - 0.1:
    add(dry, t, thump(0.22 + 0.2 * (t - h0) / (h1 - h0)))
    t += 60 / (92 + 60 * (t - h0) / (h1 - h0))
add(bus, h0, tension(h1 - h0, 0.06))
for k, n in enumerate(["E5", "G5", "C6", "B5", "G5"]):
    add(dry, line(26) + 0.3 + k * 0.7, bell_w(hz(n) * 0.9, 0.08, 1.2, 0.03))
add(dry, ev("nothorder"), piano(hz("D1"), 0.3, 2.5)); add(dry, ev("quiet_sting"), piano(hz("Ab1"), 0.3, 2.5))
# G. THE SONG STOPS (line 31): dead silence, then one low note when the smile melts
cut(env, stop_a, stop_b, fade=0.04)
add(dry, ev("melt"), piano(hz("D1"), 0.4, 4.0))
# H. the truck drives away (line 32): the tune returns far away and fades down in pitch
t = jingle(bus, ev("drive") - 0.3, beat=0.40, amp=0.12, detune=-0.02, phrases=(J2,))
add(bus, line(32), pad(["A2", "E3"], line(33) - line(32) + 0.5, 0.05, att=0.5, rel=1.0))
# I. relief (lines 33-35): a warm, simple lullaby in major
add(bus, line(33), pad(["C3", "G3", "E4"], line(36) - line(33) + 0.5, 0.06, att=0.8))
jingle(bus, line(34) + 0.2, beat=0.55, amp=0.12, phrases=(J1,), dur=2.2)
add(dry, ev("safe"), bell(hz("C6"), 0.1))
# J. the new truck (line 36): the tune comes back, brighter... and a little wrong
jingle(bus, ev("ding_b") + 0.2, beat=0.37, amp=0.22, detune=-0.03, wob=0.006)
add(bus, line(36), pad(["C3", "Gb3", "E4"], line(37) - line(36) + 0.5, 0.05, att=0.8))
# K. the ending (lines 37-41): drone, slow heartbeat, the tune at half speed, one cold hit per beat of the reveal
add(bus, line(37), pad(["A2", "E3", "C4"], END - line(37), 0.07, att=1.0, rel=2.5))
add(bus, line(37), tension(END - line(37), 0.05))
for k in range(int((END - line(37)) / 1.15)):
    add(dry, line(37) + k * 1.15, thump(0.2 + 0.03 * k))
add(dry, ev("slide"), piano(hz("E2"), 0.3, 2.5)); add(dry, ev("two"), piano(hz("Bb1"), 0.28, 2.5))
add(dry, ev("kinder"), piano(hz("D1"), 0.34, 3.0)); add(dry, ev("smiling"), bell_w(hz("E5"), 0.14, 2.5, 0.02))
jingle(bus, line(38) + 0.3, beat=0.8, amp=0.1, detune=-0.06, wob=0.015, phrases=(J1,), dur=2.6)
add(dry, ev("tag_boom"), piano(hz("D1"), 0.45, 5.0))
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
