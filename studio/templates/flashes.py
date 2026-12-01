"""Flash check on a finished video: two hard picture jumps within 4 frames of each other = a stale or stray frame."""
import subprocess, sys
import numpy as np
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", sys.argv[1], "-vf", "scale=72:128,format=gray", "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
v = np.frombuffer(raw, np.uint8).reshape(-1, 128, 72).astype(np.float32)
d = np.r_[0, np.abs(np.diff(v, axis=0)).mean((1, 2))]
hard = [i for i in range(1, len(d)) if d[i] > 14]
pairs = [(a, b, round(a / 30, 2)) for a, b in zip(hard, hard[1:]) if b - a <= 4]
print(len(v), "frames,", len(pairs), "suspect pairs (frame, frame, seconds):", pairs)
