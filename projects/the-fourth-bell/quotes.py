"""Quoted speech -> lip-sync clips (fb<line>_<n>) + the Lua cue table (who, seconds after the shot starts, duration, clip)."""
import json, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LEAD = 0.08
Q = [  # (speaker, line, first word index, last word index)
 ("Juno",3,4,9),("Leo",4,2,7),("Sam",7,0,2),("Leo",7,3,5),("Mom",8,8,10),("Mom",12,0,7),("Sam",15,0,1),("Juno",16,7,10),
 ("PaleMan",19,0,1),("PaleMan",19,4,6),("Juno",23,0,9),("Juno",24,0,6),("Sam",25,0,3),("Juno",25,4,8),("PaleMan",28,0,7),
 ("Leo",29,4,5),("Leo",36,0,3),("Sam",36,4,5),("Sam",36,8,10),("Juno",37,3,6)]
rows, n = {}, {}
for who, l, i0, i1 in Q:
    ws = W[str(l)]; s = SH[l-1]
    end_line = s["start"] + LEAD + (s["say"][1] - s["say"][0])
    t0 = ws[i0][1]; t1 = ws[i1 + 1][1] if i1 + 1 < len(ws) else end_line
    t1 = max(t1, t0 + 0.25)
    n[l] = n.get(l, 0) + 1; name = f"fb{l}_{n[l]}"
    subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", name, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
    rows.setdefault(l, []).append(f'{{"{who}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{name}"}}')
print("local TALK = {")
for l in sorted(rows): print(f"\t[{l}] = {{{', '.join(rows[l])}}},")
print("}")
