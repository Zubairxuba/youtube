"""Frozen-frame stills of named beats: python scrub.py <T0> 2.3,9.1  (the client must be cycling the same list, see PLAN.md 'scrub')."""
import subprocess, sys, time
from PIL import Image, ImageDraw
from pathlib import Path
HERE = Path(__file__).resolve().parent
T0, keys, STEP = float(sys.argv[1]), sys.argv[2].split(","), 2.5
wid = subprocess.run(["swift", str(HERE.parents[1] / "studio/bin/winid.swift")], capture_output=True, text=True).stdout.strip()
assert wid.isdigit() and wid != "0", "Studio window not on screen"
CW = int(2118 * 9 / 16); CX = 8 + (4096 - CW) // 2
n = len(keys)
sheet = Image.new("RGB", (216 * min(n, 8), 384 * ((n + 7) // 8)))
for k, key in enumerate(keys):
    m = max(0, int((time.time() - T0 - (k * STEP + 1.8)) // (n * STEP)) + 1)
    time.sleep(max(0, T0 + (m * n + k) * STEP + 1.8 - time.time()))
    out = HERE / "qa/scrub" / f"{key}.png"
    subprocess.run(["screencapture", "-x", "-o", f"-l{wid}", str(out)], check=True)
    im = Image.open(out).crop((CX, 392, CX + CW, 392 + 2118)).resize((216, 384)).convert("RGB")
    ImageDraw.Draw(im).text((6, 4), key, fill=(255, 0, 0))
    sheet.paste(im, ((k % 8) * 216, (k // 8) * 384))
sheet.save(HERE / "qa/scrub.jpg", quality=85)
