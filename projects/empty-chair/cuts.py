"""One camera beat per planned shot: line n gets as many cuts as part1/Part.lua has cameras (N), at the word start nearest each even split.
Run after timeline.py (writes force.json), then make_timeline_lua.py."""
import json
N = [4,3,3,5,4,3,3,4,3,3,4,3,3,3,4,3,3,3,3,3,2,4,3,3,3,4,2,3,3,3,3,4]   # beats per line, from the CAM table
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
force = {}
for k, n in enumerate(N):
    s = SH[k]; dur = s["end"] - s["start"]
    starts = [t - 0.05 - s["start"] for _, t in W[str(k + 1)]]
    out, last = [], 0.0
    for i in range(1, n):
        left = n - i
        ok = [t for t in starts if t >= last + 0.7 and t <= dur - 0.7 * left]
        t = min(ok, key=lambda t: abs(t - dur * i / n)) if ok else dur * i / n
        out.append(round(t, 3)); last = t
    force[str(k + 1)] = out
    d = [b - a for a, b in zip([0] + out, out + [dur])]
    if min(d) < 0.65 or max(d) > 2.6: print(f"line {k+1}: beats {[round(x, 2) for x in d]}")
json.dump(force, open("force.json", "w"))
print(sum(N), "beats")
