"""("Never Wave Back", ~2:48) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {2: 0.3, 6: 0.3, 10: 0.4, 14: 0.4, 22: 0.4, 24: 0.4, 38: 0.3, 40: 0.4, 42: 0.3, 43: 0.5, 44: 0.8, 45: 0.6, 49: 0.5, 55: 0.4, 57: 0.4}
LIMIT = 179.0  # user 2026-11-21: GreenBroRants length, 2:15-2:55, never over 2:59
CUT_IN = 0.22  # the last line hard-cuts this far into "pockets" ("Pock-")


def frame(t):
    return round(t * FPS) + 1


def layout():
    lines = json.loads((HERE / "timings.json").read_text())
    shots, t = [], 0.0
    for k, (a, b) in enumerate(lines):
        last = k == len(lines) - 1
        dur = (b - a) + LEAD + 0.06 if last else max(MIN_SHOT, (b - a) + LEAD + GAP + EXTRA.get(k + 1, 0))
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
        ("wave_back", w(1, "back"), "boom", 0.3),
        ("waving", w(2, "waving"), "stinger_soft", 0.25),
        ("pockets", w(3, "pockets"), "whoosh", 0.25),
        ("ice_cream", w(4, "cream"), None, 0),
        ("forty_four", w(5, "forty-four"), "boom", 0.2),
        ("daylight", w(6, "daylight"), "swell", 0.2),
        ("leo", w(7, "forty-four"), "boom", 0.3),
        ("smack", w(10, "smack"), "knock1", 0.5),
        ("june_in", start(12), "chime", 0.2),
        ("grab", w(14, "wrist"), "fthud", 0.4),
        ("ritual_q", start(18), "chime", 0.2),
        ("bus_dad", w(21, "coat"), "riser", 0.25),
        ("at_june", w(22, "june"), "stinger_soft", 0.25),
        ("fence_smack", w(24, "fence"), "knock1", 0.6),
        ("pairs", w(26, "alone"), "stinger_soft", 0.2),
        ("shoo", w(27, "bird"), "whoosh", 0.25),
        ("shoulder", w(28, "shoulder"), "boom", 0.25),
        ("pale", w(30, "pale"), "swell", 0.15),
        ("turn", w(31, "around"), "boom", 0.3),
        ("heart_on", start(35), None, 0),
        ("faster", w(37, "faster"), "riser", 0.25),
        ("snap", w(38, "snap"), "boom", 0.3),
        ("behind", w(39, "behind"), "stinger", 0.25),
        ("tall", w(40, "tall"), "boom", 0.4),
        ("closer", w(40, "closer"), "riser", 0.3),
        ("run3", w(41, "run", 3), "stinger", 0.25),
        ("june_run", start(42), "stinger", 0.3),
        ("waved_back", w(43, "back"), "boom", 0.45),
        ("cloud", start(44), "whoosh", 0.4),
        ("gone", w(45, "gone"), "boom", 0.4), ("heart_off", end(45, 0.3), None, 0),
        ("truth", start(46), "swell", 0.2),
        ("holds_hand", w(47, "hand"), None, 0),
        ("promise", w(49, "steps"), "stinger_soft", 0.2),
        ("june_waver", w(50, "dad"), "boom", 0.3),
        ("no_pell", start(53), "swell", 0.15),
        ("leo_waves", w(55, "faster"), "riser", 0.3),
        ("breath", w(57, "neck"), "stinger_soft", 0.3),
        ("whisper", start(59), None, 0),
        ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
    ]
    out = [dict(id=i, frame=frame(t), sound=snd, gain=g) for i, t, snd, g in ev]
    out.sort(key=lambda e: e["frame"])
    return out


if __name__ == "__main__":
    shots = layout()
    words = word_times(shots)
    you = [t for x, t in words[len(shots)] if x == "pockets"][-1]  # hard cut mid-word: "Pock-"
    shots[-1]["end"] = round(you + CUT_IN, 3)
    (HERE / "shots.json").write_text(json.dumps(shots, indent=1))
    ev = events(shots, words)
    (HERE / "events.json").write_text(json.dumps(ev, indent=1))
    (HERE / "words_full.json").write_text(json.dumps(words, indent=1))
    last = round(shots[-1]["end"] * FPS)
    print(f"{len(shots)} shots, {shots[-1]['end']:.2f}s = {last} frames, {len(ev)} events")
