"""("The Calendar", under 2:00) ONE timeline for picture AND sound. Run with studio/venv/bin/python:  timeline.py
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
EXTRA = {1: 0.35, 10: 0.35, 13: 0.35, 16: 0.2, 28: 0.3, 31: 0.25, 34: 0.3, 35: 0.35}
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
        ("intro_drop", 0.0, "drop", 0.3), ("open1", w(1, "opened"), "creak", 0.65), ("choc1", w(1, "chocolate"), "stinger", 0.35), ("mom1", w(1, "mom"), "boom", 0.4),
        ("gone2", w(2, "gone"), "stinger_soft", 0.35), ("eight2", w(2, "eight"), "click", 0.35), ("six3", w(3, "six"), "dong", 0.4), ("name3", w(3, "name"), "riser", 0.2),
        ("dec4", w(4, "december"), "chime", 0.3), ("lined4", w(4, "lined"), "swell", 0.2), ("box5", w(5, "box"), "bell", 0.2), ("cards5", w(5, "cards"), "click", 0.35),
        ("love6", w(6, "love"), "chime", 0.25), ("surprise6", w(6, "surprise"), "stinger_soft", 0.25), ("crayon7", w(7, "crayon"), "click", 0.35), ("drop7", w(7, "dropped"), "fthud", 0.35),
        ("one8", w(8, "one"), "creak", 0.55), ("baker8", w(8, "baker"), "stinger_soft", 0.4), ("hat8", w(8, "hat"), "boom", 0.35),
        ("two9", w(9, "two"), "creak", 0.4), ("five9", w(9, "five"), "creak", 0.45), ("axes10", w(10, "axes"), "whoosh", 0.4), ("snap10", w(10, "snapped"), "bolt", 0.7), ("half10", w(10, "half"), "bang", 0.35),
        ("twin11", w(11, "twin"), "stinger_soft", 0.35), ("cardigan11", w(11, "cardigan"), "chime", 0.25), ("six12", w(12, "six"), "tick", 0.2), ("pancakes12", w(12, "pancakes"), "stinger_soft", 0.25),
        ("rip13", w(13, "ripped"), "rip", 0.55), ("stomp13", w(13, "stomped"), "fthud", 0.65), ("flat13", w(13, "flat"), "fsqueeze", 0.45), ("slid14", w(14, "slid"), "slurp", 0.5), ("same14", w(14, "same"), "stinger", 0.35),
        ("stop15", w(15, "stop"), "click", 0.3), ("behind15", w(15, "behind"), "whoosh", 0.3), ("card16", w(16, "card"), "chime", 0.35), ("crayon16", w(16, "crayon"), "swell", 0.25),
        ("sense17", w(17, "sense"), "riser", 0.3), ("c1", w(18, "one"), "click", 0.45), ("pink18", w(18, "pink"), "chime", 0.25), ("c2", w(19, "two"), "click", 0.45), ("perfume19", w(19, "perfume"), "draft", 0.4),
        ("c3", w(20, "three"), "click", 0.45), ("scared20", w(20, "scared"), "stinger_soft", 0.45), ("bad21", w(21, "bad"), "swell", 0.2), ("most21", w(21, "most"), "boom", 0.4),
        ("reach22", w(22, "reached"), "creak", 0.3), ("pull22", w(22, "pulled"), "whoosh", 0.4), ("m23", start(23, 1.66), "click", 0.45), ("o23", start(23, 1.9), "click", 0.45), ("mm23", start(23, 2.14), "stinger", 0.45),  # measured on the audio: whisper bunched M, O, M
       
        ("me24", w(24, "me"), "stinger_soft", 0.3), ("knelt25", w(25, "knelt"), "fthud", 0.25), ("love25", w(25, "love"), "swell", 0.35),
        ("strike26", w(26, "struck"), "dong", 0.55), ("eleven26", w(26, "eleven"), "dong", 0.55), ("gold26", w(26, "gold"), "chime", 0.35), ("no27", w(27, "no"), "click", 0.35), ("swaps27", w(27, "swaps"), "chime", 0.35),
        ("heart_on", start(28), "", 0), ("cross28", w(28, "crossed"), "carve", 0.45), ("frost28", w(28, "frost"), "click", 0.3), ("off28", w(28, "slid"), "slurp", 0.45),
        ("really29", w(29, "really"), "swell", 0.3), ("still30", w(30, "still"), "click", 0.25), ("write30", w(30, "write"), "riser", 0.3),
        ("stuck31", w(31, "stuck"), "bell", 0.3), ("scratch31", w(31, "scratched"), "carve", 0.6), ("vanish31", w(31, "vanish"), "whoosh", 0.3),
        ("minute32", w(32, "minute"), "dong", 0.35), ("name32", w(32, "name"), "carve", 0.35), ("slide33", w(33, "slide"), "slurp", 0.45),
        ("scream34", w(34, "no"), "stinger", 0.45), ("stuck34", w(34, "stuck"), "boom", 0.5), ("heart_off", start(35), "", 0),
        ("midnight35", w(35, "midnight"), "dong", 0.6), ("slam35", w(35, "slammed"), "bang", 0.75), ("inside35", w(35, "inside"), "drop", 0.4),
        ("dark36", w(36, "dark"), "draft", 0.4), ("cocoa36", w(36, "cocoa"), "slurp", 0.2), ("hi36", w(36, "hi"), "click", 0.25), ("crack37", w(37, "crack"), "creak", 0.3),
        ("soup38", w(38, "soup"), "chime", 0.25), ("brush38", w(38, "brushes"), "revwhoosh", 0.2), ("sister38", w(38, "sister"), "stinger_soft", 0.35), ("love39", w(39, "love"), "swell", 0.3),
        ("crayon40", w(40, "crayon"), "stinger", 0.45), ("who41", w(41, "who"), "riser", 0.25), ("calendar41", w(41, "calendar"), "boom", 0.45), ("end_swell", shots[-1]["end"] - 1.6, "endswell", 0.3),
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
