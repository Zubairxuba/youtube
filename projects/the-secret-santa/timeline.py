"""("The Secret Santa", 60-100 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 13: 0.3, 17: 0.2, 18: 0.35, 20: 0.3, 21: 0.3}
LIMIT = 100.0  # LEN 2026-11-29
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
        ("open", 0.0, "drop", 0.25), ("globe1", w(1, "globe"), "glass", 0.2), ("tags1", w(1, "tags"), "tick", 0.15),
        ("opened2", w(2, "opened"), "rip", 0.4), ("banging2", w(2, "banging"), "glass", 0.3),
        ("empty3", w(3, "empty"), "stinger_soft", 0.25), ("friday3", w(3, "friday"), "chime", 0.15),
        ("sam4", w(4, "sam"), "tick", 0.15),
        ("peeked5", w(5, "peeked"), "rip", 0.3), ("globes5", w(5, "globes"), "glass", 0.2), ("three5", w(5, "three"), "glass", 0.2),
        ("marker6", w(6, "marker"), "click", 0.3),
        ("opened7", w(7, "opened"), "rip", 0.35), ("shrank7", w(7, "shrank"), "revwhoosh", 0.35),
        ("tag8", w(8, "tag"), "stinger_soft", 0.25),
        ("nine9", w(9, "nine"), "tick", 0.2), ("rising9", w(9, "rising"), "riser", 0.2),
        ("y1996", w(10, "1996"), "tick", 0.2), ("y2003", w(10, "2003"), "tick", 0.2), ("y2011", w(10, "2011"), "tick", 0.25),
        ("photos11", w(11, "photos"), "chime", 0.2), ("sweater11", w(11, "sweater"), "stinger_soft", 0.3),
        ("older12", w(12, "older"), "boom", 0.3),
        ("locked13", w(13, "locked"), "bolt", 0.5),
        ("three14", w(14, "three"), "bell", 0.2),
        ("marker15", w(15, "marker"), "click", 0.25),
        ("crossed16", w(16, "crossed"), "click", 0.3), ("table16", w(16, "table"), "click", 0.2),
        ("heart_on", start(17), None, 0.0),
        ("clapped17", w(17, "clapped"), "pop", 0.4), ("three17", w(17, "three"), "stinger_soft", 0.3),
        ("tore18", w(18, "tore"), "rip", 0.5), ("hale18", w(18, "hale"), "boom", 0.45),
        ("shrinking19", w(19, "shrinking"), "riser", 0.3),
        ("globe20", w(20, "globe"), "revwhoosh", 0.35), ("rolled20", w(20, "rolled"), "slide", 0.25),
        ("heart_off", end(20), None, 0.0),
        ("cracked21", w(21, "cracked"), "icecrack", 0.45),
        ("cracked22", w(22, "cracked"), "icecrack", 0.4),
        ("shelf23", w(23, "shelf"), "clack", 0.25),
        ("hat24", w(24, "hat"), "stinger_soft", 0.3),
        ("wrapped25", w(25, "wrapped"), "rip", 0.3),
        ("themselves26", w(26, "themselves"), "chime", 0.25),
        ("blank27", w(27, "blank"), "swell", 0.3),
        ("yours28", w(28, "yours"), "drop", 0.3),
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
