"""One-frame strays hide at cuts and no other check catches them (Keep Pushing, 2026-12-09). Run in the project folder:
    ../../studio/venv/bin/python ../../studio/templates/cutsheet.py full_video.mp4   -> qa/cuts_*.jpg, frames c-2..c+1 of every cut
Look at every tile. Repair with repairs.json {"hold": [[frame, frame + 1]]}."""
import json, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw

W, H, PER = 180, 320, 13   # 13 cuts a sheet, one cut per row of 4
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", sys.argv[1], "-vf", f"fps=30,scale={W}:{H},format=rgb24", "-f", "rawvideo", "-"],
                     capture_output=True, check=True).stdout
v = np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3)
d = np.r_[0, np.abs(np.diff(v.astype(np.int16), axis=0)).mean((1, 2, 3))]
cuts = []
for b in json.load(open("beats.json"))[1:]:
    e = int(round(b["start"] * 30))
    cuts.append((f"{b['line']}.{b['k']}", max(range(max(1, e - 4), min(len(v), e + 5)), key=lambda i: d[i])))
for s in range(0, len(cuts), PER):
    part = cuts[s:s + PER]
    sheet = Image.new("RGB", (4 * (W + 2), len(part) * (H + 2)))
    for row, (name, c) in enumerate(part):
        for col, f in enumerate((c - 2, c - 1, c, c + 1)):
            im = Image.fromarray(v[min(max(f, 0), len(v) - 1)])
            dr = ImageDraw.Draw(im); dr.rectangle([0, 0, 80, 12], fill=(0, 0, 0)); dr.text((2, 1), f"{name} f{f}", fill=(255, 255, 0))
            sheet.paste(im, (col * (W + 2), row * (H + 2)))
    sheet.save(f"qa/cuts_{s // PER + 1}.jpg", quality=88)
print(f"{len(cuts)} cuts -> {(len(cuts) + PER - 1) // PER} sheets in qa/")
