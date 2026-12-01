"""("The Footprints", 60-100 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 3: 0.25, 8: 0.2, 19: 0.3, 22: 0.3, 25: 0.35}
LIMIT = 100.0  # LEN 2026-11-29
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
        ("open", 0.0, "drop", 0.25), ("prints1", w(1, "footprints"), "tick", 0.2), ("go1", w(1, "go"), "stinger_soft", 0.15),
        ("walk2", w(2, "walked"), "whoosh", 0.15), ("stop3", w(3, "stopped"), "boom", 0.4), ("nothing3", w(3, "nothing"), "stinger_soft", 0.2),
        ("saw4", w(4, "saw"), "tick", 0.15), ("drop4", w(4, "dropped"), "clack", 0.5), ("two5", w(5, "two"), "tick", 0.15), ("anyway5", w(5, "anyway"), "stinger_soft", 0.2),
        ("feet6", w(6, "feet"), "chime", 0.25), ("paws6", w(6, "paws"), "tick", 0.2), ("sleds6", w(6, "sleds"), "tick", 0.25),
        ("tuesday7", w(7, "tuesday"), "tick", 0.15), ("locked7", w(7, "locked"), "click", 0.7), ("off7", w(7, "off"), "fthud", 0.35),
        ("noon8", w(8, "noon"), "chime", 0.2), ("crack8", w(8, "cracking"), "icecrack", 0.5), ("help8", w(8, "help"), "stinger_soft", 0.3),
        ("pip9", w(9, "pip"), "tick", 0.15), ("middle9", w(9, "middle"), "boom", 0.3),
        ("prints10", w(10, "footprints"), "tick", 0.15), ("none10", w(10, "none"), "stinger_soft", 0.2), ("nobody10", w(10, "nobody"), None, 0.0),
        ("street11", w(11, "street"), "whoosh", 0.15), ("stopped11", w(11, "stopped"), "tick", 0.2),
        ("mine12", w(12, "mine"), "chime", 0.2), ("him12", w(12, "him"), "boom", 0.25),
        ("dont13", w(13, "don't"), "stinger_soft", 0.3), ("grab13", w(13, "grabbed"), "rip", 0.2), ("yours13", w(13, "yours"), "tick", 0.2),
        ("looked14", w(14, "looked"), "tick", 0.15), ("juno14", w(14, "juno"), "chime", 0.2),
        ("feet15", w(15, "feet"), "chime", 0.2), ("paws15", w(15, "paws"), "tick", 0.2), ("sleds15", w(15, "sleds"), "swell", 0.3),
        ("leo16", w(16, "leo"), "whoosh", 0.25), ("rope16", w(16, "rope"), "tick", 0.2),
        ("push17", w(17, "pushed"), "slide", 0.3), ("heart_on", w(17, "pushed"), None, 0.0), ("ten17", w(17, "ten"), "tick", 0.3), ("twenty17", w(17, "twenty"), "tick", 0.35),
        ("crack18", w(18, "crack"), "icecrack", 0.85), ("groan18", w(18, "groaned"), "creak", 0.55),
        ("n29", w(19, "twenty-nine"), "tick", 0.35), ("thirty19", w(19, "thirty"), "tick", 0.4), ("last19", w(19, "last"), "riser", 0.35),
        ("flat20", w(20, "flat"), "fthud", 0.55), ("slid20", w(20, "slid"), "slide", 0.6),
        ("grab21", w(21, "grabbed"), "rip", 0.25), ("by21", w(21, "hood"), None, 0.0), ("pull21", w(21, "pull"), "stinger_soft", 0.25),
        ("pulled22", w(22, "pulled"), "slide", 0.45), ("split22", w(22, "split"), "boom", 0.55), ("ice22", w(22, "split", off=-0.1), "icecrack", 0.85), ("splash22", w(22, "split", off=0.3), "splash", 0.6),
        ("shore23", w(23, "shore"), "slide", 0.4), ("lines23", w(23, "lines"), "chime", 0.25),
        ("boot24", w(24, "boot"), "splash", 0.25), ("heart_off", w(23, "shore"), None, 0.0), ("nothing24", w(24, "nothing"), "chime", 0.25),
        ("fell25", w(25, "fell"), "tick", 0.15), ("lay25", w(25, "lay"), "swell", 0.4),
        ("hug26", w(26, "hugged"), "swell", 0.25), ("fresh27", w(27, "fresh"), "chime", 0.35),
        ("door28", w(28, "door"), "creak", 0.2), ("school28", w(28, "school"), "chime", 0.25),
        ("tiny29", w(29, "tiniest"), "chime", 0.45), ("too29", w(29, "too"), "swell", 0.3),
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
