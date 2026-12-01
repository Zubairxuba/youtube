"""Quoted speech -> lip-sync clips (fb<line>_<n>) + the Lua cue table (who, seconds after the shot starts, duration, clip)."""
import json, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LEAD = 0.08
Q = [  # (speaker, line, first word index, last word index) over script.txt words
 ("Juno",10,0,7),("Sam",11,0,7),("Zest",13,0,1),("Zest",13,5,10),("Juno",15,4,4),("Juno",15,7,9),("Juno",19,9,12),("Juno",21,0,1),
 ("Sam",23,5,7),("Zest",24,5,8),("Zest",26,0,11),("Sam",28,0,1),("Zest",30,6,11),("Juno",33,4,4),("Juno",34,0,10),
 ("Sam",35,8,8),("Sam",35,11,12),("Juno",35,13,14),("Juno",35,17,26)]
rows, n = {}, {}
for who, l, i0, i1 in Q:
    ws = W[str(l)]; s = SH[l-1]
    end_line = s["start"] + LEAD + (s["say"][1] - s["say"][0])
    t0 = ws[i0][1]; t1 = ws[i1 + 1][1] if i1 + 1 < len(ws) else end_line
    t1 = max(t1, t0 + 0.25)
    n[l] = n.get(l, 0) + 1; name = f"lz{l}_{n[l]}"
    subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", name, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
    rows.setdefault(l, []).append(f'{{"{who}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{name}"}}')
print("local TALK = {")
for l in sorted(rows): print(f"\t[{l}] = {{{', '.join(rows[l])}}},")
print("}")
