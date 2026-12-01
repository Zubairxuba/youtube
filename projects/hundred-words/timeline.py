"""("Hundred Words", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 15: 0.35, 19: 0.2, 35: 0.3}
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
        ("open", 0.0, "drop", 0.25), ("um2", w(2, "um"), "tick", 0.3), ("zero3", w(3, "zero"), "stinger_soft", 0.2),
        ("dinner4", w(4, "dinner"), "clack", 0.3), ("hm4", w(4, "hm"), "tick", 0.2), ("rope4", w(4, "rope"), "rip", 0.2),
        ("gossip5", w(5, "gossip"), "tick", 0.2), ("four7", w(7, "four"), "dong", 0.35), ("ninety8", w(8, "ninety-six"), "tick", 0.3),
        ("hat8", w(8, "hat"), "pop", 0.3), ("turn9", w(9, "none"), "whoosh", 0.2),
        ("ran10", w(10, "ran"), "whoosh", 0.25), ("zero10", w(10, "zero"), "tick", 0.3),
        ("five11", w(11, "five"), "dong", 0.4), ("mill12", w(12, "mill"), "chime", 0.2), ("go12", w(12, "go"), "whoosh", 0.25),
        ("broken13", w(13, "broken"), "creak", 0.4), ("hand14", w(14, "hand"), "stinger_soft", 0.3),
        ("knock1", w(15, "knock", 1), "clack", 0.6), ("knock2", w(15, "knock", 2), "clack", 0.6), ("knock3", w(15, "knock", 3), "clack", 0.6),
        ("four16", w(16, "four"), "tick", 0.3), ("twenty16", w(16, "twenty"), "tick", 0.3),
        ("ran17", w(17, "ran"), "whoosh", 0.2), ("porch18", w(18, "porch"), "creak", 0.25),
        ("leo19", w(19, "leo"), "stinger_soft", 0.2), ("zero19", w(19, "zero"), "dong", 0.4),
        ("turn20", w(20, "turned"), "whoosh", 0.2), ("thirty20", w(20, "thirty-two"), "tick", 0.3),
        ("under21", w(21, "understood"), "chime", 0.35), ("four21", w(21, "four", 2), "tick", 0.3),
        ("two22", w(22, "two"), "tick", 0.25), ("eight22", w(22, "eight"), "tick", 0.25), ("eleven22", w(22, "eleven"), "tick", 0.25),
        ("doors23", w(23, "banged"), "bang", 0.5), ("three24", w(24, "three"), "tick", 0.3),
        ("grab25", w(25, "grabbed"), "rip", 0.3), ("ran25", w(25, "ran"), "whoosh", 0.3),
        ("never26", w(26, "never"), "boom", 0.35), ("pull26", w(26, "pull"), "stinger_soft", 0.3),
        ("rope27", w(27, "rope"), "swell", 0.3),
        ("c16", w(28, "sixteen"), "tick", 0.3), ("c32", w(28, "thirty-two"), "tick", 0.3), ("c64", w(28, "sixty-four"), "tick", 0.3), ("c128", w(28, "hundred"), "tick", 0.35),
        ("crowd29", w(29, "minutes"), "swell", 0.3), ("tag30", w(30, "four"), "chime", 0.25),
        ("hands31", w(31, "hands"), "riser", 0.35),
        ("over32", w(32, "over"), "fthud", 0.4), ("hug32", w(32, "hugged"), "chime", 0.3),
        ("zero33", w(33, "zero"), "dong", 0.3), ("sorry34", w(34, "sorry"), "chime", 0.3), ("five34", w(34, "five"), "tick", 0.2),
        ("mid35", w(35, "midnight"), "dong", 0.5), ("hund35", w(35, "hundred"), "chime", 0.4),
        ("sorry36", w(36, "sorry"), "chime", 0.3), ("ninetynine36", w(36, "ninety-nine"), "tick", 0.3),
        ("hm37", w(37, "hm"), "tick", 0.2), ("good38", w(38, "good"), "chime", 0.3), ("ninety38", w(38, "ninety-eight"), "tick", 0.3),
        ("well40", w(40, "well"), "swell", 0.3),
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
