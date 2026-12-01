"""("The Lemonade Stand", ~2:30) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {14: 0.3, 29: 0.3, 33: 0.3, 40: 0.2}
LIMIT = 155.0  # user 2026-11-24: about 2:25-2:35 for The Menu (was under 2:00)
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
        ("intro_drop", 0.0, "drop", 0.35),
        ("rule_sting", w(1, "back"), "stinger_soft", 0.3),
        ("sign_sting", w(2, "memory"), "chime", 0.25),
        ("why_sting", w(3, "why"), "stinger_soft", 0.3),
        ("leo_sting", w(4, "name"), "stinger_soft", 0.25),
        ("zest_sting", w(5, "grandpa"), "stinger_soft", 0.3),
        ("line_sting", w(6, "twelve"), "stinger", 0.3),
        ("died", w(8, "died"), "boom", 0.4),
        ("awning_sting", w(9, "awning"), "stinger_soft", 0.3),
        ("cup1", w(13, "cup"), "chime", 0.25),
        ("photo_a", w(14, "photo"), "click", 0.5), ("drink_a", w(14, "drank"), "slurp", 0.45),
        ("clear", w(15, "clear"), "stinger_soft", 0.3),
        ("two", w(16, "two"), "click", 0.5), ("three", w(16, "three"), "click", 0.5), ("four", w(16, "four"), "click", 0.5),
        ("nine", w(17, "nine"), "stinger_soft", 0.3),
        ("combo", w(18, "combo"), "stinger_soft", 0.3),
        ("new", w(19, "new"), "stinger", 0.35),
        ("stranger", w(21, "stranger"), "stinger", 0.35),
        ("stitched", w(22, "stitched"), "stinger_soft", 0.3),
        ("goback", w(24, "back"), "stinger_soft", 0.3),
        ("traded", w(26, "traded"), "stinger", 0.35),
        ("met", w(27, "met"), "stinger_soft", 0.3),
        ("photo_b", w(29, "photo"), "click", 0.5),
        ("slid", w(30, "slid"), "chime", 0.25),
        ("glass", w(31, "glass"), "stinger_soft", 0.25),
        ("drink_b", w(32, "drank"), "slurp", 0.5),
        ("cupdrop", w(33, "dropped"), "fthud", 0.35),
        ("hugged", w(35, "hugged"), "chime", 0.3),
        ("remember", w(36, "remember"), "stinger_soft", 0.3),
        ("jar", w(37, "jar"), "stinger_soft", 0.25),
        ("sweet", w(38, "sweet"), "chime", 0.25),
        ("smiles", w(39, "smiles"), "stinger", 0.35),
        ("count", w(40, "thirty-one"), "stinger_soft", 0.3),
        ("tag_boom", w(42, "trade"), "boom", 0.45),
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
