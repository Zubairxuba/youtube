"""Global zoom per shot: the centre-zoom (+ shift) of the first frame that best matches a frame ~0.6 s later.
Trimmed difference, so a moving character doesn't decide it. Same code for ours and the references.
    studio/venv/bin/python studio/templates/zoom_rate.py <name>=<video.mp4> ...     (run from the youtube folder)"""
import sys, subprocess
import numpy as np
from PIL import Image
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from shot_sheets import shots
W, H = 180, 320
def frame(p, t):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", f"{t:.3f}", "-i", p, "-frames:v", "1", "-vf", f"scale={W}:{H},format=gray", "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
    return Image.frombytes("L", (W, H), raw[:W * H]) if len(raw) >= W * H else None
def best(a, b):
    B = np.asarray(b, np.float32)[40:-40, 20:-20]
    res = []
    for s in np.arange(0.90, 1.161, 0.01):
        z = a.transform((W, H), Image.AFFINE, (1 / s, 0, W / 2 * (1 - 1 / s), 0, 1 / s, H / 2 * (1 - 1 / s)), Image.BILINEAR)
        A = np.asarray(z, np.float32)
        for dx in range(-8, 9, 2):
            for dy in range(-8, 9, 2):
                d = np.abs(A[40 + dy:H - 40 + dy, 20 + dx:W - 20 + dx] - B).ravel()
                k = int(d.size * 0.6)
                res.append((np.partition(d, k)[:k].mean(), round(float(s), 2), dx, dy))
    e, s, dx, dy = min(res)
    still = min(r for r in res if r[1] == 1.0 and r[2] == 0 and r[3] == 0)[0]
    return s, dx, dy, e, still
# self-check: a known 6% zoom of a textured frame is recovered
rng = np.random.default_rng(1)
t0 = Image.fromarray((rng.random((40, 23)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
t1 = t0.transform((W, H), Image.AFFINE, (1 / 1.06, 0, W / 2 * (1 - 1 / 1.06), 0, 1 / 1.06, H / 2 * (1 - 1 / 1.06)), Image.BILINEAR)
assert abs(best(t0, t1)[0] - 1.06) < 0.011, best(t0, t1)
for arg in sys.argv[1:]:
    name, p = arg.split("=", 1)
    sh = [x for x in shots(p) if x[1] - x[0] >= 0.5]
    pick = sh[::max(len(sh) // 40, 1)]
    out = []
    for a, b in pick:
        t = a + 0.08; u = min(b - 0.1, t + 0.6); dur = u - t
        f, g = frame(p, t), frame(p, u)
        if f is None or g is None or dur < 0.25: continue
        s, dx, dy, e, still = best(f, g)
        if e > 14: continue   # no good global match (whip, big action, missed cut)
        out.append(((s - 1) / dur * 100, np.hypot(dx, dy) / dur, e, still))
    r = np.array([o[0] for o in out]); pan = np.array([o[1] for o in out])
    n = len(out)
    print(f"{name:12s} n={n:3d}  push>=2%/s {100*np.mean(r>=2):4.0f}%  pull<=-2%/s {100*np.mean(r<=-2):4.0f}%  shift>=7px/s {100*np.mean(pan>=7):4.0f}%  "
          f"any move {100*np.mean((np.abs(r)>=2)|(pan>=7)):4.0f}%  median zoom rate {np.median(r):+.1f}%/s")
