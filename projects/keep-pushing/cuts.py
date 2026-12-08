"""About one cut a second (0.8-1.2 s in the first 10 s), on word starts. Writes force.json. Run after timeline.py."""
import json, math
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
force = {}
for s in SH:
    dur = s["end"] - s["start"]
    n = max(math.ceil(dur / 1.05) if s["start"] < 10 else round(dur / 1.15), 1)
    if s["line"] == len(SH): n = 3   # the ending holds
    starts = [t - 0.05 - s["start"] for _, t in W[str(s["line"])]]
    out, last = [], 0.0
    for i in range(1, n):
        left = n - i
        want = last + (dur - last) / (left + 1)
        ok = [t for t in starts if last + 0.7 <= t <= dur - 0.7 * left and abs(t - want) <= 0.35]
        t = min(ok, key=lambda t: abs(t - want)) if ok else want
        out.append(round(t, 3)); last = t
    force[str(s["line"])] = out
    d = [b - a for a, b in zip([0] + out, out + [dur])]
    assert min(d) >= 0.65 and (max(d) <= 1.3 or s["start"] >= 10), (s["line"], d)
force["1"] = [1.15, 2.0, 2.9, 3.75]   # the sign holds; 1.5 lands on the lurch
json.dump(force, open("force.json", "w"))
print(sum(len(v) + 1 for v in force.values()), "beats", {k: len(v) + 1 for k, v in force.items()})
