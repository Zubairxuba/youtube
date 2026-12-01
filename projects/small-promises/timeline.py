"""("Every Promise Shrinks You", 60-100 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {3: 0.25, 6: 0.2, 11: 0.3, 21: 0.35, 26: 0.3}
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
        ("open", 0.0, "drop", 0.25), ("promise1", w(1, "promise"), "tick", 0.2), ("inch1", w(1, "inch"), "stinger_soft", 0.15),
        ("never2", w(2, "never"), "tick", 0.15), ("see2", w(2, "see"), "chime", 0.2),
        ("thirty3", w(3, "thirty"), "tick", 0.25), ("ten4", w(4, "ten"), "whoosh", 0.3),
        ("storm5", w(5, "storm"), "boom", 0.35), ("slid6", w(6, "slid"), "slide", 0.4), ("water6", w(6, "water"), "splash", 0.3),
        ("ran7", w(7, "ran"), "whoosh", 0.15), ("six7", w(7, "six"), "tick", 0.25), ("lose8", w(8, "lose"), "stinger_soft", 0.2),
        ("promise9", w(9, "promise"), "tick", 0.2), ("promise10", w(10, "promise"), "chime", 0.3),
        ("heard11", w(11, "heard"), "tick", 0.2), ("shrank11", w(11, "shrank"), "whoosh", 0.55),
        ("forever12", w(12, "forever"), "stinger_soft", 0.3),
        ("slipped13", w(13, "slipped"), "slide", 0.35), ("river13", w(13, "river"), "swell", 0.25),
        ("clinging14", w(14, "clinging"), "tick", 0.2), ("came15", w(15, "came"), "chime", 0.3),
        ("water16", w(16, "water"), "swell", 0.25), ("rode16", w(16, "rode"), "slide", 0.35),
        ("counted17", w(17, "counted"), "tick", 0.2), ("light18", w(18, "light"), "chime", 0.3), ("spat18", w(18, "spat"), "splash", 0.5),
        ("dragged19", w(19, "dragged"), "splash", 0.3), ("doormat20", w(20, "doormat"), "tick", 0.2), ("home20", w(20, "home"), "chime", 0.4),
        ("kept21", w(21, "kept"), "riser", 0.4), ("burst21", w(21, "burst"), "boom", 0.5),
        ("cheered22", w(22, "cheered"), "swell", 0.3), ("owed22", w(22, "owed"), "tick", 0.2),
        ("peas23", w(23, "peas"), "tick", 0.2), ("grew23", w(23, "grew"), "chime", 0.3),
        ("never24", w(24, "never"), "stinger_soft", 0.2),
        ("promise25", w(25, "promise"), "chime", 0.35), ("go25", w(25, "go"), "swell", 0.3),
        ("inch26", w(26, "inch"), "whoosh", 0.3), ("lost27", w(27, "lost"), "chime", 0.35),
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
