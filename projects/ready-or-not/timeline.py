"""("Ready or Not", ~1:50) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {14: 0.3, 16: 0.3, 17: 0.3, 27: 0.3, 28: 0.4, 33: 0.3}
LIMIT = 119.0  # user 2026-11-22: UNDER 2:00
CUT_IN = 0.0  # no mid-word cut: the story ends on a full "Last one's it." + a 1.8 s hold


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
    """{line: [(word, t_full)]} on the full timeline."""
    out = {}
    for t, w, ln in words_with_times(HERE):
        s = shots[ln]
        out.setdefault(ln + 1, []).append((w.strip("*\",.?!").lower(), round(s["start"] + LEAD + (t - s["say"][0]), 3)))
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
        ("rule_boom", w(1, "again"), "boom", 0.3),
        ("count6", w(2, "always"), "chime", 0.15),
        ("porch", w(3, "too"), "stinger_soft", 0.15),
        ("posters", w(5, "gate"), "stinger_soft", 0.2),
        ("extra_still", w(6, "still"), "swell", 0.15),
        ("button", w(10, "button"), "chime", 0.2),
        ("pinky1", w(11, "not"), "chime", 0.2),
        ("ava_seek", start(12), "swell", 0.12),
        ("seven", w(13, "pairs"), "stinger", 0.3),
        ("heart_on", start(14), None, 0), ("extra14", w(14, "extra"), "boom", 0.35),
        ("scream", w(15, "look"), "stinger_soft", 0.25),
        ("found_ava", w(16, "you"), "boom", 0.4),
        ("fold_ava", start(17, 0.1), "revwhoosh", 0.35), ("gone_ava", w(17, "gone"), "boom", 0.4),
        ("heart_off", end(17, 0.3), None, 0),
        ("poster_new", w(19, "button"), "stinger_soft", 0.25),
        ("alone", w(20, "alone"), "swell", 0.2),
        ("vanished", w(21, "week"), "boom", 0.3),
        ("in_there", w(23, "there"), "stinger_soft", 0.25),
        ("town_no", w(25, "no"), "stinger_soft", 0.2),
        ("pinky2", w(26, "not"), "chime", 0.2),
        ("found_juno", w(27, "you"), "boom", 0.4),
        ("fold_juno", start(28, 0.1), "revwhoosh", 0.4),
        ("count_slow", start(29), "tick", 0.25),
        ("enter", w(30, "breathing"), "swell", 0.3),
        ("found_mia", w(32, "you"), "chime", 0.35),
        ("rise", w(33, "up"), "swell", 0.25),
        ("sun", w(34, "up"), "endswell", 0.2),
        ("cry", w(35, "cry"), "chime", 0.25),
        ("together", w(36, "together"), "chime", 0.2),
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
