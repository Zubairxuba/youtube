"""Quoted speech -> lip-sync clips (fn<line>_<n>) + the Part.lua timing block: TALK (who, start, duration, clip) and CUE (word times).
All seconds are relative to the line's shot start. Run after timeline.py; it rewrites part1/Part.lua between the TIMING markers."""
import json, re, subprocess
W = json.load(open("words_full.json")); SH = json.load(open("shots.json"))
LINES = [l.strip() for l in open("script.txt") if l.strip()]
LEAD = 0.08
SPEAKERS = {2: ["Mom"], 4: ["Juno"], 5: ["Mom"], 6: ["Sam"], 9: ["Sam", "Mom"], 13: ["Sam", "Mom"], 20: ["Sam", "Sam"], 21: ["Mom"], 28: ["Mom", "Mom"],
            31: ["Sam", "Sam"], 35: ["Mom", "Mom"], 36: ["Sam"], 38: ["Otto"], 39: ["Sam", "Sam"], 40: ["Mom"], 41: ["Leo"], 43: ["Mom", "Sam"]}
CUES = {1: ["doubles", "midnight"], 2: ["fine"], 3: ["two", "toothache", "twice"], 4: ["give", "equal"], 5: ["hiding"], 6: ["gumball"],
        7: ["two", "four", "monday", "five"], 8: ["fell", "snapped"], 9: ["hurts", "give"], 10: ["half", "quarter", "nothing"], 11: ["best"], 12: ["long"],
        14: ["wednesday", "friday", "plate"], 15: ["peeked", "arm"], 16: ["black", "shoulder"], 17: ["dropped", "math"], 18: ["took", "hid"],
        19: ["sixty-four", "kill"], 20: ["eleven", "give"], 21: ["yanked", "kill"], 22: ["equal"], 23: ["split", "bruise"], 24: ["thirty-two"],
        25: ["opened", "pour"], 26: ["rolled", "porch", "snapped"], 28: ["stumbled", "fine"], 29: ["eleven", "pain"], 31: ["fine", "scared"],
        32: ["froze"], 33: ["doubles", "forever"], 34: ["chin", "one"], 35: ["hurts"], 36: ["give", "leo", "juno", "street"], 37: ["black", "purple", "pink"],
        38: ["ow"], 39: ["lied", "midnight", "scared"], 40: ["pulled", "give"], 41: ["rains", "arm"], 42: ["asked", "thought"], 43: ["not", "smiled", "give"], 44: ["hiding"]}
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
        t1 = max(t1, t0 + 0.25); clip = f"fn{line}_{n}"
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
