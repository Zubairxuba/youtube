"""Print the Luau for the Studio client that cycles the story through the beats' first/last frames: python cyc.py 1.1,1.2 ...   (names a = first, b = last)
Output: line 1 = names (for scrub2.py), line 2 = the Luau (paste into execute_luau, datamodel Client; it returns T0)."""
import json, sys
beats = {f"{b['line']}.{b['k']}": b for b in json.load(open("beats.json"))}
names, times = [], []
for w in sys.argv[1].split(","):
    key, _, which = w.partition(":")
    b = beats[key]
    for part in (which or "ab"):
        names.append(f"{key}{part}")
        times.append(round(b["start"] + 0.13, 3) if part == "a" else round(b["stop"] - 0.08, 3) if part == "b" else round((b["start"] + b["stop"]) / 2, 3))
print(" ".join(names))
print("local times = {" + ",".join(map(str, times)) + "}")
