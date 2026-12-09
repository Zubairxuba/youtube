"""("Keep Pedaling", B3, 45-60 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {14: 0.25}  # a breath before the last line, the reveal
LIMIT = 60.0  # WORKFLOW §G B3: 45-60 s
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
    assert 45 <= t <= LIMIT, f"{t:.1f}s is outside 45-{LIMIT}s"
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
    """Every synced beat: (id, time, sound or None). Times come ONLY from words / line ends. Files per sound: assemble.py."""
    def w(line, word, n=1, off=0.0):
        hits = [t for x, t in words.get(line, []) if x == word]
        assert len(hits) >= n, f"word {word!r} not in line {line}"
        return hits[n - 1] + off

    def start(line, off=0.0):
        return shots[line - 1]["start"] + off

    ev = [
        ("open", 0.0, "tick"), ("eating1", w(1, "eating"), "crunch"), ("stops1", w(1, "stops"), "tick"), ("dinner1", w(1, "dinner"), "bite"),
        ("bites2", w(2, "bites"), "bite"), ("tail2", w(2, "tail"), "drag"), 
        ("ding4", w(4, "ding"), "bell"), ("snap4", w(4, "snapped"), "bite"), ("whisper5", w(5, "whispered"), "hush"),
        ("threw6", w(6, "threw"), "whoosh"), ("throat6", w(6, "throat"), "thud"), ("gulp7", w(7, "gulped"), "gulp"),
        ("lick7", w(7, "licked"), "lick"), ("grew7", w(7, "grew"), "swell"), ("burp8", w(8, "burped"), "burp"),
        ("fast8", w(8, "fast"), "whoosh"), ("hit9", w(9, "hit"), "crumble"), ("slide9", w(9, "sliding"), "slide"),
        ("grab10", w(10, "grabbed"), "clack"), ("open10", w(10, "opened"), "swell"), 
        ("snatch12", w(12, "snatched"), "clack"), ("race12", w(12, "raced"), "whoosh"), ("teeth12", w(12, "teeth"), "bite"),
        ("ring12", w(12, "rang"), "bell"), ("whip13", w(13, "whipped"), "whoosh"), ("bit13", w(13, "bit"), "crunch"),
        ("chew14", w(14, "chewed"), "crunch"), ("chew14b", w(14, "chewed", 2), "crunch"), ("swallow14", w(14, "swallowed"), "gulp"),
        ("lips14", w(14, "lips"), "pop"), ("worked15", w(15, "worked"), "tick"), ("end_swell", shots[-1]["end"] - 1.6, "swell"),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=1.0) for i, t, snd in ev]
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
