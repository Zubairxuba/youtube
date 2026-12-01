"""("The Carousel", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.5, 6: 0.15, 17: 0.25, 29: 0.2, 30: 0.5, 33: 0.3, 36: 0.2, 38: 0.4}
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
        ("intro_drop", 0.0, "drop", 0.3), ("balloon", w(1, "balloon"), "chime", 0.3), ("off", w(1, "off"), "stinger", 0.4),
        ("count29", w(2, "twenty-nine"), "click", 0.35), ("count30", w(2, "thirty"), "stinger_soft", 0.35), ("lookup", w(3, "look"), "riser", 0.25),
        ("sunset", w(4, "sunset"), "dong", 0.35), ("wood4", w(4, "wood"), "boom", 0.35), ("tooth5", w(5, "tooth"), "chime", 0.25), ("t758", w(5, "seven"), "dong", 0.4),
        ("gone", w(6, "gone"), "stinger_soft", 0.35), ("who", w(6, "who"), "boom", 0.4), ("lever", w(7, "lever"), "bolt", 0.35), ("forget", w(8, "forget"), "stinger_soft", 0.25),
        ("eyes", w(9, "eyes"), "stinger_soft", 0.3), ("backward", w(10, "backward"), "creak", 0.35), ("join", w(11, "join"), "boom", 0.35),
        ("chance", w(12, "chance"), "click", 0.35), ("c1", w(14, "one"), "click", 0.35), ("c2", w(15, "two"), "click", 0.35), ("knock1", w(15, "knocks"), "knock1", 0.7),
        ("knock2", w(15, "table"), "knock1", 0.6), ("c3", w(16, "three"), "click", 0.35), ("crown", w(16, "crown"), "chime", 0.35),
        ("t1150", w(17, "eleven"), "dong", 0.4), ("lights", w(17, "lights"), "zap", 0.3), ("start_ride", w(17, "climbed"), "creak", 0.35), ("heart_on", start(18), "", 0),
        ("lap1", w(19, "lap"), "whoosh", 0.45), ("hard", w(19, "hard"), "creak", 0.45), ("ribbons", w(20, "thirty"), "stinger", 0.4),
        ("lap2", w(21, "lap"), "whoosh", 0.45), ("stiff", w(21, "bending"), "creak", 0.5), ("jump", w(22, "jump"), "stinger", 0.4), ("slid", w(23, "slid"), "creak", 0.3),
        ("six", w(24, "six"), "stinger_soft", 0.3), ("years", w(25, "sixty-one"), "boom", 0.4), ("lap3", w(26, "lap"), "whoosh", 0.45), ("neck", w(26, "neck"), "bolt", 0.4),
        ("grin", w(27, "grin"), "chime", 0.35), ("smiles", w(28, "smiles"), "riser", 0.35), ("perfect", w(28, "perfect"), "click", 0.3),
        ("reach", w(29, "stretched"), "whoosh", 0.3), ("touch", w(29, "chipped"), "chime", 0.45), ("heart_off", w(30, "stopped"), "", 0), ("stop_music", w(30, "stopped"), "bang", 0.4),
        ("sneeze", w(30, "sneezed"), "slurp", 0.5), ("pink", w(31, "pink"), "swell", 0.35), ("finger", w(32, "finger"), "stinger_soft", 0.3), ("tap", w(33, "knock"), "knock1", 0.7),
        ("tap2", w(33, "desk"), "knock1", 0.6), ("t1159", w(34, "eleven"), "dong", 0.4), ("limp", w(34, "limped"), "knock1", 0.4), ("hat", w(35, "hat"), "creak", 0.3),
        ("which", w(36, "which", 2), "swell", 0.35), ("morning", w(37, "morning"), "chime", 0.3), ("gone2", w(37, "gone"), "stinger_soft", 0.3),
        ("hand", w(38, "hand"), "boom", 0.4), ("run", w(39, "ran"), "whoosh", 0.35), ("you", w(40, "you"), "stinger_soft", 0.25), ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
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
