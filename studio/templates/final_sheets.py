"""One frame just after every line start and one mid-beat frame per beat, from the finished video: qa/final_N.jpg."""
import json, subprocess
from PIL import Image, ImageDraw
B = json.load(open("beats.json"))
want = []
for b in B:
    s, e = round(b["start"] * 30), round(b["stop"] * 30)
    if b["k"] == 1: want.append((s + 6, f"{b['line']}.s"))
    want.append(((s + e) // 2, f"{b['line']}.{b['k']}"))
want.sort()
N = 150 * 266 * 3
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", "full_video.mp4", "-vf", "scale=150:266", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, check=True).stdout
cols, rows = 12, 4
for p in range((len(want) + cols * rows - 1) // (cols * rows)):
    sheet = Image.new("RGB", (cols * 154, rows * 270), (255, 255, 255)); d = ImageDraw.Draw(sheet)
    for i, (f, k) in enumerate(want[p * cols * rows:(p + 1) * cols * rows]):
        x, y = (i % cols) * 154, (i // cols) * 270
        sheet.paste(Image.frombytes("RGB", (150, 266), raw[f * N:(f + 1) * N]), (x, y)); d.rectangle([x, y, x + 34, y + 14], fill=(0, 0, 0)); d.text((x + 3, y + 1), k, fill=(255, 255, 0))
    sheet.save(f"qa/final_{p + 1}.jpg", quality=85)
print(len(want), "frames")
