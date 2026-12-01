"""("The Liar", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 8: 0.2, 14: 0.35, 30: 0.35, 41: 0.3}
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
        ("open", 0.0, "drop", 0.25), ("red1", w(1, "red"), "swell", 0.3), ("sun1", w(1, "sunrise"), "chime", 0.25),
        ("tie2", w(2, "ties"), "pop", 0.45), ("lift2", w(2, "lifts"), "whoosh", 0.35),
        ("two3", w(3, "two"), "tick", 0.2), ("boots3", w(3, "iron"), "fthud", 0.65),
        ("pop4", w(4, "pop"), "tick", 0.2), ("truth5", w(5, "truth"), "pop", 0.7), ("true5", w(5, "true"), "pop", 0.7),
        ("leo6", w(6, "leo"), "swell", 0.3),
        ("twelve7", w(7, "twelve"), "chime", 0.25), ("scale7", w(7, "weigh-in"), "click", 0.4), ("sixty7", w(7, "sixty-eight"), "dong", 0.3),
        ("two8", w(8, "two"), "stinger_soft", 0.3), ("down8", w(8, "down"), "boom", 0.25),
        ("asked9", w(9, "asked"), "stinger_soft", 0.15), ("lunch10", w(10, "lunchbox"), "clack", 0.45),
        ("take11", w(11, "take"), "rip", 0.15), ("hungry11", w(11, "hungry"), "chime", 0.2), ("lucky12", w(12, "lucky"), "chime", 0.3),
        ("throw13", w(13, "threw"), "whoosh", 0.55), ("crash14", w(14, "crash"), "glass", 0.8), ("who15", w(15, "who"), "bang", 0.35),
        ("open16", w(16, "opened"), "stinger_soft", 0.2), ("broke17", w(17, "broke"), "boom", 0.35), ("let18", w(18, "let"), "stinger_soft", 0.3),
        ("night19", start(19), "draft", 0.35), ("two19", w(19, "two"), "tick", 0.3), ("one19", w(19, "one"), "tick", 0.3),
        ("sun20", start(20), "birds", 0.3), ("window20", w(20, "window"), "creak", 0.4),
        ("lace21", w(21, "shoelace"), "boom", 0.45), ("float22", w(22, "floating"), "riser", 0.35), ("drift22", w(22, "drifting"), "draft", 0.35),
        ("back23", w(23, "take"), "whoosh", 0.2), ("nine24", w(24, "nine"), "dong", 0.4), ("clouds25", w(25, "clouds"), "riser", 0.35),
        ("words26", w(26, "words"), "stinger_soft", 0.25), ("which27", w(27, "which"), "chime", 0.45),
        ("throw28", w(28, "threw"), "whoosh", 0.55), ("break28", w(28, "break"), "stinger_soft", 0.2), ("catch29", w(29, "caught"), "clack", 0.65),
        ("smash30", w(30, "smash"), "glass", 0.85), ("pop30", w(30, "pop", off=-0.05), "pop", 0.95),
        ("math31", w(31, "thirteen"), "tick", 0.35), ("lbs31", w(31, "sixty-eight"), "chime", 0.3),
        ("sink32", w(32, "sank"), "draft", 0.35), ("land32", w(32, "grass"), "fthud", 0.4),
        ("fault33", w(33, "fault"), "stinger_soft", 0.2), ("sweep33", w(33, "sweeping"), "rip", 0.2),
        ("point34", w(34, "pointed"), "whoosh", 0.2), ("box35", w(35, "lunchbox"), "clack", 0.35),
        ("heart_on", start(36), "", 0), ("thirteen36", w(36, "thirteen"), "dong", 0.35), ("lost36", w(36, "lost"), "boom", 0.35),
        ("under37", w(37, "under"), "stinger_soft", 0.2), ("shrug38", w(38, "shrugged"), "swell", 0.2), ("lunch38", w(38, "lunch"), "chime", 0.2),
        ("heart_off", start(39), "", 0), ("mom39", w(39, "mom"), "stinger_soft", 0.1), ("loaf39", w(39, "loaf"), "rip", 0.25),
        ("flop40", w(40, "flopped"), "fthud", 0.4),
        ("popa41", w(41, "pop", off=-0.05), "pop", 0.8), ("popb41", w(41, "pop", 2, -0.05), "pop", 0.8), ("popc41", w(41, "pop", 3, -0.05), "pop", 0.85), ("gone41", w(41, "gone"), "chime", 0.4),
        ("true42", w(42, "true"), "swell", 0.35), ("job43", w(43, "job"), "chime", 0.35), ("two43", w(43, "two"), "chime", 0.3),
        ("hands44", w(44, "hands"), "boom", 0.35),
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
