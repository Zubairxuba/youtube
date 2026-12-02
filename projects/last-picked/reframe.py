"""Writes reframe.json: shift the 9:16 crop on beats whose subject sits at the edge (the take holds the whole viewport).
Offsets in 640ths of the take width, [from, to] eased across the beat. Cut frames are read from the assembled video."""
import json, subprocess
import numpy as np
WANT = {"2.2": (-25, -25), "3.1": (-35, -35), "10.1": (22, 22), "11.1": (145, 145), "16.1": (-8, -8), "17.2": (-30, -30), "19.1": (-28, -28),
        "20.1": (-35, 0, 24), "23.1": (-12, -12), "27.1": (14, 14), "28.2": (-45, 48)}   # third value = frames the ease takes
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", "full_video.mp4", "-vf", "fps=30,scale=72:128,format=gray", "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
v = np.frombuffer(raw, np.uint8).reshape(-1, 128, 72).astype(np.float32)
d = np.r_[0, np.abs(np.diff(v, axis=0)).mean((1, 2))]
cuts = [i for i in range(1, len(d)) if d[i] > 14 and d[i] > 3 * np.median(d[max(0, i - 8):i + 9])]
B = json.load(open("beats.json"))
def start(i):
    f = round(B[i]["start"] * 30)
    near = [c for c in cuts if abs(c - f) <= 3]
    return min(near, key=lambda c: abs(c - f)) if near else f
out = []
for i, b in enumerate(B):
    k = f"{b['line']}.{b['k']}"
    if k in WANT:
        a, z = start(i), (start(i + 1) if i + 1 < len(B) else len(v)) - 1
        o0, o1, *n = WANT[k]
        out.append([a, z, o0, o1, n[0] if n else z - a])
        print(k, out[-1])
json.dump(out, open("reframe.json", "w"))
