"""("Never Hold The Most Coins At Noon", 110-160 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {11: 0.3, 17: 0.3, 24: 0.2, 28: 0.35, 41: 0.25, 42: 0.35}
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
        ("open", 0.0, "drop", 0.3), ("coins1", 0.05, "chime", 0.35),
        ("door3", w(3, "door"), "creak", 0.25), ("pour3", w(3, "coins"), "chime", 0.45), ("pour3b", w(3, "feet"), "slide", 0.25),
        ("coin4", w(4, "door"), "chime", 0.2),
        ("clock5", w(5, "noon"), "dong", 0.2), ("shoes6", w(6, "shoes"), "stinger_soft", 0.3),
        ("board7", w(7, "forty"), "boom", 0.2), ("coins8", w(8, "coins"), "chime", 0.25),
        ("take9", w(9, "hand"), "click", 0.3),
        ("run10", w(10, "square"), "chime", 0.25),
        ("splash11", w(11, "fountain", 1), "splash", 0.35), ("spit11", w(11, "spits"), "splash", 0.4),
        ("love13", w(13, "love"), "swell", 0.2), ("shoes13", w(13, "shoes"), "chime", 0.15),
        ("clock14", w(14, "seven"), "tick", 0.3), ("grab14", w(14, "grabbed"), "boom", 0.35),
        ("nine15", w(15, "three"), "chime", 0.25),
        ("slam17", w(17, "slam"), "bang", 0.5), ("lock18", w(18, "locked"), "bolt", 0.45),
        ("coins19", w(20, "coins"), "chime", 0.3),
        ("eleven22", w(22, "eleven"), "dong", 0.2), ("tie23", w(23, "tie"), "stinger_soft", 0.25),
        ("took24", w(24, "took"), "boom", 0.4),
        ("heart_on", start(25), None, 0.0),
        ("grab25", w(25, "grabbed"), "slide", 0.3), ("no26", w(26, "no"), "drop", 0.3),
        ("turn28", w(28, "turn"), "stinger_soft", 0.3),
        ("climb29", w(29, "most"), "riser", 0.2),
        ("shout30", w(30, "everybody"), "boom", 0.25),
        ("reach33", w(34, "hand"), "chime", 0.25), ("grab35", w(35, "grabbing"), "chime", 0.35), ("fall36", w(36, "fell"), "chime", 0.3),
        ("eleven38", w(38, "eleven"), "stinger_soft", 0.4),
        ("heart_off", start(40), None, 0.0),
        ("splash40", w(40, "fountain"), "splash", 0.5), ("sink41", w(41, "sank"), "swell", 0.2),
    ] + [(f"bell42_{i}", start(42) + 0.05 + 0.22 * i, "dong", 0.22) for i in range(6)] + [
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
