"""Picture-vs-voice sync: nearest hard cut to every beat start in the finished video (negative = picture early)."""
import json, subprocess, sys
import numpy as np
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", sys.argv[1], "-vf", "fps=30,scale=72:128,format=gray", "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
v = np.frombuffer(raw, np.uint8).reshape(-1, 128, 72).astype(np.float32)
d = np.r_[0, np.abs(np.diff(v, axis=0)).mean((1, 2))]
cuts = [i for i in range(1, len(d)) if d[i] > 14 and d[i] > 3 * np.median(d[max(0, i - 8):i + 9]) ]
rows = []
for b in json.load(open("beats.json"))[1:]:
    f = b["start"] * 30
    near = [c for c in cuts if abs(c - f) <= 18]
    if near:
        c = min(near, key=lambda c: abs(c - f)); rows.append((f"{b['line']}.{b['k']}", round(c / 30 - b["start"], 3)))
off = np.array([o for _, o in rows]); print(f"{len(rows)} beat cuts matched, median {np.median(off):+.3f}s, p10 {np.percentile(off,10):+.3f}, p90 {np.percentile(off,90):+.3f}")
print(rows)
