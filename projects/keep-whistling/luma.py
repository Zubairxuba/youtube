# usage: python3 luma.py <capture.mp4> <go seconds> [until]   mean luma (0-255) of the 9:16 centre crop at each beat's midpoint
import json, re, subprocess, sys
v, go = sys.argv[1], float(sys.argv[2]); until = float(sys.argv[3]) if len(sys.argv) > 3 else 1e9
out = subprocess.run(["ffmpeg", "-i", v, "-vf", "crop='min(iw,ih*9/16)':ih,fps=20,scale=54:96,signalstats,metadata=print:key=lavfi.signalstats.YAVG", "-f", "null", "-"], capture_output=True, text=True).stderr
ys = [float(x) for x in re.findall(r"YAVG=([\d.]+)", out)]
start = float(sys.argv[4]) if len(sys.argv) > 4 else next(i for i, y in enumerate(ys) if y >= 40) / 20   # story start = first lit frame (as vcgrid.sh), or given when the capture opens lit
for b in json.load(open("beats.json")):
    m = (b["start"] + b["stop"]) / 2
    if m < go or m > until: continue
    i = int((start + m - go) * 20)
    if i < len(ys): print(f'{b["line"]}.{b["k"]:<3} t={m:5.1f}  luma {ys[i]:5.1f}')
