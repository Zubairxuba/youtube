"""("Every Shortcut Moves Your House Away", 110-160 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.2, 14: 0.3, 24: 0.4, 28: 0.4, 32: 0.4}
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
        ("open", 0.0, "bang", 0.35), ("groan1", 0.5, "creak", 0.8), ("slid4", w(4, "slid"), "creak", 0.7),
        ("hop6", w(6, "hopped"), "whoosh", 0.4), ("slid6", w(6, "slid"), "creak", 0.7), ("slide8", w(8, "jumped"), "whoosh", 0.4), ("seven8", w(8, "seven"), "creak", 0.6),
        ("step10", w(10, "stepped"), "stinger_soft", 0.4), ("snap11", w(11, "snapped"), "bolt", 0.5), ("map12", w(12, "unrolling"), "rip", 0.35),
        ("line13", w(13, "drew"), "rip", 0.3), ("splash14", w(14, "splashed"), "splash", 0.6), ("eight14", w(14, "eight"), "creak", 0.5),
        ("nine14", w(14, "nine"), "creak", 0.5), ("ten14", w(14, "ten"), "creak", 0.6), ("clock16", start(16, 0.1), "dong", 0.3),
        ("line17", w(17, "drew"), "rip", 0.3), ("duck18", w(18, "ducked"), "whoosh", 0.4), ("eleven18", w(18, "eleven"), "creak", 0.6), ("twelve18", w(18, "twelve"), "boom", 0.45),
        ("groan24", w(24, "groan"), "creak", 0.8), ("pop24", w(24, "popped"), "chime", 0.35),
        ("ten26", w(26, "ten"), "whoosh", 0.35), ("nine26", w(26, "nine"), "whoosh", 0.35), ("eight26", w(26, "eight"), "chime", 0.3),
        ("seven27", w(27, "seven"), "whoosh", 0.35), ("six27", w(27, "six"), "whoosh", 0.35), ("five27", w(27, "five"), "chime", 0.3),
        ("four28", w(28, "four"), "whoosh", 0.35), ("one28", w(28, "one"), "chime", 0.3), ("ring28", w(28, "ringing"), "dong", 0.6),
        ("spread30", w(30, "spread"), "creak", 0.5), ("ring6", w(31, "sixth"), "dong", 0.55),
        ("slam32", w(32, "slammed"), "boom", 0.55), ("fall32", w(32, "fell"), "bang", 0.4), ("ring7", end(32, 0.15), "dong", 0.55),
        ("slid34", w(34, "slid"), "creak", 0.7), ("carried35", w(35, "carried"), "creak", 0.7),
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
