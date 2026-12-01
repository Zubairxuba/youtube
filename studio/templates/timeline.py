"""("Hands Around It") ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
FPS, LEAD, GAP, MIN_SHOT, PAD = 30, 0.08, 0.06, 1.0, 0.03  # tight pauses (user 2026-11-22): ~0.15 s between lines
# line number (1-based): extra silence after the line, ONLY for on-screen beats the voice doesn't cover (scare, knock); <= 0.3 s, ~6 per video
EXTRA = {3: 0.3, 9: 0.3, 13: 0.4, 15: 0.4, 17: 0.4, 18: 0.4, 20: 0.6, 21: 0.4, 22: 0.5, 25: 0.6, 27: 0.4}
LIMIT = 90.0  # user: every video at most 1:30
CUT_IN = 0.17  # the last line hard-cuts this far into "always" ("Al-")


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
    def w(line, word, n=1, off=0.0):  # n-th occurrence of `word` in that line
        hits = [t for x, t in words[line] if x == word]
        return hits[n - 1] + off

    def end(line, off=0.0):  # end of the line's speech
        s = shots[line - 1]
        return s["start"] + LEAD + (s["say"][1] - s["say"][0]) + off

    def start(line, off=0.0):
        return shots[line - 1]["start"] + off

    ev = [
        ("intro_drop", 0.0, "drop", 0.3),
        ("chime", w(1, "window"), "chime", 0.35),
        ("carve", w(2, "carved"), "carve", 0.45),
        ("out1", w(3, "out"), "snuff", 0.5), ("boom_sleep", w(3, "sleep"), "boom", 0.22),
        ("bolt", w(4, "open"), "bolt", 0.5),
        ("small", w(6, "half"), "stinger", 0.1),
        ("draft1", w(8, "draft"), "draft", 0.45), ("cup1", w(8, "cupped"), None, 0),
        ("grow1", w(13, "taller"), "swell", 0.25),
        ("stub", w(14, "stub"), "boom", 0.25),
        ("storm1", start(15), "gust", 0.5), ("thunder1", start(15, 0.3), "thunder", 0.35),
        ("dell_out", w(15, "out"), "snuff", 0.6),
        ("heart_on", start(17), None, 0),
        ("doors", w(17, "open"), "bang", 0.65), ("storm2", w(17, "open"), "gust", 0.55),
        ("bend", w(18, "sideways"), "draft", 0.5), ("blue", w(18, "dot"), "stinger", 0.15),
        ("cup2", w(19, "cupped"), None, 0),
        ("looked", w(20, "looked"), "boom", 0.35),
        ("melt", w(21, "wax"), "riser", 0.3), ("melt_full", end(21), None, 0),
        ("grow2", w(22, "tall"), "swell", 0.3), ("gone", end(22, 0.3), None, 0),
        ("heart_off", end(22, 0.3), None, 0), ("calm", end(22, 0.3), None, 0),
        ("morning", start(23), "swell", 0.2),
        ("name", w(25, "wren"), "boom", 0.35),
        ("draft2", w(27, "draft"), "draft", 0.4), ("hands", w(27, "mine"), "stinger", 0.12),
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=g) for i, t, snd, g in ev]
    out.sort(key=lambda e: e["frame"])
    return out


if __name__ == "__main__":
    shots = layout()
    words = word_times(shots)
    you = [t for x, t in words[len(shots)] if x == "always"][-1]  # hard cut mid-word: "Al-"
    shots[-1]["end"] = round(you + CUT_IN, 3)
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    ev = events(shots, words)
    (HERE / "events.json").write_text(json.dumps(ev, indent=1))
    (HERE / "words_full.json").write_text(json.dumps(words, indent=1))
    last = round(shots[-1]["end"] * FPS)
    print(f"{len(shots)} shots, {shots[-1]['end']:.2f}s = {last} frames, {len(ev)} events")
