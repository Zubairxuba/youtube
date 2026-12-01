"""("Nine Candles", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.2, 34: 0.3, 36: 0.25}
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
        ("open", 0.0, "drop", 0.25), ("year1", w(1, "year"), "swell", 0.3),
        ("evenly2", w(2, "evenly"), "chime", 0.25), ("tiny2", w(2, "tiny"), "tick", 0.2),
        ("forty3", w(3, "forty-one"), "tick", 0.2), ("seventy3", w(3, "seventy-eight"), "tick", 0.2),
        ("seven4", w(4, "seven"), "dong", 0.4), ("nine5", w(5, "nine", 2), "chime", 0.3),
        ("ice6", w(6, "ice"), "clack", 0.35), ("out7", w(7, "out"), "pop", 0.4),
        ("seven8", w(8, "seven"), "dong", 0.4), ("fifteen9", w(9, "fifteen"), "dong", 0.3),
        ("seven10", w(10, "seven"), "dong", 0.4), ("mine12", w(12, "mine"), "stinger_soft", 0.25),
        ("nine13", w(13, "nine"), "boom", 0.3), ("skip15", w(15, "cake"), "stinger_soft", 0.2),
        ("noon16", w(16, "noon"), "riser", 0.35), ("two16", w(16, "two"), "tick", 0.3),
        ("eighteen17", w(17, "eighteen"), "boom", 0.4), ("fridge18", w(18, "fridge"), "clack", 0.3),
        ("every19", w(19, "everyone"), "swell", 0.3), ("square22", w(22, "square"), "chime", 0.3),
        ("eleven23", w(23, "eleven"), "dong", 0.35), ("door24", w(24, "door"), "clack", 0.35),
        ("chair25", w(25, "chair"), "clack", 0.45), ("wrists26", w(26, "wrists"), "swell", 0.3),
        ("grandpa27", w(27, "grandpa"), "stinger_soft", 0.2), ("burn29", w(29, "burning"), "riser", 0.35),
        ("first30", w(30, "first"), "pop", 0.8), ("ow31", w(31, "ow"), "stinger_soft", 0.3),
        ("two32", w(32, "two"), "pop", 0.8), ("three32", w(32, "three"), "pop", 0.8), ("four32", w(32, "four"), "pop", 0.8),
        ("eight33", w(33, "eight"), "pop", 0.9), ("nine34", w(34, "nine"), "pop", 1.0), ("bell34", w(34, "bell"), "dong", 0.55),
        ("flicker35", w(35, "flickered"), "chime", 0.35), ("seven36", w(36, "seven"), "dong", 0.4),
        ("room37", w(37, "room"), "stinger_soft", 0.2), ("laugh40", w(40, "laughed"), "chime", 0.4),
        ("ice42", w(42, "ice"), "chime", 0.35), ("cake43", w(43, "cake"), "swell", 0.3),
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
