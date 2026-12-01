"""One-screen summary of qa/camlog.txt: run after a rehearsal."""
import re
from collections import Counter
t = open("qa/camlog.txt").read().splitlines()
q = [l for l in t if "[CAMQA]" in l]
kv = [dict(re.findall(r"(\w+)=(\S+)", l)) | {"key": l.split()[1], "size": l.split()[2], "who": l.split()[3]} for l in q]
print(len(q), "CAMQA,", sum("[CAMKEY]" in l for l in t), "CAMKEY")
for k in ("move", "angle", "safe916", "blocked"):
    print(k, Counter(x.get(k) for x in kv).most_common(8))
for l in t:
    if re.search(r"OVERLAP|SLIDE|STAGELATE|BLOCKER|FACECHK|ARMGUARD", l): print(l[:150])
for x in kv:
    bad = []
    if x.get("safe916") == "0": bad.append("safe")
    if "X" in x.get("occ", "") + x.get("seen", ""): bad.append("occ " + x["occ"][:8] + " seen " + x["seen"])
    if float(x.get("htop", 9)) < 0.03: bad.append("htop " + x["htop"])
    if bad: print(x["key"], x["size"], x["who"], "dist", x["dist"], "frac", x["frac"], "nx", x["nx"], "ny", x["ny"], "|", ", ".join(bad))
print("face/frac by beat:", " ".join(f"{x['key']}:{x['frac']}" for x in kv if x["size"] != "insert"))
