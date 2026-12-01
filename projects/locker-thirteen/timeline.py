"""("Locker Thirteen", ~1:40) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {14: 0.2, 16: 0.3, 20: 0.2, 21: 0.3, 29: 0.3, 33: 0.3}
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
        ("intro_drop", 0.0, "drop", 0.35),
        ("rule_sting", w(1, "back"), "stinger_soft", 0.3),
        ("pass_tick", w(3, "pass"), "tick", 0.3),
        ("kid_sting", w(7, "counting"), "stinger_soft", 0.3),
        ("c1", w(9, "one"), "tick", 0.3), ("c2", w(9, "two"), "tick", 0.3),
        ("c3", w(10, "three"), "tick", 0.3), ("c4", w(10, "four"), "tick", 0.3),
        ("c5", w(11, "five"), "tick", 0.3), ("c6", w(11, "six"), "tick", 0.3),
        ("c7", w(11, "seven"), "tick", 0.3), ("c8", w(11, "eight"), "tick", 0.3),
        ("c9", w(12, "nine"), "tick", 0.3), ("open_click", w(12, "clicked"), "click", 0.5),
        ("c10", w(13, "ten"), "tick", 0.3), ("c11", w(13, "eleven"), "tick", 0.3),
        ("buzz", w(13, "buzzed"), "buzz", 0.35),
        ("c12", w(14, "twelve"), "tick", 0.35),
        ("thirteen_boom", w(15, "thirteen"), "boom", 0.45),
        ("slide", w(16, "slid"), "revwhoosh", 0.4),
        ("wet_sting", w(17, "wet"), "stinger_soft", 0.3),
        ("door_creak", w(19, "swung"), "creak", 0.4),
        ("pull_sting", w(20, "pulled"), "stinger", 0.35),
        ("slam", w(21, "slammed"), "bang", 0.5),
        ("knock_a", w(21, "knocking"), "knock", 0.35),
        ("monitor_sting", w(22, "thirteen"), "stinger", 0.35),
        ("grin_sting", w(23, "moved"), "stinger_soft", 0.3),
        ("d12", w(26, "twelve"), "bang", 0.4),
        ("d_slams", w(27, "slammed"), "bang", 0.3),
        ("knock_b", w(28, "faster"), "knock", 0.4),
        ("one_hush", w(29, "one"), "drop", 0.3),
        ("creak_13", w(29, "creaked"), "creak", 0.4),
        ("fall_thud", w(30, "fell"), "fthud", 0.5),
        ("wide_sting", w(31, "wide"), "stinger", 0.35),
        ("gone_swell", w(32, "gone"), "swell", 0.3),
        ("sink_draft", w(33, "sank"), "draft", 0.3),
        ("juno_sting", w(35, "laugh"), "stinger_soft", 0.3),
        ("wrong_chime", w(36, "wrong"), "chime", 0.25),
        ("kitchen_chime", start(37, 0.0), "chime", 0.25),
        ("step_creak", w(38, "creaked"), "creak", 0.45),
        ("wall_knock", w(39, "knocking"), "knock", 0.4),
        ("last_boom", w(40, "friends"), "boom", 0.4),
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
