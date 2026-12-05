"""Review stills from one live rehearsal pass: writes roblox/go.txt ("go 0"; the Director polls it every 0.3 s and sets Go = read + 1.5 s),
then grabs Studio's WINDOW only (screencapture -l, never the whole screen) at the middle of every beat, crops the centre 9:16
strip of the viewport and builds contact sheets qa/sheet_<n>.jpg.  usage: studio/venv/bin/python stills.py <windowID>"""
import json, subprocess, sys, time
from pathlib import Path
from PIL import Image, ImageDraw
HERE = Path(__file__).resolve().parent
WID = sys.argv[1]
B = json.loads((HERE / "beats.json").read_text())
VX, VY, VW, VH = 8, 392, 4096, 2118          # viewport inside the Studio window (checked 2026-12-04, window 4112x2580)
CW = int(VH * 9 / 16); CX = VX + (VW - CW) // 2
(HERE.parent.parent / "roblox" / "go.txt").write_text("go 0")
t0 = time.time() + 1.5 + 0.2   # + half the Director's 0.3 s poll + bridge latency

shots = []
for b in B:
    key = f"{b['line']}.{b['k']}"
    when = t0 + (b["start"] + b["stop"]) / 2
    d = when - time.time()
    if d > 0:
        time.sleep(d)
    out = HERE / "qa" / "stills" / f"{key}.png"
    subprocess.run(["screencapture", "-x", "-o", f"-l{WID}", str(out)], check=True)
    shots.append((key, out))
tiles = []
for key, p in shots:
    im = Image.open(p).crop((CX, VY, CX + CW, VY + VH)).resize((216, 384))
    ImageDraw.Draw(im).text((6, 4), key, fill=(255, 0, 0))
    tiles.append(im)
if len(sys.argv) > 2:   # only these beats, as qa/fix_<n>.jpg
    want = sys.argv[2].split(",")
    tiles = [t for (k, _), t in zip(shots, tiles) if k in want]
PRE = "fix" if len(sys.argv) > 2 else "sheet"   # argv[2] = "1.1,22.4,..."
for s in range(0, len(tiles), 14):
    sheet = Image.new("RGB", (216 * 7, 384 * 2), "black")
    for i, im in enumerate(tiles[s:s + 14]):
        sheet.paste(im, ((i % 7) * 216, (i // 7) * 384))
    sheet.save(HERE / "qa" / f"{PRE}_{s // 14 + 1}.jpg", quality=85)
print(len(tiles), "stills;", (len(tiles) + 13) // 14, "sheets")
