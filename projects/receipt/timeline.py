"""("Every Kid In This Town Has A Receipt", 110-160 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.1, 12: 0.3, 18: 0.3, 25: 0.3, 31: 0.3, 33: 0.3}
YELL = 1.0   # arm B opening: the voiced clip 'MOM, NO!' (final/yell.wav) plays first; line 1 starts after it
LIMIT = 160.0  # WORKFLOW v2: 110-160 s
CUT_IN = 0.0


def frame(t):
    return round(t * FPS) + 1


def layout():
    lines = json.loads((HERE / "timings.json").read_text())
    shots, t = [], 0.0
    for k, (a, b) in enumerate(lines):
        last = k == len(lines) - 1
        ld = LEAD + (YELL if k == 0 else 0)
        dur = (b - a) + ld + 1.8 if last else max(MIN_SHOT, (b - a) + ld + GAP + EXTRA.get(k + 1, 0))
        shots.append({"start": round(t, 3), "end": round(t + dur, 3), "say": [a, b], "lead": ld, "line": k + 1})
        t += dur
    assert t <= LIMIT, f"{t:.1f}s is over the {LIMIT}s limit"
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    fin = HERE / "final"
    fin.mkdir(exist_ok=True)
    ins, mix = [], []
    for k, s in enumerate(shots):  # same voice laying as finish_sample.plan (fades stop clicks at the cuts)
        a, b = s["say"]
        pre = min(PAD, a)
        ms = int((s["start"] + s["lead"] - pre) * 1000)
        dur = b - a + pre + 0.05
        ins += ["-ss", str(a - pre), "-t", str(dur), "-i", HERE / "narration.mp3"]
        mix.append(f"[{k}:a]afade=t=in:d=0.01,afade=t=out:st={dur - 0.03:.3f}:d=0.03,adelay={ms}|{ms}[l{k}]")
    n = len(shots)
    ins += ["-i", fin / "yell.wav"]
    mix.append(f"[{n}:a]aresample=24000,adelay=0|0[l{n}]")
    graph = ";".join(mix) + ";" + "".join(f"[l{k}]" for k in range(n + 1)) + f"amix=inputs={n + 1}:normalize=0"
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
            res.append((w.strip("*\",.?!:;").lower(), round(shots[ln]["start"] + shots[ln]["lead"] + (t - a), 3)))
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
        return s["start"] + s["lead"] + (s["say"][1] - s["say"][0]) + off

    def start(line, off=0.0):
        return shots[line - 1]["start"] + off

    ev = [
        ("open", 0.0, "bang", 0.5), ("beep1", 0.04, "chime", 0.45),
        ("beep12", w(12, "beeped"), "chime", 0.35), ("tap14", w(14, "tapped"), "knock1", 0.3), ("slid16", w(16, "slid"), "rip", 0.2),
        ("tore17", w(17, "tore"), "rip", 0.45), ("ripped18", w(18, "ripped"), "rip", 0.4), ("stomp19", w(19, "stomping"), "step", 0.4),
        ("beep21", w(21, "beep"), "chime", 0.5), ("slap21", w(21, "slapped"), "bang", 0.3, ), ("lift23", w(23, "lifted"), "whoosh", 0.4),
        ("catch24", w(24, "caught"), "bang", 0.25), ("slam25", w(25, "slammed"), "bang", 0.55), ("kick28", w(28, "kicked"), "whoosh", 0.4),
        ("land28", w(28, "landed"), "bang", 0.45), ("count31", w(31, "counting"), "boom", 0.4), ("press33", w(33, "pressed"), "click", 0.4),
        ("stamp34", w(34, "stamp"), "bang", 0.75), ("drop35", w(35, "dropped"), "chime", 0.3),
        *[(f"tick31_{i}", start(31, 0.9 + i * 0.55), "click", 0.25) for i in range(5)],
        *[(f"tick32_{i}", start(32, 0.4 + i * 0.7), "click", 0.25) for i in range(3)],
        *[(f"st20_{i}", start(20, 0.5 + i * 0.6), "step", 0.45) for i in range(4)],
        *[(f"st36_{i}", start(36, 0.4 + i * 0.55), "step", 0.25) for i in range(4)],
        *[(f"st37_{i}", start(37, 0.2 + i * 0.55), "step", 0.25) for i in range(5)],
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.25),
    ]
    out = [dict(id=e[0], frame=frame(e[1]), sound=e[2], gain=e[3]) for e in ev]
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
