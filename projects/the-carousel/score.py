"""Original background score for "The Carousel", synthesized from scratch (numpy): nothing to copyright-claim.
Run: python score.py   -> final/score.wav + final/score.mp3 (full length, hard cut on the last frame)
The story's own tune: a 3/4 carousel waltz on a steam-organ voice. Bright at dusk, flat and slow once Juno is gone, faster with every lap,
cut dead when the ride stops, then the same tune on a music box in the morning. Every hit is read from shots.json / events.json.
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




def organ(f, amp=0.12, dur=0.5, wob=0.0):
    """Calliope pipe: hollow odd harmonics, a breathy start, a little wobble."""
    t = np.arange(int(dur * SR)) / SR
    ph = 2 * np.pi * np.cumsum(f * (1 + (0.004 + wob) * np.sin(2 * np.pi * 5.6 * t))) / SR
    x = np.sin(ph) + 0.32 * np.sin(3 * ph) + 0.12 * np.sin(5 * ph) + 0.18 * np.sin(2 * ph)
    env = np.minimum(1, t / 0.025) * np.minimum(1, (dur - t) / 0.09)
    return amp * (x + 0.05 * rng.standard_normal(len(t)) * np.exp(-t * 30)) * np.clip(env, 0, 1)


# THE WALTZ (3/4), 8 bars: (note, beat, length in beats); BASS = the "oom" of each bar, CHORD = the two "pah"s
TUNE = [("E5", 0, 1), ("G5", 1, 1), ("C6", 2, 1), ("B5", 3, 2), ("G5", 5, 1), ("A5", 6, 1), ("F5", 7, 1), ("A5", 8, 1), ("G5", 9, 3),
        ("F5", 12, 1), ("A5", 13, 1), ("D6", 14, 1), ("C6", 15, 2), ("A5", 17, 1), ("B5", 18, 1), ("D6", 19, 1), ("B5", 20, 1), ("C6", 21, 3)]
BASS = ["C3", "G2", "F2", "C3", "D3", "A2", "G2", "C3"]
CHORD = [["E4", "G4"], ["D4", "G4"], ["F4", "A4"], ["E4", "G4"], ["F4", "A4"], ["E4", "A4"], ["D4", "G4"], ["E4", "G4"]]


def waltz(bus, t0, t1, beat, amp=0.12, detune=0.0, wob=0.0, accel=1.0, box=False):
    """Play the waltz from t0 to t1; detune = pitch offset, accel = beat length multiplier per bar (< 1 speeds up), box = music-box voice."""
    t, bar = t0, 0
    while t < t1 - beat:
        k = bar % 8
        for n, b, ln in TUNE:
            if b // 3 == k:
                at = t + (b - 3 * k) * beat
                if at < t1:
                    f = hz(n) * (1 + detune)
                    add(bus, at, bell(f, amp * 1.2, 1.6) if box else organ(f, amp, ln * beat * 0.98, wob))
        if not box:
            add(bus, t, organ(hz(BASS[k]) * (1 + detune), amp * 1.1, beat * 0.9))
            for i in (1, 2):
                if t + i * beat < t1:
                    for n in CHORD[k]:
                        add(bus, t + i * beat, organ(hz(n) * (1 + detune), amp * 0.35, beat * 0.45, wob))
        t += 3 * beat; bar += 1; beat *= accel


def ticks(t0, t1, gap=0.5, amp=0.1):
    k, t = 0, t0
    while t < t1:
        add(dry, t, pluck(hz("A5" if k % 2 == 0 else "E5"), amp, 0.25)); t += gap; k += 1


bus = np.zeros(N)   # reverbed music
dry = np.zeros(N)   # hits and drones that must stay tight
env = np.ones(N)

# A. dusk: the waltz bright, then it slides sour as the balloon leaves (lines 1-5)
add(dry, ev("intro_drop"), piano(hz("C2"), 0.28, 3.0))
waltz(bus, 0.05, ev("off"), 0.30, 0.10)
add(dry, ev("off"), piano(hz("Ab1"), 0.34, 2.5))
waltz(bus, ev("off") + 0.25, line(4), 0.36, 0.075, detune=-0.03, wob=0.008)
waltz(bus, line(5), line(6) - 0.1, 0.34, 0.085)
add(dry, ev("wood4"), piano(hz("C2"), 0.34, 2.5)); add(dry, ev("t758"), bell(hz("C4"), 0.2, dur=2.5))
# B. night: nobody remembers (lines 6-16): pads, ticks, a slow flat waltz far away
add(bus, line(6), pad(["A2", "E3", "C4"], line(10) - line(6) + 0.4, 0.065, att=0.4))
add(dry, ev("who"), piano(hz("A1"), 0.42, 3.0)); add(dry, ev("who"), bell_w(hz("Eb6"), 0.1, 2.5, 0.035))
waltz(bus, line(10), line(12), 0.56, 0.04, detune=-0.05, wob=0.012)
add(bus, line(10), pad(["F2", "C3", "Ab3"], line(13) - line(10) + 0.4, 0.06, att=0.5))
ticks(line(12), line(17) - 0.1, 0.5, 0.075)
add(bus, line(13), pad(["Bb2", "F3", "D4"], line(17) - line(13) + 0.4, 0.055, att=0.5))
for k in ["c1", "c2", "c3"]:
    add(dry, ev(k), pluck(hz("D4"), 0.22, 0.5))
# C. 11:50, the ride (lines 17-26): the organ starts up and gets faster and sourer every lap
add(dry, ev("t1150"), bell(hz("C4"), 0.2, dur=2.5))
waltz(bus, ev("lights"), ev("lap2"), 0.40, 0.07, detune=-0.04, wob=0.008, accel=0.97)
waltz(bus, ev("lap2"), line(24), 0.33, 0.075, detune=-0.06, wob=0.012, accel=0.97)
add(bus, line(24), pad(["D3", "F3", "A3"], line(26) - line(24) + 0.3, 0.075, att=0.5))
jingle(bus, line(24) + 0.2, beat=0.55, amp=0.09, phrases=([(n, b) for n, b, _ in TUNE[:9]],), dur=2.2)
waltz(bus, ev("lap3"), line(27), 0.28, 0.08, detune=-0.08, wob=0.016, accel=0.96)
add(dry, ev("years"), piano(hz("D1"), 0.42, 3.5)); add(dry, ev("neck"), piano(hz("C2"), 0.3, 2.0))
add(bus, line(19), tension(ev("heart_off") - line(19), 0.035))
# D. the grin (lines 27-29), the dead stop and the sneeze (line 30)
jingle(bus, line(27) + 0.1, beat=0.34, amp=0.12, phrases=([(n, b) for n, b, _ in TUNE[:9]],), dur=2.0)
waltz(bus, line(28), ev("stop_music"), 0.27, 0.085, detune=-0.05, wob=0.014, accel=0.97)
c1 = ev("stop_music")
cut(env, c1, c1 + 0.9, fade=0.02)   # the music stops with the ride
add(dry, c1, piano(hz("C1"), 0.4, 1.0))
# E. she is back (lines 31-33): the tune plain on the music box
add(bus, line(31), pad(["C3", "G3", "E4"], line(34) - line(31) + 0.4, 0.065, att=0.6))
waltz(bus, line(31) + 0.1, line(34), 0.34, 0.1, box=True)
# F. Otto's ride (lines 34-36)
add(bus, line(34), pad(["A2", "E3", "C4"], line(37) - line(34) + 0.4, 0.07, att=0.5, rel=1.0))
add(dry, ev("t1159"), bell(hz("C4"), 0.2, dur=3.0)); add(dry, ev("which"), piano(hz("F1"), 0.34, 3.0))
waltz(bus, line(35), line(37) - 0.2, 0.52, 0.06, box=True, detune=-0.02)
# G. morning (lines 37-40)
add(bus, line(37), pad(["F2", "C3", "A3"], line(39) - line(37) + 0.3, 0.065, att=0.5))
waltz(bus, line(37) + 0.1, line(39), 0.42, 0.09, box=True)
add(dry, ev("hand"), piano(hz("F1"), 0.32, 3.0))
waltz(bus, line(39), line(40), 0.27, 0.08)
add(bus, line(40), pad(["C3", "G3", "E4"], END - line(40), 0.07, att=0.4, rel=2.0))
waltz(bus, line(40) + 0.1, END - 1.0, 0.36, 0.09, detune=-0.035, wob=0.012, box=True)
add(dry, ev("you"), piano(hz("C2"), 0.28, 3.0))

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
