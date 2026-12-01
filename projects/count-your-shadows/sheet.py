"""usage: sheet.py <take.mp4> <out.png> [first_line last_line] -- one mid-shot frame per shot, found via the sync flash"""
import json, re, subprocess, sys, os
take, out = sys.argv[1], sys.argv[2]
a, b = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (1, 99)
r = subprocess.run(['ffmpeg', '-i', take, '-vf', 'scale=27:48,signalstats,metadata=print:key=lavfi.signalstats.YAVG', '-f', 'null', '-'], capture_output=True, text=True).stderr
ys = [float(x) for x in re.findall(r'YAVG=([\d.]+)', r)]
t0 = next(k for k, y in enumerate(ys) if y > 200) / 30 + 0.5
d = os.path.join(os.path.dirname(out) or '.', 'frames_tmp'); os.makedirs(d, exist_ok=True)
for f in os.listdir(d): os.remove(os.path.join(d, f))
for s in json.load(open('shots.json')):
    if a <= s['line'] <= b:
        t = t0 + s['start'] + (s['end'] - s['start']) * 0.55
        subprocess.run(['/opt/homebrew/opt/ffmpeg-full/bin/ffmpeg', '-v', 'error', '-y', '-ss', f'{t:.2f}', '-i', take, '-frames:v', '1', '-vf', f"scale=240:-1,drawtext=text='{s['line']}':x=8:y=8:fontsize=28:fontcolor=yellow", f"{d}/s{s['line']:02d}.png"])
n = len(os.listdir(d))
subprocess.run(f'ffmpeg -v error -y -pattern_type glob -i "{d}/s*.png" -vf tile={min(n,10)}x{(n+9)//10} {out}', shell=True)
print('t0', round(t0, 2), n, 'shots ->', out)
