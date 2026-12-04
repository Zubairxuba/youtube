"""repair.py <project>/final/assembled.mp4 <project>/full_video.mp4 : picture repairs listed in <project>/repairs.json (no file = no repairs).
Frame numbers are OUTPUT frames (found with flashes.py + strip.py). repairs.json = {"hold": [[a, b], ...], "zoom": [[a, k, z], ...]}
hold: stray frames a..b-1 show frame b. zoom: a..k-1 (blank / camera outside the room) show frame k, pushing back from z (e.g. 1.12) to 1x."""
import json, pathlib, subprocess, sys
from PIL import Image
W, H, N = 1440, 2560, 1440 * 2560 * 3
cfg = pathlib.Path(sys.argv[1]).resolve().parent.parent / "repairs.json"   # per video: never copy it to a new project
R = json.loads(cfg.read_text()) if cfg.exists() else {}
HOLD, ZOOM = [tuple(x) for x in R.get("hold", [])], [tuple(x) for x in R.get("zoom", [])]


def zoomed(raw, z):
    if z <= 1.0005:
        return raw
    w, h = W / z, H / z
    im = Image.frombuffer("RGB", (W, H), raw, "raw", "RGB", 0, 1)
    return im.resize((W, H), Image.LANCZOS, box=((W - w) / 2, (H - h) / 2, (W + w) / 2, (H + h) / 2)).tobytes()


src, out = sys.argv[1], sys.argv[2]
rd = subprocess.Popen(["ffmpeg", "-v", "error", "-i", src, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
wr = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", "30", "-i", "-", "-i", src,
                       "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-preset", "slow", "-crf", "15", "-pix_fmt", "yuv420p", "-c:a", "copy",
                       "-movflags", "+faststart", out], stdin=subprocess.PIPE)
spans = {a: (b, 1.0) for a, b in HOLD} | {a: (k, z) for a, k, z in ZOOM}
i, done = 0, 0
while True:
    f = rd.stdout.read(N)
    if len(f) < N:
        break
    if i in spans:
        end, zoom = spans[i]
        for _ in range(end - i):          # read ahead to the good frame
            f = rd.stdout.read(N)
            assert len(f) == N, f"span at {i} runs past the end"
        for j in range(i, end):
            wr.stdin.write(zoomed(f, 1 + (zoom - 1) * (1 - (j - i) / (end - i))))
        i, done = end, done + 1
    wr.stdin.write(f)
    i += 1
wr.stdin.close()
assert wr.wait() == 0 and rd.wait() == 0
assert done == len(spans), f"only {done}/{len(spans)} repairs applied"
print(f"repaired {done} spans, {i} frames -> {out}")
