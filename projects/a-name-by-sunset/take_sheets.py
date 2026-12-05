"""Contact sheets from a take: the middle frame of every beat (9:16 centre strip). usage: take_sheets.py <take.mp4> [from_line] [to_line]"""
import json, re, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw
HERE = Path(__file__).resolve().parent
take = sys.argv[1]; lo = int(sys.argv[2]) if len(sys.argv) > 2 else 1; hi = int(sys.argv[3]) if len(sys.argv) > 3 else 99
r = subprocess.run(["ffmpeg", "-i", take, "-vf", "scale=27:48,signalstats,metadata=print:key=lavfi.signalstats.YAVG", "-f", "null", "-"], capture_output=True, text=True).stderr
ys = [float(x) for x in re.findall(r"YAVG=([\d.]+)", r)]
flash = float(sys.argv[4]) if len(sys.argv) > 4 else next(k for k, y in enumerate(ys) if y > 200) / 30
t0 = flash if len(sys.argv) > 4 else flash + 0.724
W, H = map(int, subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", take], capture_output=True, text=True).stdout.strip().split(",")[:2])
sw = round(H * 9 / 16) // 2 * 2; x0 = (W - sw) // 2
out = HERE / "qa" / "tk"; out.mkdir(parents=True, exist_ok=True)
tiles = []
for b in json.load(open(HERE / "beats.json")):
    if not lo <= b["line"] <= hi: continue
    t = t0 + (b["start"] + b["stop"]) / 2
    p = out / f"{b['line']}.{b['k']}.jpg"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t:.3f}", "-i", take, "-frames:v", "1", "-vf", f"crop={sw}:{H}:{x0}:0,scale=216:384", str(p)], check=True)
    im = Image.open(p); ImageDraw.Draw(im).text((6, 4), f"{b['line']}.{b['k']}", fill=(255, 0, 0)); tiles.append(im)
for s in range(0, len(tiles), 14):
    sheet = Image.new("RGB", (216 * 7, 384 * 2), "black")
    for i, im in enumerate(tiles[s:s + 14]): sheet.paste(im, ((i % 7) * 216, (i // 7) * 384))
    sheet.save(HERE / "qa" / f"tk_{lo}_{s // 14 + 1}.jpg", quality=85)
print(f"flash {flash:.2f}s, {len(tiles)} stills, {(len(tiles) + 13) // 14} sheets")
