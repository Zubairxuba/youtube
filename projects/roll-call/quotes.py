"""Quoted speech -> lip-sync clips (rc<line>_<n>) + the Lua cue table (who, seconds after the shot starts, duration, clip)."""
import json, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LEAD = 0.08
Q = [  # (speaker, line, first word index, last word index)
 ("PaleMan",4,4,5),("Juno",4,6,6),("PaleMan",5,0,1),("Leo",5,2,3),("PaleMan",6,0,1),("Sam",6,4,4),("PaleMan",7,3,4),
 ("PaleMan",9,4,11),("Sam",10,0,1),("Leo",11,0,0),("PaleMan",13,0,2),("Leo",15,2,5),("PaleMan",16,0,2),("Juno",17,6,9),
 ("Sam",18,0,3),("Juno",18,4,5),("Leo",21,0,0),("Leo",21,3,11),("PaleMan",27,7,8),("Sam",29,11,11),("PaleMan",30,3,5),
 ("Leo",32,2,2),("Mom",35,10,12),("Sam",37,0,0)]
rows, n = {}, {}
for who, l, i0, i1 in Q:
    ws = W[str(l)]; s = SH[l-1]
    end_line = s["start"] + LEAD + (s["say"][1] - s["say"][0])
    t0 = ws[i0][1]; t1 = ws[i1 + 1][1] if i1 + 1 < len(ws) else end_line
    t1 = max(t1, t0 + 0.25)
    n[l] = n.get(l, 0) + 1; name = f"rc{l}_{n[l]}"
    subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", name, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
    rows.setdefault(l, []).append(f'{{"{who}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{name}"}}')
print("local TALK = {")
for l in sorted(rows): print(f"\t[{l}] = {{{', '.join(rows[l])}}},")
print("}")
