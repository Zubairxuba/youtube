"""Quoted speech -> lip-sync clips (ft<line>_<n>) + the Part.lua timing block: TALK (who, start, duration, clip) and CUE (word times).
All seconds are relative to the line's shot start. Run after timeline.py; it rewrites part1/Part.lua between the TIMING markers."""
import json, re, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LINES = [l.strip() for l in open("script.txt") if l.strip()]
LEAD = 0.08
SPEAKERS = {7: ["Leo19", "Sam"], 10: ["Leo39", "Leo39"], 12: ["Dottie", "Dottie"], 17: ["Sam"], 18: ["Dottie"], 19: ["Sam", "Dottie"], 20: ["Leo39"],
            25: ["Leo29", "Leo29"], 26: ["Sam19", "Sam19"], 32: ["Dottie", "Dottie"], 34: ["Sam24"], 35: ["Dottie", "Dottie"]}
CUES = {1: ["slide", "nineteen"], 2: ["ten", "candles", "gone"], 3: ["back", "ladder"], 4: ["nine", "same", "inch"], 5: ["three", "april", "dottie"], 6: ["slide", "o'clock"],
        7: ["stop"], 8: ["twenty-nine", "sneakers", "split"], 9: ["thirty-nine", "knees", "grey"], 10: ["sand", "hands", "sam", "mom"], 11: ["stood"], 12: ["one", "stick"],
        13: ["but"], 14: ["pink"], 15: ["heads"], 16: ["sammy", "only"], 18: ["push", "pays"], 19: ["birthday"], 20: ["no"], 21: ["twelve", "pushed", "slide"],
        22: ["thirty-eight", "ten", "tight"], 23: ["thirty-five", "thirteen", "cracked"], 24: ["thirty", "eighteen", "popped"], 27: ["twenty-seven", "twenty-one", "push", "twenty-four"],
        28: ["go", "matched", "inch"], 29: ["ten", "sleepovers", "last"], 30: ["cried", "bench"], 31: ["photo", "three", "leo", "her"], 33: ["dottie", "waiting"],
        35: ["asked", "busy"], 36: ["truck", "twelve"], 37: ["sixty", "leo", "sleeves"], 38: ["slide", "birthdays", "give"]}
NAME = {}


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
        t1 = max(t1, t0 + 0.25); clip = f"sl{line}_{n}"
        subprocess.run(["../../studio/venv/bin/python", "../../studio/lips.py", clip, "final/narration.mp3", f"{t0:.3f}", f"{t1:.3f}"], check=True, capture_output=True)
        talk.setdefault(line, []).append(f'{{"{name}", {t0 - s["start"]:.2f}, {t1 - t0:.2f}, "{clip}"}}')
cue = {}
for line, words in CUES.items():
    for w in words:
        hits = [t for x, t in W[str(line)] if x == w]
        assert hits, f"line {line}: word {w!r} not found"
        cue.setdefault(line, []).append(f'["{w}"] = {hits[0] - SH[line - 1]["start"]:.2f}')
block = "--<TIMING>\nlocal CUE = {\n" + "".join(f"\t[{l}] = {{{', '.join(v)}}},\n" for l, v in sorted(cue.items())) + "}\nlocal TALK = {\n"
block += "".join(f"\t[{l}] = {{{', '.join(v)}}},\n" for l, v in sorted(talk.items())) + "}\n--</TIMING>"
p = open("part1/Part.lua").read()
p = re.sub(r"--<TIMING>.*?--</TIMING>", lambda m: block, p, flags=re.S)
open("part1/Part.lua", "w").write(p)
print(f"{sum(len(v) for v in talk.values())} clips, cues for {len(cue)} lines")
