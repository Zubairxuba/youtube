"""("Open Doors", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
FPS, LEAD, GAP, MIN_SHOT, PAD = 30, 0.08, 0.06, 1.0, 0.03  # tight pauses (user 2026-11-22)
# line number (1-based): extra seconds of silence after the line, for beats the voice doesn't cover
EXTRA = {1: 0.3, 6: 0.2, 7: 0.2, 11: 0.25, 13: 0.3, 24: 0.3, 27: 0.3}
LIMIT = 119.0  # user 2026-11-22: UNDER 2:00
CUT_IN = 0.0


def frame(t):
    return round(t * FPS) + 1


def layout():
    lines = json.loads((HERE / "timings.json").read_text())
    shots, t = [], 0.0
    for k, (a, b) in enumerate(lines):
        last = k == len(lines) - 1
        dur = (b - a) + LEAD + 1.8 if last else max(MIN_SHOT, (b - a) + LEAD + GAP + EXTRA.get(k + 1, 0))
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
    """{line: [(word, t_full)]} on the full timeline.
    Whisper's word times drifted by up to 3 s on this video (lines 17-37), so each word's time is the proportional estimate inside its
    line's spoken span, replaced by Whisper's time only when the two agree within 0.3 s."""
    lines = [l.strip() for l in (HERE / "script.txt").read_text().splitlines() if l.strip()]
    heard = {}
    for t, w, ln in words_with_times(HERE):
        heard.setdefault(ln, []).append(t)
    out = {}
    for ln, text in enumerate(lines):
        a, b = shots[ln]["say"]
        ws = text.split()
        wts = [max(1, len(x.strip("*\",.?!:;"))) for x in ws]
        tot, acc, est = float(sum(wts)), 0.0, []
        for n in wts:
            est.append(a + (b - a) * acc / tot); acc += n
        ht = heard.get(ln, [])
        res = []
        for i, w in enumerate(ws):
            t = ht[i] if len(ht) == len(ws) and abs(ht[i] - est[i]) < 0.3 else est[i]
            res.append((w.strip("*\",.?!:;").lower(), round(shots[ln]["start"] + LEAD + (t - a), 3)))
        out[ln + 1] = res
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
        ("open", 0.0, "drop", 0.25), ("snap1", w(1, "snaps"), "clack", 0.5), ("last2", w(2, "last"), "stinger_soft", 0.2), ("shut2", w(2, "shut"), "boom", 0.3),
        ("free3", w(3, "free"), "chime", 0.25), ("k997", w(4, "997"), "tick", 0.2), ("three4", w(4, "three"), "tick", 0.2),
        ("get5", w(5, "get"), "tick", 0.15), ("k41", w(6, "41"), "tick", 0.15), ("kick6", w(6, "kicked"), "fthud", 0.55), ("snap6", w(6, "snap"), "clack", 0.6),
        ("fun7", w(7, "fun"), "tick", 0.15), ("snap7", w(7, "snap"), "clack", 0.6),
        ("slid8", w(8, "slid"), "whoosh", 0.25), ("teeth9", w(9, "three"), "stinger_soft", 0.25),
        ("snatched10", w(10, "snatched"), "rip", 0.3), ("neck10", w(10, "necklace"), "tick", 0.15),
        ("snap11", w(11, "snap"), "clack", 0.65), ("two11", w(11, "two"), "tick", 0.3), ("stop12", w(12, "stop"), "stinger_soft", 0.15),
        ("mail13", w(13, "mailman"), "tick", 0.2), ("snap13", w(13, "snap"), "clack", 0.7), ("one13", w(13, "one"), "boom", 0.35),
        ("bomb14", w(14, "bomb"), "riser", 0.3), ("locked15", w(15, "locked"), "stinger_soft", 0.25), ("nowhere16", w(16, "nowhere"), "boom", 0.35),
        ("porch17", w(17, "porch"), "creak", 0.3), ("fine18", w(18, "fine"), "tick", 0.2),
        ("cold19", w(19, "cold"), "draft", 0.4), ("tooth19", w(19, "tooth"), "stinger_soft", 0.2),
        ("rule20", w(20, "rule"), "chime", 0.3), ("nothing21", w(21, "nothing"), "chime", 0.4),
        ("driver22", w(22, "screwdriver"), "clack", 0.35), ("sam23", w(23, "sam"), "tick", 0.2),
        ("click24a", w(24, "click", 1), "click", 0.6), ("click24b", w(24, "click", 2), "click", 0.6), ("click24c", w(24, "click", 3), "click", 0.6), ("hinges24", w(24, "hinges"), "fthud", 0.6),
        ("yard25", w(25, "yard"), "whoosh", 0.25), ("open26", w(26, "open"), "chime", 0.3),
        ("nosnap27", w(27, "no"), "tick", 0.3), ("through27", w(27, "through"), "swell", 0.3), ("cry28", w(28, "cry"), "stinger_soft", 0.25),
        ("thousand29", w(29, "thousand"), "tick", 0.2), ("hold30", w(30, "hold"), "chime", 0.3),
        ("closet31", w(31, "closet"), "fthud", 0.45), ("laughed32", w(32, "laughed"), "tick", 0.15), ("zero33", w(33, "zero"), "chime", 0.4),
        ("cold34", w(34, "cold"), "draft", 0.3), ("one35", w(35, "one"), "tick", 0.3), ("doors36", w(36, "doors"), "stinger_soft", 0.2),
        ("tooth37", w(37, "tooth"), "chime", 0.35), ("habit38", w(38, "habit"), "tick", 0.15), ("first39", w(39, "first"), "chime", 0.3),
        ("glows40", w(40, "glows"), "swell", 0.3), ("steps41", w(41, "steps"), "swell", 0.2), ("nothing41", w(41, "nothing"), "chime", 0.4), ("open42", w(42, "open"), "chime", 0.45),
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=g) for i, t, snd, g in ev]
    out.sort(key=lambda e: e["frame"])
    return out


if __name__ == "__main__":
    shots = layout()
    words = word_times(shots)
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    ev = events(shots, words)
    (HERE / "events.json").write_text(json.dumps(ev, indent=1))
    (HERE / "words_full.json").write_text(json.dumps(words, indent=1))
    last = round(shots[-1]["end"] * FPS)
    print(f"{len(shots)} shots, {shots[-1]['end']:.2f}s = {last} frames, {len(ev)} events")
