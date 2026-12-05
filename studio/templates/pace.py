"""Pace check against the Roblox Story Kit's reference numbers (docs/KIT_IDEAS.md B). Run in a project folder after timeline.py:
    python3 pace.py [project_dir]
Reads words_full.json (absolute word starts), beats.json, shots.json and narration.mp3. A REPORT, not a gate."""
import json, re, subprocess, sys
from pathlib import Path

d = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
words = [s for line in json.loads((d / "words_full.json").read_text()).values() for _, s in line]
beats = json.loads((d / "beats.json").read_text())
end = json.loads((d / "shots.json").read_text())[-1]["end"]
sil = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(d / "narration.mp3"), "-af", "silencedetect=n=-40dB:d=0.3", "-f", "null", "-"],
                     capture_output=True, text=True).stderr
gaps = [float(x) for x in re.findall(r"silence_duration: ([\d.]+)", sil)]

rows = [  # (name, value, ok-range, kit gold)
    ("words per minute", len(words) / end * 60, (210, 230), "210-230"),   # target 220 (user 2026-12-06)
    ("words in first 15 s", sum(1 for s in words if s < 15), (50, 60), "50-60"),
    ("cuts per minute", len(beats) / end * 60, (50, 60), "50-60"),
    ("average shot (s)", end / len(beats), (0.9, 1.3), "0.9-1.3"),
    ("pauses over 0.3 s", sum(1 for g in gaps if g > 0.3), (0, 5), "under 6"),
    ("pauses over 0.6 s", sum(1 for g in gaps if g > 0.6), (0, 0), "0"),
]
assert rows[0][1] > 0 and rows[2][1] > 0, "empty project files"
for name, v, (lo, hi), gold in rows:
    print(f"{name:22s} {v:7.2f}   kit {gold:9s} {'ok' if lo <= v <= hi else 'OFF'}")
