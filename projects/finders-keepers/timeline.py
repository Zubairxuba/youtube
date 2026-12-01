"""("Finders Keepers", ~2:40) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 5: 0.3, 6: 0.4, 9: 0.3, 22: 0.3, 24: 0.5, 26: 0.3, 27: 0.5, 35: 0.4, 41: 0.4, 43: 0.5, 44: 0.4, 47: 0.5, 48: 0.4, 50: 0.8}
LIMIT = 179.0  # user 2026-11-21: GreenBroRants length, 2:15-2:55, never over 2:59
CUT_IN = 0.22  # the last line hard-cuts this far into "weepers" ("Wee-")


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
        ("lid_lift", start(1, 0.15), "creak", 0.45),
        ("sneaker_drop", start(1, 1.0), "fthud", 0.4),
        ("for_you", w(1, "you"), "boom", 0.35),
        ("chain", w(2, "gate"), "click", 0.4),
        ("never_out", w(3, "out"), "stinger_soft", 0.25),
        ("names", w(4, "white"), "swell", 0.15),
        ("born", w(5, "born"), "boom", 0.25),
        ("knock_a", w(6, "knocking"), "knock1", 0.45), ("knock_b", w(6, "knocking", 1, 0.35), "knock1", 0.4),
        ("pocket_check", w(7, "day"), "whoosh", 0.2),
        ("mine", w(8, "mine"), "boom", 0.2),
        ("mitten", w(9, "mitten"), "chime", 0.2),
        ("warm1", w(9, "warm"), "swell", 0.15),
        ("wren_in", w(11, "wren"), "chime", 0.25),
        ("freezing", w(12, "freezing"), "stinger_soft", 0.25),
        ("ritual_q", start(16), "chime", 0.2),
        ("without_looking", w(18, "looking"), "stinger_soft", 0.2),
        ("gold_watch", w(19, "watch"), "chime", 0.15),
        ("brody", w(20, "everything"), "boom", 0.25),
        ("pick", w(22, "paperclip"), "click", 0.5),
        ("took", w(22, "watch"), "boom", 0.3),
        ("knock_n1", w(24, "knocking"), "knock1", 0.5), ("knock_n2", w(24, "knocking", 1, 0.32), "knock1", 0.45),
        ("knock_n3", w(24, "knocking", 1, 0.64), "knock1", 0.5),
        ("empty_seat", w(25, "empty"), "swell", 0.2),
        ("new_name", w(26, "wet"), "stinger", 0.3),
        ("sneaker", w(27, "tied"), "boom", 0.4),
        ("humming", start(28), None, 0),
        ("noticing", w(29, "wren"), "stinger_soft", 0.2),
        ("no_grownup", w(32, "dunn"), "boom", 0.2),
        ("stop_hum", w(33, "humming"), None, 0),
        ("looking", w(34, "looking"), "stinger_soft", 0.25),
        ("pockets", w(35, "pockets"), "boom", 0.35),
        ("friday", start(37), "swell", 0.15),
        ("paperclip", w(39, "paperclip"), "click", 0.5),
        ("dig", start(40), "whoosh", 0.15),
        ("no_mitten", start(41), "stinger_soft", 0.2),
        ("tap", w(43, "tap"), "stinger", 0.3), ("heart_on", w(43, "tap", 1, 0.3), None, 0),
        ("never_in", w(44, "there"), "boom", 0.35),
        ("pocket", w(45, "pocket"), "riser", 0.25),
        ("warm2", w(46, "warm"), "stinger_soft", 0.3),
        ("off", w(47, "off"), "boom", 0.45),
        ("for_me", w(48, "me"), "stinger", 0.3),
        ("hand", start(49), "riser", 0.3),
        ("lid_open", w(50, "open"), "creak", 0.5), ("lid_boom", w(50, "open", 1, 0.25), "boom", 0.4),
        ("whisper", start(51), None, 0), ("heart_off", end(51, 0.1), None, 0),
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=g) for i, t, snd, g in ev]
    out.sort(key=lambda e: e["frame"])
    return out


if __name__ == "__main__":
    shots = layout()
    words = word_times(shots)
    you = [t for x, t in words[len(shots)] if x == "weepers"][-1]  # hard cut mid-word: "Wee-"
    shots[-1]["end"] = round(you + CUT_IN, 3)
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    ev = events(shots, words)
    (HERE / "events.json").write_text(json.dumps(ev, indent=1))
    (HERE / "words_full.json").write_text(json.dumps(words, indent=1))
    last = round(shots[-1]["end"] * FPS)
    print(f"{len(shots)} shots, {shots[-1]['end']:.2f}s = {last} frames, {len(ev)} events")
