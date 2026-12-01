"""("Finders Keepers", ~2:40) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
FPS, LEAD, GAP, MIN_SHOT, PAD = 30, 0.12, 0.12, 1.2, 0.03
# line number (1-based): extra seconds of silence after the line, for beats the voice doesn't cover
EXTRA = {1: 0.3, 4: 0.3, 9: 0.4, 22: 0.4, 23: 0.4, 33: 0.5, 34: 0.4, 35: 0.4, 37: 0.5, 42: 0.4, 43: 0.4, 45: 0.6, 46: 0.3, 49: 0.3}
LIMIT = 179.0  # user 2026-11-21: GreenBroRants length, 2:15-2:55, never over 2:59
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
        ("intro_drop", 0.0, "drop", 0.3),
        ("wheel", start(1, 0.1), "tick", 0.35),
        ("call_leo", start(1, 0.5), "whoosh", 0.2),
        ("hand_slip", start(1, 1.0), "stinger_soft", 0.35),
        ("mom_boom", w(1, "mom"), "boom", 0.35),
        ("park", w(2, "dogs"), "stinger_soft", 0.2),
        ("bells1", w(3, "bell"), "bell", 0.35), ("bells1b", w(3, "bell", 1, 0.4), "bellfar", 0.25),
        ("locks", w(4, "lock"), "bolt", 0.4),
        ("calling", w(4, "starts"), "boom", 0.3),
        ("our_bell", w(5, "bell"), "bell", 0.3),
        ("juno_in", w(6, "juno"), "chime", 0.25),
        ("apple1", w(7, "apple"), "chime", 0.15),
        ("ritual_q", start(11), "chime", 0.2),
        ("voices", w(13, "perfectly"), "stinger_soft", 0.25),
        ("anytime", w(14, "anytime"), "swell", 0.15),
        ("anytime2", start(16), "stinger_soft", 0.2),
        ("weird", w(17, "weird"), "boom", 0.2),
        ("sign", w(18, "white"), "stinger_soft", 0.2),
        ("bells2", w(19, "rang"), "bellfar", 0.3),
        ("leo_mom", w(19, "park"), "boom", 0.3),
        ("fell", w(20, "up"), "stinger", 0.25),
        ("free", w(21, "free"), "whoosh", 0.25),
        ("dark", w(22, "dark"), "boom", 0.35),
        ("wheel2", start(23, 0.2), "tick", 0.4), ("spinning", w(23, "spinning"), "stinger", 0.3),
        ("noticing", start(24), "stinger_soft", 0.2),
        ("bite_never", w(25, "bite"), "boom", 0.2),
        ("nobody", w(26, "nobody", 2), "boom", 0.25),
        ("soup", w(27, "soup"), "stinger_soft", 0.2),
        ("fifty", w(28, "years"), "boom", 0.3),
        ("said", w(29, "said"), "stinger_soft", 0.25),
        ("friday", start(30), "swell", 0.15),
        ("ring3", w(31, "bell"), "bell", 0.35), ("lock3", w(31, "door"), "bolt", 0.45),
        ("mom_call", w(32, "sam"), "stinger", 0.3), ("heart_on", w(32, "mom"), None, 0),
        ("no_answer", w(33, "answer"), "boom", 0.25),
        ("quiet", w(34, "stopped"), None, 0), ("bite", w(34, "apple"), "bite", 0.6), ("bite_hit", w(34, "apple", 1, 0.25), "stinger", 0.35),
        ("locked", w(35, "locked"), "boom", 0.4),
        ("mom_voice", w(36, "anytime"), "stinger", 0.35),
        ("her", w(37, "her"), "boom", 0.45), ("heart_off", end(37, 0.2), None, 0),
        ("park_look", w(38, "park"), "swell", 0.15),
        ("once", w(39, "once"), "stinger_soft", 0.2),
        ("alone", w(40, "alone"), "swell", 0.2),
        ("door_open", w(41, "door"), "creak", 0.45),
        ("ring_end", w(42, "bell"), "bell", 0.45), ("yell", w(42, "in"), "swell", 0.25),
        ("drop_apple", w(43, "apple"), "fthud", 0.35),
        ("race", start(44), "chime", 0.2),
        ("gone", w(45, "gone"), "endswell", 0.25), ("one_bite", w(45, "bite"), "chime", 0.2),
        ("home", w(46, "home"), "swell", 0.2),
        ("bells_end", w(47, "ring"), "bellfar", 0.25),
        ("extra_name", w(48, "name"), "bell", 0.25),
        ("calls_back", w(49, "back"), "stinger_soft", 0.25),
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
