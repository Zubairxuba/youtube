"""("Keep Whistling", B4 arm B, 45-60 s) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {}
LIMIT = 60.0  # WORKFLOW §G B3: 45-60 s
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
    assert 45 <= t <= LIMIT, f"{t:.1f}s is outside 45-{LIMIT}s"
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
    """Every synced beat: (id, time, sound or None). Times come ONLY from words / line ends. Files per sound: assemble.py."""
    def w(line, word, n=1, off=0.0):
        hits = [t for x, t in words.get(line, []) if x == word]
        assert len(hits) >= n, f"word {word!r} not in line {line}"
        return hits[n - 1] + off

    def start(line, off=0.0):
        return shots[line - 1]["start"] + off

    ev = [
        ("open", 0.0, "whistle"), ("lamps1", w(1, "lamps"), "sting"), ("take1", w(1, "take"), None),
        ("sneeze2", w(2, "sneeze"), "sneeze"), ("creaked2", w(2, "creaked"), "creak"), ("sniffed2", w(2, "sniffed"), "sniff"),
        ("whistled3", w(3, "whistled"), "whistle"), ("snapped3", w(3, "snapped"), "clank"), ("quieter3", w(3, "quieter"), None),
        ("fifty4", w(4, "fifty"), None), ("took4", w(4, "took"), "creak"),
        ("turned5", w(5, "turned"), "creak"),
        ("baby6", w(6, "baby"), None), ("cant6", w(6, "whistle"), None),
        ("louder7", w(7, "louder"), "whistle"), ("once7", w(7, "once"), "whistle"),
        ("brighter8", w(8, "brighter"), "hum"), ("pulled8", w(8, "pulled"), "crack"),
        ("stalking9", w(9, "stalking"), "clank"), ("window9", w(9, "window"), None),
        ("bobbing10", w(10, "bobbing"), None), ("dancing10", w(10, "dancing"), "sting"),
        ("lullaby11", w(11, "lullaby"), None), ("slowest11", w(11, "slowest"), "lullaby"),
        ("slower12", w(12, "slower"), None), ("lay12", w(12, "lay"), "thud"),
        ("giggled13", w(13, "giggled"), "giggle"), ("purred13", w(13, "purred"), "purr"),
        ("morning14", w(14, "morning"), "chime"), ("empty14", w(14, "empty"), None), ("yawning14", w(14, "yawning"), "yawn"),
        ("hugged15", w(15, "hugged"), None), ("older15", w(15, "older"), None),
        ("lamp16", w(16, "lamp"), "sting"), ("leans16", w(16, "leans"), "creak"),
        ("end_swell", shots[-1]["end"] - 1.6, "swell"),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=1.0) for i, t, snd in ev]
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
