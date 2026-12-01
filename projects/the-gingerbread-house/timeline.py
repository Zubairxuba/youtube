"""("The Gingerbread House", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.5, 4: 0.2, 7: 0.15, 10: 0.3, 16: 0.2, 23: 0.35, 26: 0.35, 29: 0.2, 34: 0.35, 35: 0.35, 36: 0.5, 37: 0.4, 38: 0.2}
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
        ("intro_drop", 0.0, "drop", 0.3), ("door1", w(1, "door"), "bite", 0.5), ("trapped", w(1, "trapped"), "boom", 0.4),
        ("built", w(2, "gingerbread"), "chime", 0.3), ("windows", w(2, "four"), "click", 0.35), ("chimney", w(2, "chimney"), "click", 0.35), ("red", w(2, "red"), "click", 0.35),
        ("copy", w(3, "copying"), "riser", 0.25), ("gone", w(4, "gone"), "stinger", 0.4), ("wall", w(4, "wall"), "boom", 0.35),
        ("sam5", w(5, "sam"), "knock1", 0.5), ("pound", w(5, "pounded"), "knock1", 0.7), ("pound2", w(5, "glass"), "knock1", 0.6), ("open", w(5, "open"), "stinger_soft", 0.35),
        ("chew", w(6, "chewing"), "bite", 0.45), ("chin", w(6, "chin"), "click", 0.35), ("flick", w(7, "flicked"), "click", 0.5), ("pop", w(7, "popped"), "bang", 0.4),
        ("small", w(8, "small"), "stinger_soft", 0.3), ("big", w(8, "big"), "boom", 0.35), ("newdoor", w(9, "new"), "whoosh", 0.3), ("slap", w(9, "slapped"), "fthud", 0.55),
        ("slam", w(10, "slammed"), "bang", 0.65), ("handle", w(10, "handle"), "click", 0.35), ("hinges", w(10, "hinges"), "creak", 0.3),
        ("cold", w(11, "cold"), "chime", 0.3), ("snow", w(11, "snow"), "gust", 0.45), ("box", w(12, "box"), "click", 0.35), ("dry", w(12, "dry"), "stinger_soft", 0.45),
        ("soft", w(13, "soft"), "creak", 0.3), ("sag", w(13, "sagged"), "creak", 0.55), ("mom14", w(14, "sam"), "knock1", 0.5), ("ceiling", w(14, "ceiling"), "boom", 0.35),
        ("take", w(15, "take"), "whoosh", 0.3), ("grab", w(15, "grabbed"), "click", 0.35), ("lift", w(16, "lifted"), "creak", 0.35), ("tilt", w(16, "tilted"), "boom", 0.45), ("slide", w(16, "sliding"), "whoosh", 0.4),
        ("cover", w(17, "cover"), "stinger_soft", 0.3), ("rip", w(18, "ripped"), "rip", 0.55), ("held", w(18, "held"), "whoosh", 0.3),
        ("five", w(19, "five"), "dong", 0.4), ("bend", w(19, "bending"), "creak", 0.55), ("nodoor", w(20, "door"), "boom", 0.35), ("make", w(20, "make"), "stinger_soft", 0.3),
        ("mouth", w(21, "mouth"), "riser", 0.35), ("wait", w(22, "wait"), "stinger_soft", 0.4), ("falls", w(22, "falls"), "boom", 0.35),
        ("bit", w(23, "bit"), "bite", 0.9), ("huge", w(23, "huge"), "bite", 0.8), ("crunch", w(24, "crunch"), "bang", 0.5), ("crunch2", w(24, "crunch", 1, 0.12), "bite", 0.7), ("teeth", w(24, "teeth"), "click", 0.3),
        ("crawl", w(25, "crawled"), "creak", 0.3), ("shaped", w(25, "shaped"), "swell", 0.35), ("folded", w(26, "folded"), "creak", 0.6), ("down", w(26, "down"), "bang", 0.55), ("cookie", w(26, "cookie"), "fthud", 0.6),
        ("bed", w(27, "bed"), "click", 0.3), ("drawings", w(27, "drawings"), "click", 0.3), ("marks", w(27, "marks"), "chime", 0.3), ("hug", w(28, "hugged"), "swell", 0.3), ("another", w(28, "another"), "stinger_soft", 0.35),
        ("bake", w(29, "bake"), "boom", 0.4), ("ginger", w(29, "ginger"), "stinger", 0.35), ("sense", w(30, "sense"), "riser", 0.3), ("heart_on", start(31), "", 0),
        ("c1", w(31, "one"), "click", 0.4), ("july", w(31, "july"), "chime", 0.25), ("c2", w(32, "two"), "click", 0.4), ("breathes", w(32, "breathes"), "draft", 0.6), ("c3", w(33, "three"), "click", 0.4), ("lick", w(33, "lick"), "stinger_soft", 0.3),
        ("heart_off", start(34), "", 0), ("creaked", w(34, "creaked"), "creak", 0.7), ("sky", w(34, "sky"), "thunder", 0.45), ("lean", w(34, "leaning"), "riser", 0.25),
        ("thumb", w(35, "thumb"), "drop", 0.5), ("clouds", w(35, "clouds"), "boom", 0.45), ("town", w(36, "gingerbread"), "stinger", 0.45),
        ("stopped", w(37, "stopped"), "stinger_soft", 0.3), ("snap", w(37, "snap"), "bolt", 0.7), ("snapb", w(37, "snap", 1, 0.06), "bite", 0.6), ("off37", w(37, "door"), "creak", 0.4),
        ("white", w(38, "white"), "stinger_soft", 0.3), ("knockA", w(38, "pounding"), "knock1", 0.7), ("knockB", w(38, "window"), "knock1", 0.65),
        ("door39", w(39, "door"), "chime", 0.3), ("candy", w(39, "candy"), "boom", 0.35), ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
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
