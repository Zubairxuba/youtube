"""("I'm Fine", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.3, 15: 0.25, 32: 0.25, 38: 0.25}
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
        ("intro_drop", 0.0, "drop", 0.3), ("midnight1", 0.35, "dong", 0.55), ("doubles1", w(1, "doubles"), "creak", 0.6), ("spread1", w(1, "midnight"), "stinger", 0.35),
        ("dead2", w(2, "deadliest"), "boom", 0.35), ("fine2", w(2, "fine"), "stinger_soft", 0.3),
        ("two3", w(3, "two"), "chime", 0.3), ("tooth3", w(3, "toothache"), "click", 0.35), ("twice3", w(3, "twice"), "bolt", 0.45),
        ("give4", w(4, "give"), "chime", 0.35), ("equal4", w(4, "equal"), "whoosh", 0.35), ("hiding5", w(5, "hiding"), "stinger_soft", 0.25), ("gum6", w(6, "gumball"), "click", 0.4),
        ("one7", w(7, "one"), "click", 0.3), ("two7", w(7, "two"), "click", 0.35), ("four7", w(7, "four"), "click", 0.4), ("monday7", w(7, "monday"), "fsqueeze", 0.45), ("five7", w(7, "five"), "fthud", 0.4),
        ("fell8", w(8, "fell"), "whoosh", 0.45), ("land8", w(8, "fell", off=0.6), "fthud", 0.65), ("snap8", w(8, "snapped"), "bolt", 0.7),
        ("hurts9", w(9, "hurts"), "swell", 0.2), ("give9", w(9, "give"), "chime", 0.25), ("half10", w(10, "half"), "tick", 0.2), ("quarter10", w(10, "quarter"), "tick", 0.2), ("nothing10", w(10, "nothing"), "chime", 0.25),
        ("morning11", w(11, "morning"), "chime", 0.3), ("best11", w(11, "best"), "swell", 0.2), ("sleeves12", w(12, "sleeves"), "rip", 0.2),
        ("fine13", w(13, "fine"), "stinger_soft", 0.3), ("tue14", w(14, "tuesday"), "click", 0.35), ("wed14", w(14, "wednesday"), "click", 0.35), ("fri14", w(14, "friday"), "click", 0.35), ("plate14", w(14, "plate", off=-0.15), "bang", 0.6),
        ("peek15", w(15, "peeked"), "creak", 0.5), ("arm15", w(15, "arm", off=-0.4), "riser", 0.25), ("black16", w(16, "black"), "boom", 0.45), ("neck16", w(16, "shoulder"), "stinger", 0.4),
        ("drop17", w(17, "dropped"), "fthud", 0.35), ("math17", w(17, "math"), "carve", 0.35), ("took18", w(18, "took"), "revwhoosh", 0.35), ("hid18", w(18, "hid"), "stinger_soft", 0.35),
        ("six19", w(19, "six"), "dong", 0.25), ("sixty19", w(19, "sixty-four"), "boom", 0.35), ("kill19", w(19, "kill"), "stinger", 0.4),
        ("eleven20", w(20, "eleven"), "dong", 0.45), ("yank21", w(21, "yanked"), "rip", 0.4), ("kill21", w(21, "kill"), "boom", 0.35),
        ("equal22", w(22, "equal"), "chime", 0.4), ("split23", w(23, "split"), "carve", 0.35), ("bruise23", w(23, "bruise"), "chime", 0.35),
        ("thirty24", w(24, "thirty-two"), "swell", 0.3), ("open25", w(25, "opened"), "creak", 0.45), ("pour25", w(25, "pour", off=-0.35), "whoosh", 0.55), ("pour25b", w(25, "pour"), "fthud", 0.45),
        ("flood26", w(26, "flood"), "whoosh", 0.45), ("porch26", w(26, "porch"), "click", 0.5), ("snap26", w(26, "snapped"), "bolt", 0.35),
        ("three27", w(27, "three"), "swell", 0.25), ("stumble28", w(28, "stumbled"), "fthud", 0.3), ("heart_on", start(28), "", 0), ("fine28", w(28, "fine"), "stinger_soft", 0.35),
        ("eleven29", w(29, "eleven"), "dong", 0.55), ("say29", w(29, "say"), "stinger_soft", 0.2), ("rule30", w(30, "rule"), "riser", 0.3),
        ("fine31", w(31, "fine"), "click", 0.25), ("scared31", w(31, "scared"), "stinger_soft", 0.35), ("froze32", w(32, "froze"), "boom", 0.4),
        ("fear33", w(33, "hidden"), "draft", 0.5), ("doubles33", w(33, "doubles"), "boom", 0.35), ("grow33", w(33, "forever", off=-0.2), "stinger", 0.4),
        ("minute34", w(34, "one"), "dong", 0.5), ("heart_off", start(35), "", 0), ("hurts35", w(35, "hurts"), "swell", 0.35),
        ("give36", w(36, "give"), "chime", 0.4), ("leo36", w(36, "leo"), "chime", 0.3), ("juno36", w(36, "juno"), "chime", 0.3), ("street36", w(36, "street"), "swell", 0.35),
        ("black37", w(37, "black"), "revwhoosh", 0.35), ("purple37", w(37, "purple"), "chime", 0.3), ("pink37", w(37, "pink"), "chime", 0.4),
        ("ow38", w(38, "ow", off=-0.05), "bang", 0.35), ("lied39", w(39, "lied"), "stinger_soft", 0.2), ("midnight40", w(40, "give", off=0.4), "dong", 0.45),
        ("rain41", start(41), "draft", 0.35), ("arm41", w(41, "arm"), "stinger_soft", 0.2), ("last42", w(42, "asked"), "chime", 0.2),
        ("great43", w(43, "great"), "stinger_soft", 0.2), ("give43", w(43, "give"), "chime", 0.35), ("hiding44", w(44, "hiding"), "boom", 0.45), ("two44", w(44, "hiding", off=0.9), "click", 0.45),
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
