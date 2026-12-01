"""Quoted speech -> lip-sync clips (ft<line>_<n>) + the Part.lua timing block: TALK (who, start, duration, clip) and CUE (word times).
All seconds are relative to the line's shot start. Run after timeline.py; it rewrites part1/Part.lua between the TIMING markers."""
import json, re, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LINES = [l.strip() for l in open("script.txt") if l.strip()]
LEAD = 0.08
SPEAKERS = {6: ["Sam", "Mom"], 7: ["Sam"], 8: ["Otto"], 10: ["Otto", "Otto"], 11: ["Otto"], 18: ["Otto", "Otto"], 22: ["Otto", "Otto"], 23: ["Sam"],
            24: ["Otto", "Otto"], 36: ["Otto", "Otto"]}
CUES = {1: ["only"], 2: ["stopped"], 3: ["why"], 5: ["we"], 6: ["frowned", "who"], 7: ["give"], 8: ["midnight", "you"], 9: ["color"], 10: ["backward"], 11: ["wrong"],
        12: ["never"], 14: ["stepped"], 17: ["lights", "climbed"], 18: ["wood"], 19: ["sneakers", "hard"], 21: ["legs"], 22: ["now"], 23: ["hand"], 24: ["jumped"],
        26: ["chest", "neck"], 29: ["stretched", "chipped"], 30: ["stopped", "sneezed"], 31: ["balloon"], 33: ["knock", "desk"], 34: ["past"], 35: ["took"],
        36: ["always"], 38: ["holding"], 39: ["never"], 40: ["carousel", "family"]}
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
        t1 = max(t1, t0 + 0.25); clip = f"cr{line}_{n}"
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
