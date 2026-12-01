"""One camera beat per planned shot: force.json cuts at the start of these words (PLAN.md section 4). Run after timeline.py."""
import json
CUTS = {1: ["tomorrow's", "and"], 2: ["out"], 3: ["nothing"], 4: ["and"], 5: ["people", "all"], 6: ["never", "never#2"], 7: ["door"], 8: ["ice"], 9: ["was"],
        10: ["nobody"], 11: ["on", "their"], 12: ["leading"], 13: ["yours"], 14: ["and"], 15: ["never#2"], 16: [], 17: ["ten"], 18: ["groaned"], 19: ["my"], 20: [],
        21: ["hood"], 22: ["behind", "ice"], 23: ["no"], 24: ["pip"], 25: ["they"], 26: ["so"], 27: [], 28: ["walked"], 29: ["walking"]}
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
force = {}
for line, cuts in CUTS.items():
    out = []
    for c in cuts:
        word, _, n = c.partition("#")
        hits = [t for x, t in W[str(line)] if x == word]
        assert len(hits) >= int(n or 1), f"line {line}: {c} not in {[x for x, _ in W[str(line)]]}"
        out.append(round(hits[int(n or 1) - 1] - 0.05 - SH[line - 1]["start"], 3))
    force[str(line)] = out
    d = [b - a for a, b in zip([0] + out, out + [SH[line - 1]["end"] - SH[line - 1]["start"]])]
    if min(d) < 0.7: print(f"line {line}: short beat {[round(x, 2) for x in d]}")
json.dump(force, open("force.json", "w"))
print(sum(len(v) + 1 for v in force.values()), "beats")
