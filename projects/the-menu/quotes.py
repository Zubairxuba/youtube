"""Quoted speech -> lip-sync clips (fb<line>_<n>) + the Lua cue table (who, seconds after the shot starts, duration, clip)."""
import json, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LEAD = 0.08
Q = [  # (speaker, line, first word index, last word index) over script.txt words
 ("Sam",9,0,6),("Sam",13,0,8),("Leo",14,2,8),("Sam",18,0,6),("Whip",19,7,10),("Sam",21,0,1),("Leo",22,4,7),("Whip",22,12,17),
 ("Whip",25,4,8),("Sam",26,8,10),("Juno",27,2,8),("Whip",28,0,7),("Whip",28,13,19),("Sam",29,4,5),("Juno",33,3,6),("Sam",33,7,9),
 ("Leo",34,2,6),("Mom",38,0,7)]
rows, n = {}, {}
for who, l, i0, i1 in Q:
    ws = W[str(l)]; s = SH[l-1]
    end_line = s["start"] + LEAD + (s["say"][1] - s["say"][0])
    t0 = ws[i0][1]; t1 = ws[i1 + 1][1] if i1 + 1 < len(ws) else end_line
    t1 = max(t1, t0 + 0.25)
    n[l] = n.get(l, 0) + 1; name = f"mn{l}_{n[l]}"
    subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", name, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
    rows.setdefault(l, []).append(f'{{"{who}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{name}"}}')
print("local TALK = {")
for l in sorted(rows): print(f"\t[{l}] = {{{', '.join(rows[l])}}},")
print("}")
