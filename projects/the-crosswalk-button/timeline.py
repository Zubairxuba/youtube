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
EXTRA = {14: 0.35, 16: 0.3, 17: 0.3, 31: 0.3, 33: 0.35, 34: 0.3}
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
        ("rule_boom", w(1, "side"), "boom", 0.3),
        ("light_chime", w(2, "light"), "chime", 0.15),
        ("sign_stinger", w(3, "zero"), "stinger_soft", 0.2),
        ("sneakers_boom", w(6, "stripe"), "boom", 0.25),
        ("pact_chime", w(10, "curb"), "chime", 0.2),
        ("dusk_swell", start(11), "swell", 0.15),
        ("clack1", start(14, 0.05), "knock", 0.4),
        ("button_snap", w(15, "snap"), "boom", 0.35),
        ("chirps", start(16, 0.1), "chime", 0.3),
        ("flicker", w(17, "flickered"), "revwhoosh", 0.25),
        ("stranger_reveal", w(18, "curb"), "boom", 0.4),
        ("leo_frozen", w(19, "jacket"), "stinger", 0.3),
        ("walk_signal", start(20), "chime", 0.25),
        ("scream_stay", w(21, "him"), "stinger_soft", 0.3),
        ("countdown_tick1", start(23), "tick", 0.25),
        ("step_echo", w(24, "second"), "stinger_soft", 0.25),
        ("countdown_tick2", start(25), "tick", 0.25),
        ("stranger_solid", w(27, "tarmac"), "boom", 0.35),
        ("countdown_tick3", start(28), "tick", 0.25),
        ("leo_trapped", w(30, "feet"), "stinger", 0.35),
        ("zero_liquid", w(31, "water"), "boom", 0.45),
        ("clack2", start(33, 0.05), "knock", 0.4),
        ("buzzer_sparks", w(34, "box"), "revwhoosh", 0.35),
        ("rescue_pull", start(35, 0.1), "swell", 0.3),
        ("solid_snap", w(36, "gone"), "boom", 0.4),
        ("empty_shoes", w(37, "stripe"), "chime", 0.3),
        ("silence_swell", start(38), "swell", 0.2),
        ("pact_end", w(40, "curb"), "chime", 0.25),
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
