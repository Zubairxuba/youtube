"""Frozen stills of named moments: python scrub2.py <T0> <out.jpg> name1 name2 ...   (the Studio client must be cycling the same list from T0, STEP 2.5 s each; see cyc.py)
T0 = workspace:GetServerTimeNow() at the start of the cycle (same Mac clock). One tile per name, 6 per row."""
import subprocess, sys, time
from PIL import Image, ImageDraw
from pathlib import Path
HERE = Path(__file__).resolve().parent
T0, out, keys, STEP = float(sys.argv[1]), sys.argv[2], sys.argv[3:], 2.5
wid = subprocess.run(["swift", str(HERE.parents[1] / "studio/bin/winid.swift")], capture_output=True, text=True).stdout.strip()
assert wid.isdigit() and wid != "0", "Studio window not on screen"
CW = int(2118 * 9 / 16); CX = 8 + (4096 - CW) // 2
n = len(keys)
TW, TH, COLS = 270, 480, 6
sheet = Image.new("RGB", (TW * min(n, COLS), TH * ((n + COLS - 1) // COLS)))
(HERE / "qa/scrub").mkdir(parents=True, exist_ok=True)
for k, key in enumerate(keys):
    m = max(0, int((time.time() - T0 - (k * STEP + 1.7)) // (n * STEP)) + 1)
    time.sleep(max(0, T0 + (m * n + k) * STEP + 1.7 - time.time()))
    f = HERE / "qa/scrub" / f"{key}.png"
    subprocess.run(["screencapture", "-x", "-o", f"-l{wid}", str(f)], check=True)
    im = Image.open(f).crop((CX, 392, CX + CW, 392 + 2118)).resize((TW, TH)).convert("RGB")
    ImageDraw.Draw(im).text((6, 4), key, fill=(255, 0, 0))
    sheet.paste(im, ((k % COLS) * TW, (k // COLS) * TH))
sheet.save(HERE / out, quality=88)
print("saved", out)
