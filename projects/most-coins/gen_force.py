"""force.json from the camera count per line in part1/Part.lua: each line is cut into exactly #CAM[line] beats
(one camera per beat, so a camera never repeats by cycling). Cuts snap to the word start nearest the even split.
Run after timeline.py, before make_timeline_lua.py."""
import json, re
HERE = __import__("pathlib").Path(__file__).resolve().parent
part = (HERE / "part1/Part.lua").read_text()
cam = part[part.index("local CAM = {"):part.index("-- END CAM")]
# hand-picked cuts so a beat holds its own action: {line: [per cut: word index (0-based) where the next beat starts,
# or (index, +/- seconds), or a float = seconds into the line]}
WORDCUTS = {1: [8], 3: [9, 13], 4: [6], 5: [5], 6: [6], 7: [7], 8: [7, 2.22], 9: [9], 10: [8, 11], 11: [(6, -0.05)], 13: [4, 10], 14: [5, 14], 15: [8], 16: [5],
            17: [9, (12, -0.3)], 18: [6], 20: [8], 22: [2], 24: [9], 25: [2], 26: [13], 28: [0.85, 1.45], 30: [8], 34: [4, 8], 36: [2.15],
            38: [9, 12], 40: [7], 42: [2]}
counts = {}
for m in re.finditer(r"^\t\[(\d+)\] = \{(.*)\},?$", cam, re.M):
    body = m.group(2)
    # top-level beat entries = calls of med/full/close/react/two/ins/keys at nesting depth 0
    depth, n, i = 0, 0, 0
    while i < len(body):
        c = body[i]
        if c in "({":
            if depth == 0 and c == "(":
                n += 1
            depth += 1
        elif c in ")}":
            depth -= 1
        i += 1
    counts[int(m.group(1))] = n
shots = json.loads((HERE / "shots.json").read_text())
words = json.loads((HERE / "words_full.json").read_text())
force = {}
for s in shots:
    n = counts.get(s["line"], 1)
    if n <= 1:
        force[str(s["line"])] = []
        continue
    dur = s["end"] - s["start"]
    starts = [t - s["start"] - 0.05 for _, t in words[str(s["line"])][1:]]
    cuts = []
    picks = WORDCUTS.get(s["line"])
    assert picks is None or len(picks) == n - 1, f"line {s['line']}: {n} cameras but {len(picks)} word cuts"
    for k in range(1, n):
        want = dur * k / n
        best = min(starts, key=lambda t: abs(t - want)) if starts else want
        if picks:
            c = picks[k - 1]
            if isinstance(c, float):
                best = c
            else:
                i, off = c if isinstance(c, tuple) else (c, 0.0)
                best = words[str(s["line"])][i][1] - s["start"] - 0.05 + off
        if cuts and best <= cuts[-1] + 0.45:
            best = cuts[-1] + 0.6 if picks else want
        cuts.append(round(max(0.6, min(dur - 0.45, best)), 3))
    force[str(s["line"])] = cuts
(HERE / "force.json").write_text(json.dumps(force, indent=1))
print({k: len(v) + 1 for k, v in force.items()})
