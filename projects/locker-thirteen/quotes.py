"""Quoted speech -> lip-sync clips (rc<line>_<n>) + the Lua cue table (who, seconds after the shot starts, duration, clip)."""
import json, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LEAD = 0.08
Q = [  # (speaker, line, first word index, last word index)
 ("Leo",5,2,11),("Juno",6,4,7),("Sam",7,0,0),("Juno",7,1,9),("Leo",8,6,8),("Leo",11,6,7),("Leo",15,4,4),("Leo",15,9,10),
 ("Sam",18,0,2),("Leo",18,3,6),("Leo",20,7,7),("PaleMan",22,4,6),("PaleMan",24,0,9),("Sam",25,0,2),("PaleMan",25,3,10),
 ("Sam",26,0,0),("Sam",27,0,2),("Sam",28,0,2),("Sam",29,0,0),("Leo",30,4,13),("PaleMan",32,5,6),("Leo",34,13,15),
 ("Juno",35,13,16),("Mom",37,7,8)]
rows, n = {}, {}
for who, l, i0, i1 in Q:
    ws = W[str(l)]; s = SH[l-1]
    end_line = s["start"] + LEAD + (s["say"][1] - s["say"][0])
    t0 = ws[i0][1]; t1 = ws[i1 + 1][1] if i1 + 1 < len(ws) else end_line
    t1 = max(t1, t0 + 0.25)
    n[l] = n.get(l, 0) + 1; name = f"lk{l}_{n[l]}"
    subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", name, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
    rows.setdefault(l, []).append(f'{{"{who}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{name}"}}')
print("local TALK = {")
for l in sorted(rows): print(f"\t[{l}] = {{{', '.join(rows[l])}}},")
print("}")
