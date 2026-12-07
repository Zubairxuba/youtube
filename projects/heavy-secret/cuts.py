"""Beats per line: at least the planned shots where the line is long enough, about one cut a second. Writes force.json.
Run after timeline.py, then make_timeline_lua.py."""
import json
P = [4,3,3,3,3,3,4,3,3,4,3,4,4,3,4,3,3,3,4,4,4,4,3,4,4,3,3,4,3,3,4,4,3,4,4,4,4,4,4]   # planned shots per line in Part.lua
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
force = {}
for k, planned in enumerate(P):
    s = SH[k]; dur = s["end"] - s["start"]
    n = max(round(dur / 1.1), min(planned, int(dur / 0.8)), 1)
    starts = [t - 0.05 - s["start"] for _, t in W[str(k + 1)]]
    out, last = [], 0.0
    for i in range(1, n):
        left = n - i
        if k == 0 and i == 1: t = 1.3          # the opening shot holds the rule sign
        else:
            ok = [t for t in starts if t >= last + 0.7 and t <= dur - 0.7 * left]
            t = min(ok, key=lambda t: abs(t - (last + (dur - last) / (left + 1)))) if ok else last + (dur - last) / (left + 1)
        out.append(round(t, 3)); last = t
    force[str(k + 1)] = out
    d = [b - a for a, b in zip([0] + out, out + [dur])]
    if min(d) < 0.65 or max(d) > 1.8 or n < planned: print(f"line {k+1}: {n}/{planned} beats {[round(x, 2) for x in d]}")
assert len(force) == len(SH)
json.dump(force, open("force.json", "w"))
print(sum(len(v) + 1 for v in force.values()), "beats")
