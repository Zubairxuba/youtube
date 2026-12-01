"""("The Slide", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 9: 0.3, 16: 0.3, 21: 0.2, 24: 0.2, 28: 0.3, 33: 0.5, 35: 0.5}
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
        ("intro_drop", 0.0, "drop", 0.35), ("ride1", 0.15, "whoosh", 0.45), ("nineteen", w(1, "nineteen"), "stinger", 0.45),
        ("candles", w(2, "candles"), "snuff", 0.5), ("gone", w(2, "gone"), "boom", 0.3), ("again", w(3, "again"), "stinger_soft", 0.25),
        ("born", w(4, "nine"), "chime", 0.25), ("inch", w(4, "inch"), "click", 0.35), ("april", w(5, "april"), "stinger_soft", 0.25), ("dottie1", w(5, "dottie"), "creak", 0.25),
        ("oclock", w(6, "o'clock"), "dong", 0.4), ("stop7", w(7, "stop"), "stinger_soft", 0.3),
        ("ride2", start(8, 0.05), "whoosh", 0.45), ("split", w(8, "split"), "rip", 0.55), ("ride3", start(9, 0.05), "whoosh", 0.45),
        ("knees", w(9, "knees"), "bolt", 0.45), ("grey", w(9, "grey"), "stinger", 0.45), ("mom", w(10, "mom"), "stinger_soft", 0.3), ("stood", w(11, "stood"), "creak", 0.35),
        ("atone", w(12, "one"), "dong", 0.4), ("stick", w(12, "stick"), "boom", 0.45),
        ("c1", w(14, "one"), "click", 0.35), ("lights", w(14, "light-up"), "chime", 0.2), ("c2", w(15, "two"), "click", 0.35), ("heads", w(15, "heads"), "bite", 0.5),
        ("c3", w(16, "three"), "click", 0.35), ("sammy", w(16, "sammy"), "stinger_soft", 0.35),
        ("push_rule", w(18, "push"), "stinger_soft", 0.25), ("pays", w(18, "pays", 2), "boom", 0.35), ("cost", w(19, "birthday"), "stinger_soft", 0.3),
        ("heart_on", start(21), "", 0), ("t1254", w(21, "twelve"), "dong", 0.35), ("pushed", w(21, "pushed"), "whoosh", 0.4),
        ("a38", w(22, "thirty-eight"), "chime", 0.3), ("tight", w(22, "tight"), "fsqueeze", 0.6), ("a35", w(23, "thirty-five"), "chime", 0.3), ("cracked", w(23, "cracked"), "bolt", 0.35),
        ("a30", w(24, "thirty"), "chime", 0.3), ("popped", w(24, "popped"), "bang", 0.4), ("a27", w(27, "twenty-seven"), "chime", 0.3), ("a21", w(27, "twenty-one"), "chime", 0.35),
        ("lastpush", w(27, "push"), "whoosh", 0.4), ("a24", w(27, "twenty-four"), "chime", 0.4), ("heart_off", w(28, "matched"), "", 0), ("matched", w(28, "matched"), "stinger_soft", 0.2),
        ("shorter", w(28, "inch"), "click", 0.3), ("never_ten", w(29, "ten"), "stinger_soft", 0.25), ("photo", w(31, "photo"), "chime", 0.3), ("her", w(31, "her"), "stinger", 0.4),
        ("six", w(32, "six"), "stinger_soft", 0.25), ("dottie", w(33, "dottie"), "boom", 0.55), ("busy", w(35, "busy"), "boom", 0.4),
        ("truck", start(36, 0.0), "truck", 0.55), ("t1258", w(36, "twelve"), "dong", 0.4), ("sixty", w(37, "sixty"), "stinger_soft", 0.3), ("sleeves", w(37, "sleeves"), "whoosh", 0.3),
        ("birthdays", w(38, "birthdays"), "stinger", 0.4), ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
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
