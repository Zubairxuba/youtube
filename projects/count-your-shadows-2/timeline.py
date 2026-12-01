"""("Count Your Shadows" remake, ~2:45) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
timings.json (voice.py) -> shots.json, final/narration.mp3, events.json

Every shot = lead + its spoken line + gap (+ EXTRA silence for on-screen beats like knocks and flashes).
events.json lists every synced beat as a FRAME on the full timeline (frame = round(t*30)+1). scene.py keys its
visual on that frame; assemble.py plays the sound at (frame-1)/30. Neither side times anything on its own.
"""
import json, sys
from pathlib import Path

sys.path.insert(0, "/Users/macbookm1max/Desktop/youtube/studio/blender")
sys.path.insert(0, "/Users/macbookm1max/Desktop/youtube/studio")
import finish_sample as F  # noqa: E402
from render_short import words_with_times  # noqa: E402

HERE = Path(__file__).resolve().parent
FPS, LEAD, GAP, MIN_SHOT, PAD = 30, 0.12, 0.12, 1.2, 0.03
# line number (1-based): extra seconds of silence after the line, for beats the voice doesn't cover
EXTRA = {3: 0.3, 7: 0.4, 23: 0.4, 26: 0.6, 27: 0.3, 28: 0.5, 29: 0.5, 33: 0.5, 39: 0.4, 40: 0.5, 42: 0.5, 43: 0.7, 47: 0.4, 49: 0.6, 51: 0.6, 54: 0.4}
LIMIT = 179.0  # user 2026-11-21: GreenBroRants length, 2:15-2:55, never over 2:59
CUT_IN = 0.12  # the last line hard-cuts this far into "one" ("o-")


def frame(t):
    return round(t * FPS) + 1


def layout():
    lines = json.loads((HERE / "timings.json").read_text())
    shots, t = [], 0.0
    for k, (a, b) in enumerate(lines):
        last = k == len(lines) - 1
        dur = (b - a) + LEAD + 0.06 if last else max(MIN_SHOT, (b - a) + LEAD + GAP + EXTRA.get(k + 1, 0))
        shots.append({"start": round(t, 3), "end": round(t + dur, 3), "say": [a, b], "lead": LEAD, "line": k + 1})
        t += dur
    assert t <= LIMIT, f"{t:.1f}s is over the {LIMIT}s limit"
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    fin = HERE / "final"
    fin.mkdir(exist_ok=True)
    ins, mix = [], []
    for k, s in enumerate(shots):  # same voice laying as finish_sample.plan (fades stop clicks at the cuts)
        a, b = s["say"]
        pre = min(PAD, a)
        ms = int((s["start"] + LEAD - pre) * 1000)
        dur = b - a + pre + 0.05
        ins += ["-ss", str(a - pre), "-t", str(dur), "-i", HERE / "narration.mp3"]
        mix.append(f"[{k}:a]afade=t=in:d=0.01,afade=t=out:st={dur - 0.03:.3f}:d=0.03,adelay={ms}|{ms}[l{k}]")
    graph = ";".join(mix) + ";" + "".join(f"[l{k}]" for k in range(len(shots))) + f"amix=inputs={len(shots)}:normalize=0"
    F.run([F.FF, "-y", *ins, "-filter_complex", graph, "-t", str(t), "-codec:a", "libmp3lame", "-qscale:a", "2",
           fin / "narration.mp3"])
    return shots


def word_times(shots):
    """{line: [(word, t_full)]} on the full timeline."""
    out = {}
    for t, w, ln in words_with_times(HERE):
        s = shots[ln]
        out.setdefault(ln + 1, []).append((w.strip("*\",.?!").lower(), round(s["start"] + LEAD + (t - s["say"][0]), 3)))
    return out


