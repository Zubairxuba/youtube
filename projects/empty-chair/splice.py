"""Swap re-voiced lines into the timed narration without moving anything (lines 15 "Today" and 42 "Twelve bells" came out unclear).
Run after timeline.py, before assemble.py audio:  studio/venv/bin/python splice.py   -> final/narration_raw.mp3"""
import json, subprocess
from pathlib import Path
import numpy as np
import soundfile as sf

HERE = Path(__file__).parent
SR, LEAD, PRE = 44100, 0.08, 0.03
TAKES = {15: "retakes/l15_s23.wav", 42: "retakes/l42_s11.wav"}


def load(f):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", str(f), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(r, np.float32).copy()


rms = lambda x: np.sqrt(np.mean(x[np.abs(x) > 0.02] ** 2))  # loudness of the voiced samples only
shots = json.loads((HERE / "shots.json").read_text())
mix = load(HERE / "final" / "narration_raw_orig.mp3")
for n, f in TAKES.items():
    s = shots[n - 1]
    new = load(HERE / f)
    i = int((s["start"] + LEAD - PRE) * SR)
    old_end = int((s["start"] + LEAD + s["say"][1] - s["say"][0] + 0.05) * SR)
    assert i + len(new) <= int(s["end"] * SR), f"line {n}: retake runs past its shot"
    j = max(old_end, i + len(new))
    gain = rms(mix[i:old_end]) / rms(new)
    assert 0.5 < gain < 2, f"line {n}: level gap {gain:.2f}"
    ramp = int(0.01 * SR)
    new[:ramp] *= np.linspace(0, 1, ramp); new[-ramp:] *= np.linspace(1, 0, ramp)
    mix[i:j] = 0
    mix[i:i + len(new)] = new * gain
    print(f"line {n}: {len(new) / SR:.2f}s, gain {gain:.2f}, ends {(i + len(new)) / SR:.2f}s, shot ends {s['end']:.2f}s")
sf.write(HERE / "qa" / "_splice.wav", np.clip(mix, -1, 1), SR)
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(HERE / "qa" / "_splice.wav"), "-codec:a", "libmp3lame", "-qscale:a", "2",
                str(HERE / "final" / "narration_raw.mp3")], check=True)
