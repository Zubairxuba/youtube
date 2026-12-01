"""Quoted speech -> lip-sync clips (ft<line>_<n>) + the Part.lua timing block: TALK (who, start, duration, clip) and CUE (word times).
All seconds are relative to the line's shot start. Run after timeline.py; it rewrites part1/Part.lua between the TIMING markers."""
import json, re, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LINES = [l.strip() for l in open("script.txt") if l.strip()]
LEAD = 0.08
SPEAKERS = {11: ["Mom"], 17: ["Leo"], 19: ["Juno"], 20: ["Sam"], 27: ["Mom"], 28: ["Sam"], 31: ["Mom", "Sam"]}
CUES = {1: ["vanishes"], 2: ["doubles"], 3: ["who"], 4: ["two", "four", "eight", "sixteen", "tonight"], 9: ["she"], 10: ["tacos"], 11: ["go"],
        12: ["promised"], 14: ["just"], 15: ["changing", "never"], 16: ["five", "came"], 18: ["first"], 19: ["promised"], 20: ["ran"],
        21: ["twelve", "five"], 23: ["see"], 25: ["sat", "ate"], 26: ["floated"], 30: ["still"], 31: ["almost"], 32: ["holding"], 33: ["tree"],
        36: ["we"], 37: ["tonight"]}
NAME = {(1, "vanishes"): "vanish"}


def spans(text):
    """[(first word index, last word index)] of each quoted stretch in a script line."""
    out, start = [], None
    for i, w in enumerate(text.split()):
        if w.startswith('"') and start is None:
            start = i
        if start is not None and re.search(r'"[.,?!]*$', w) and (len(w) > 1):
            out.append((start, i)); start = None
    return out


talk = {}
for line, who in SPEAKERS.items():
    ws, s, sp = W[str(line)], SH[line - 1], spans(LINES[line - 1])
    assert len(sp) == len(who), f"line {line}: {len(sp)} quotes, {len(who)} speakers"
    end_line = s["start"] + LEAD + (s["say"][1] - s["say"][0])
    for n, ((i0, i1), name) in enumerate(zip(sp, who), 1):
        t0 = ws[i0][1]; t1 = ws[i1 + 1][1] if i1 + 1 < len(ws) else end_line
        t1 = max(t1, t0 + 0.25); clip = f"ft{line}_{n}"
        subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", clip, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
        talk.setdefault(line, []).append(f'{{"{name}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{clip}"}}')
cue = {}
for line, words in CUES.items():
    for w in words:
        hits = [t for x, t in W[str(line)] if x == w]
        assert hits, f"line {line}: word {w!r} not found"
        cue.setdefault(line, []).append(f'{NAME.get((line, w), w)} = {hits[0] - SH[line - 1]["start"]:.2f}')
block = "--<TIMING>\nlocal CUE = {\n" + "".join(f"\t[{l}] = {{{', '.join(v)}}},\n" for l, v in sorted(cue.items())) + "}\nlocal TALK = {\n"
block += "".join(f"\t[{l}] = {{{', '.join(v)}}},\n" for l, v in sorted(talk.items())) + "}\n--</TIMING>"
p = open("part1/Part.lua").read()
p = re.sub(r"--<TIMING>.*?--</TIMING>", lambda m: block, p, flags=re.S)
open("part1/Part.lua", "w").write(p)
print(f"{sum(len(v) for v in talk.values())} clips, cues for {len(cue)} lines")
