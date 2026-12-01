"""Contact sheets of SHOTS, cut the same way for our videos and the reference ones (camera v4, reference/camera_grammar.md).
    studio/venv/bin/python studio/templates/shot_sheets.py <out_dir> <name>=<video.mp4> ...
Per video: 32 shots spread over the whole video, each as start | middle | end frames (so a camera move shows),
4 shots per row, 16 per sheet: <out_dir>/<name>_<n>.jpg. Prints shot count and shot length."""
import re, subprocess, sys
from pathlib import Path

from PIL import Image, ImageDraw

W, H = 150, 266
N = 32


def shots(path):
    err = subprocess.run(["ffmpeg", "-hide_banner", "-i", path, "-vf", "select='gt(scene,0.25)',metadata=print",
                          "-an", "-f", "null", "-"], capture_output=True, text=True, check=True).stderr
    dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                               capture_output=True, text=True, check=True).stdout)
    t = [0.0] + [float(x) for x in re.findall(r"pts_time:([\d.]+)", err)] + [dur]
    return [(a, b) for a, b in zip(t, t[1:]) if b - a >= 0.2]


def frame(path, t):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-ss", f"{t:.3f}", "-i", path, "-frames:v", "1",
                          "-vf", f"scale={W}:{H}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
    return Image.frombytes("RGB", (W, H), raw[:W * H * 3]) if len(raw) >= W * H * 3 else Image.new("RGB", (W, H))


if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
    for arg in sys.argv[2:]:
        name, path = arg.split("=", 1)
        all_ = shots(path)
        assert len(all_) > 5, (path, len(all_))   # a broken scene detect fails loudly
        pick = sorted({round(i * (len(all_) - 1) / (N - 1)) for i in range(N)})
        cw, ch = 3 * W + 12, H + 18
        for s in range(0, len(pick), 16):
            sheet = Image.new("RGB", (4 * cw, 4 * ch), (255, 255, 255)); d = ImageDraw.Draw(sheet)
            for i, k in enumerate(pick[s:s + 16]):
                a, b = all_[k]; x, y = (i % 4) * cw, (i // 4) * ch
                d.text((x + 2, y + 3), f"{name} shot {k + 1}  t={a:.1f}  len={b - a:.2f}s", fill=(0, 0, 0))
                for j, t in enumerate((a + 0.07, (a + b) / 2, b - 0.1)):
                    sheet.paste(frame(path, max(a, t)), (x + j * W, y + 18))
            sheet.save(out / f"{name}_{s // 16 + 1}.jpg", quality=85)
        lens = sorted(b - a for a, b in all_)
        print(f"{name}: {len(all_)} shots, median {lens[len(lens) // 2]:.2f}s, first 10 s: {sum(a < 10 for a, _ in all_)} shots")
