#!/bin/bash
# re-still changed shots only: play from <from> s and grab the named beats (Studio window only). Studio in Play, fresh.  usage: ./restill.sh 79 22.4,26.1
cd "$(dirname "$0")"; rm -f ../../roblox/go.txt; mkdir -p qa/restill
./wait_idle.sh "${IDLE:-60}" || { echo "NO IDLE WINDOW"; exit 1; }
caffeinate -u -t 5; ./show_studio.sh; sleep 4
wid=$(swift ../../studio/bin/winid.swift); [[ "$wid" =~ ^[1-9][0-9]*$ ]] || { echo "Studio window not on screen"; exit 1; }
caffeinate -du -t 120 &
../../studio/venv/bin/python - "$wid" "$1" "$2" <<'P'
import json, subprocess, sys, time
from pathlib import Path
from PIL import Image, ImageDraw
wid, frm, want = sys.argv[1], float(sys.argv[2]), sys.argv[3].split(",")
B = [b for b in json.load(open("beats.json")) if f"{b['line']}.{b['k']}" in want]
Path("../../roblox/go.txt").write_text(f"go {frm}")
t0 = time.time() + 1.7 - frm
CW = int(2118 * 9 / 16); CX = 8 + (4096 - CW) // 2
tiles = []
for b in B:
    key = f"{b['line']}.{b['k']}"
    time.sleep(max(0, t0 + (b["start"] + b["stop"]) / 2 - time.time()))
    out = f"qa/restill/{key}.png"
    subprocess.run(["screencapture", "-x", "-o", f"-l{wid}", out], check=True)
    tiles.append((key, out))
sheet = Image.new("RGB", (216 * len(tiles), 384))
for i, (k, p) in enumerate(tiles):
    im = Image.open(p).crop((CX, 392, CX + CW, 392 + 2118)).resize((216, 384)); ImageDraw.Draw(im).text((6, 4), k, fill=(255, 0, 0)); sheet.paste(im, (i * 216, 0))
sheet.save("qa/restill.jpg", quality=85)
P
rm -f ../../roblox/go.txt
