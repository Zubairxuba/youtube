"""Keep Rocking look test: `python looktest.py N` grabs Studio's window (viewport set by B3R.stage(N)), crops 9:16.
`python looktest.py sheet` builds reference/visual_gap_2026-12-08/rocking_looktest.jpg from stills 1-4."""
import subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
Q = HERE / "qa"
VX, VY, VW, VH = 6, 392, 4100, 1954  # Studio's viewport inside its window, in pixels
if sys.argv[1] == "sheet":
    sheet = Image.new("RGB", (4 * 413 + 8, 764), "white")
    f = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 22)
    ImageDraw.Draw(sheet).text((8, 8), "KEEP ROCKING:  1 opening   2 the square and the ropes   3 the fist   4 tonight, over the church", fill="black", font=f)
    for i in range(4):
        sheet.paste(Image.open(Q / f"look{i + 1}.png").resize((405, 720)), (8 + i * 413, 44))
    sheet.save(ROOT / "reference/visual_gap_2026-12-08/rocking_looktest.jpg", quality=88)
else:
    wid = subprocess.run(["swift", str(ROOT / "studio/bin/winid.swift")], capture_output=True, text=True).stdout.strip()
    assert wid.isdigit() and wid != "0", "Studio window not on screen"
    subprocess.run(["screencapture", "-x", "-o", f"-l{wid}", str(Q / "win.png")], check=True)
    cw = VH * 9 // 16
    x = VX + (VW - cw) // 2
    Image.open(Q / "win.png").convert("RGB").crop((x, VY, x + cw, VY + VH)).resize((540, 960)).save(Q / f"look{sys.argv[1]}.png")
