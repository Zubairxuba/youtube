"""Cut each rehearsal segment to the story (from the white flash to the next segment / the end), then run the motion gate."""
import json, re, subprocess, sys
END = json.load(open("shots.json"))[-1]["end"]
segs = [a.rsplit("@", 1) for a in sys.argv[1:]]
outs = []
for i, (v, frm) in enumerate(segs):
    frm = float(frm); nxt = float(segs[i + 1][1]) if i + 1 < len(segs) else END
    r = subprocess.run(["ffmpeg", "-i", v, "-vf", "scale=27:48,signalstats,metadata=print", "-f", "null", "-"], capture_output=True, text=True).stderr
    ts = [float(x) for x in re.findall(r"pts_time:([\d.]+)", r)]; ys = [float(x) for x in re.findall(r"YAVG=([\d.]+)", r)]
    fl = next(t for t, y in zip(ts, ys) if y > 200)
    out = f"qa/_trim{i}.mp4"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{fl + 0.6:.2f}", "-i", v, "-t", f"{min(nxt - frm, ts[-1] - fl - 0.7):.2f}", "-vf", "crop=ih*9/16:ih,fps=30", "-an", out], check=True)
    outs.append(out); print(out, "story", frm)
lst = "qa/_list.txt"; open(lst, "w").write("".join(f"file '{o[3:]}'\n" for o in outs))
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", lst, "-c", "copy", "qa/_reh.mp4"], check=True)