def events(shots, words):
    """Every synced beat: (id, time, sound or None, gain). Times come ONLY from words / line ends."""
    def w(line, word, n=1, off=0.0):  # n-th occurrence of `word` in that line (falls back to the line's speech end)
        hits = [t for x, t in words.get(line, []) if x == word]
        if len(hits) < n:
            print(f"  ! word '{word}' not heard in line {line}; using line end")
            return end(line, off)
        return hits[n - 1] + off

    def end(line, off=0.0):  # end of the line's speech
        s = shots[line - 1]
        return s["start"] + LEAD + (s["say"][1] - s["say"][0]) + off

    def start(line, off=0.0):
        return shots[line - 1]["start"] + off

    ev = [
        ("intro_drop", 0.0, "drop", 0.3),
        ("shadow1", w(1, "shadow"), "stinger_soft", 0.2),
        ("two1", w(2, "two"), "boom", 0.25),
        ("clock", start(3, 0.1), "chime", 0.25), ("stop", w(3, "stops"), None, 0),
        ("look_down", w(4, "down"), "whoosh", 0.35),
        ("sign", w(5, "sign"), "creak", 0.25),
        ("tower", w(7, "tower"), "swell", 0.2), ("dries", w(7, "dries"), "stinger_soft", 0.2),
        ("drill", w(9, "blink"), "boom", 0.2),
        ("ritual_q", start(11), "chime", 0.2),
        ("beanie", w(14, "beanie"), "chime", 0.15),
        ("late", w(17, "late"), "creak", 0.35),
        ("lamp", w(18, "streetlight"), "buzz", 0.3),
        ("hale_light", w(21, "feet"), "click", 0.4),
        ("closer", w(24, "closer"), "riser", 0.3),
        ("laugh", w(25, "laughed"), None, 0),
        ("stand_up", w(26, "up"), "boom", 0.35), ("stand_hit", w(26, "up"), "stinger", 0.2),
        ("walk_trees", w(27, "trees"), "whoosh", 0.3),
        ("wheel", w(28, "spinning"), "tick", 0.35),
        ("num32", end(29, 0.05), "boom", 0.3),
        ("photo", w(33, "photo"), "click", 0.4), ("dark", w(33, "dark"), "stinger_soft", 0.25),
        ("longest", w(34, "sunset"), "swell", 0.25),
        ("p1", w(36, "biscuit"), "click", 0.35), ("p2", w(36, "mailbox"), "click", 0.35), ("p3", w(36, "feet"), "click", 0.35),
        ("heart_on", start(38), None, 0),
        ("roofs", w(39, "roofs"), "riser", 0.3), ("click_on", w(39, "on"), "click", 0.5), ("lights_on", w(39, "on", off=0.05), "boom", 0.3),
        ("none", w(40, "none"), "boom", 0.35),
        ("dont_look", start(41), "stinger", 0.2),
        ("looked", end(42, 0.2), "boom", 0.4),
        ("two_shadows", w(43, "two"), "stinger", 0.25),
        ("confess", start(44), "swell", 0.15),
        ("sorry", w(46, "sorry"), None, 0),
        ("hand_out", w(48, "hand"), "riser", 0.25),
        ("into_trees", w(49, "trees"), "boom", 0.35), ("heart_off", end(49, 0.3), None, 0),
        ("one_again", w(50, "again"), "swell", 0.15),
        ("num33", w(51, "milo"), "boom", 0.35),
        ("keep", start(52), None, 0),
        ("street_down", w(53, "down"), "whoosh", 0.25),
        ("tug", w(54, "tugged"), "stinger_soft", 0.25),
        ("whisper", start(56), None, 0),
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=g) for i, t, snd, g in ev]
    out.sort(key=lambda e: e["frame"])
    return out


if __name__ == "__main__":
    shots = layout()
    words = word_times(shots)
    you = [t for x, t in words[len(shots)] if x == "one"][-1]  # hard cut mid-word: "o-"
    shots[-1]["end"] = round(you + CUT_IN, 3)
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    ev = events(shots, words)
    (HERE / "events.json").write_text(json.dumps(ev, indent=1))
    (HERE / "words_full.json").write_text(json.dumps(words, indent=1))
    last = round(shots[-1]["end"] * FPS)
    print(f"{len(shots)} shots, {shots[-1]['end']:.2f}s = {last} frames, {len(ev)} events")
