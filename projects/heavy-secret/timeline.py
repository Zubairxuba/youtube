"""("Every Secret Gets Heavier By The Hour", 110-160 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.1, 8: 0.35, 18: 0.2, 25: 0.35, 30: 0.3, 36: 0.3, 39: 0.0}
LIMIT = 160.0  # WORKFLOW v2: 110-160 s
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
        ("open", 0.0, "icecrack", 0.6), ("needle1", 0.42, "rip", 0.3), ("twenty1", w(1, "twenty"), "bolt", 0.4),
        ("rise2", w(2, "weigher"), "boom", 0.4), ("gate3", w(3, "gate"), "creak", 0.4), ("run3", w(3, "ran"), "whoosh", 0.3),
        ("gate4", start(4, 0.4), "creak", 0.2), ("crack5", w(5, "cracked"), "icecrack", 0.6), ("thirty7", w(7, "thirty"), "bolt", 0.4),
        ("knock8", w(8, "knocked"), "bang", 0.5), ("knock8b", w(8, "knocked", off=0.45), "bang", 0.45), ("knock8c", w(8, "knocked", off=0.9), "bang", 0.4),
        *[(f"tile9_{i}", start(9, 0.3 + i * 0.5), "icecrack", 0.2) for i in range(6)],
        ("face10", w(10, "face"), "boom", 0.55), ("fifty11", w(11, "fifty"), "bolt", 0.45), ("sink12", w(12, "sank"), "icecrack", 0.5),
        ("drag15", w(15, "dragged"), "whoosh", 0.3), ("light17", w(17, "light"), "chime", 0.3),
        ("buckle18", w(18, "buckled"), "bang", 0.45), ("buckle18b", w(18, "buckled", off=0.8), "bang", 0.35),
        ("up19", w(19, "poked"), "rip", 0.4), ("pointa19", w(19, "me"), "bolt", 0.4), ("pointb19", w(19, "leo"), "bolt", 0.4),
        ("two20", w(20, "two"), "boom", 0.5), ("spoon21", w(21, "spoon"), "bolt", 0.2),
        ("burst25", w(25, "reached"), "icecrack", 0.7), ("grab25", w(25, "caught"), "boom", 0.5), ("ninety26", w(26, "ninety-five"), "bolt", 0.45),
        ("free29", w(29, "free"), "whoosh", 0.5), ("drop30", w(30, "dropped"), "boom", 0.65), ("wrap30", w(30, "wrapped"), "creak", 0.35),
        ("nine34", w(34, "ninety-nine"), "bolt", 0.5), ("letgo36", w(36, "go"), "whoosh", 0.4), ("zero36", w(36, "zero"), "chime", 0.4),
        ("bark37", w(37, "pepper"), "chime", 0.2), ("split39", w(39, "cracked"), "icecrack", 0.8), ("split39b", w(39, "cracked", off=0.05), "boom", 0.7),
        ("heart_on", w(19, "pointed"), None, 0), ("heart_off", w(36, "zero"), None, 0),
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.25),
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
