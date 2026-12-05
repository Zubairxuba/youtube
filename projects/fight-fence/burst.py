"""Timed stills during one live pass, for motion checks (first seconds, the half-second copy, walks). usage: burst.py <windowID> -> qa/burst_<n>.jpg"""
import json, subprocess, sys, time
from pathlib import Path
from PIL import Image, ImageDraw
HERE = Path(__file__).resolve().parent
B = json.loads((HERE / "beats.json").read_text())
beat = {f"{b['line']}.{b['k']}": b for b in B}
start = {b["line"]: b["start"] for b in B if b["k"] == 1}
stop = {b["line"]: b["stop"] for b in B}
want = [(f"t{t}", t + 0.05) for t in (0.0, 0.5, 1.0, 1.5)]
want += [(f"16+{i * 0.25:.2f}", start[16] + 0.1 + i * 0.25) for i in range(12)]
for n in (21, 22, 23, 24):
    want += [(f"{n}~{i}", start[n] + (stop[n] - start[n]) * (i + 0.5) / 5) for i in range(5)]
want += [("2.1", (beat["2.1"]["start"] + beat["2.1"]["stop"]) / 2)]
want += [("20.2", (beat["20.2"]["start"] + beat["20.2"]["stop"]) / 2)]
want.sort(key=lambda w: w[1])
if len(sys.argv) > 2:
    want = [w for w in want if w[1] < float(sys.argv[2])]
(HERE / "qa" / "burst").mkdir(exist_ok=True)
(HERE.parent.parent / "roblox" / "go.txt").write_text("go 0")
t0 = time.time() + 1.7
procs = []
for name, t in want:
    time.sleep(max(0, t0 + t - time.time()))
    out = HERE / "qa" / "burst" / f"{name}.png"
    procs.append((name, out, subprocess.Popen(["screencapture", "-x", "-o", f"-l{sys.argv[1]}", str(out)])))
CW = int(2118 * 9 / 16); CX = 8 + (4096 - CW) // 2
tiles = []
for name, out, p in procs:
    p.wait()
    im = Image.open(out).crop((CX, 392, CX + CW, 392 + 2118)).resize((216, 384))
    ImageDraw.Draw(im).text((6, 4), name, fill=(255, 0, 0))
    tiles.append(im)
for s in range(0, len(tiles), 14):
    sheet = Image.new("RGB", (216 * 7, 384 * 2), "black")
    for i, im in enumerate(tiles[s:s + 14]):
        sheet.paste(im, ((i % 7) * 216, (i // 7) * 384))
    sheet.save(HERE / "qa" / f"burst_{s // 14 + 1}.jpg", quality=85)
print(len(tiles), "stills")
