"""strip.py out.jpg video f1 f2 ...  : a grid of exact frames (numbers), labelled, for checking flashes."""
import subprocess, sys
from PIL import Image, ImageDraw
out, vid, frames = sys.argv[1], sys.argv[2], [int(x) for x in sys.argv[3:]]
sel = "+".join(f"eq(n,{f})" for f in frames)
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", vid, "-vf", f"select='{sel}',scale=180:320", "-fps_mode", "passthrough", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
n = len(raw) // (180 * 320 * 3); cols = 9
sheet = Image.new("RGB", (cols * 186, ((n + cols - 1) // cols) * 326), (255, 255, 255)); d = ImageDraw.Draw(sheet)
for i, f in enumerate(sorted(frames)[:n]):
    im = Image.frombytes("RGB", (180, 320), raw[i * 180 * 320 * 3:(i + 1) * 180 * 320 * 3]); x, y = (i % cols) * 186, (i // cols) * 326
    sheet.paste(im, (x, y)); d.rectangle([x, y, x + 62, y + 18], fill=(0, 0, 0)); d.text((x + 4, y + 3), f"{f} {f/30:.1f}", fill=(255, 255, 0))
sheet.save(out, quality=85)
