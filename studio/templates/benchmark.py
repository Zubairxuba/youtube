"""Benchmark a finished video against GreenBroRants (user 2026-11-23: "improve our system after every video").
Run with studio/venv/bin/python from anywhere:
    benchmark.py <project_dir> "<Title>"     -> measures, appends a row to channel/benchmark.csv, prints us vs GreenBroRants
    benchmark.py --ref <video.mp4> ...       -> measures reference videos only (no camlog), prints rows
The SAME measurements run on our video and on reference/greenbrorants/*.mp4, so the numbers compare fairly.
Picture: seconds per shot (ffmpeg scene cuts > 0.25), frozen %, in-shot motion, brightness.
Camera (ours only, from qa/camlog.txt): share of inserts, tight shots (close/extreme), wides, low/high/dutch angles.
"""
import csv, datetime, glob, json, re, subprocess, sys
from collections import Counter
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
from motion_qa import FF, measure  # noqa: E402  (frozen %, motion; same thresholds as the QA gate)

ROOT = Path(__file__).resolve().parents[2]
CSV = ROOT / "channel" / "benchmark.csv"
REFS = sorted(glob.glob(str(ROOT / "reference" / "greenbrorants" / "*.mp4")))
COLS = ["date", "title", "s_per_shot", "s_per_shot_log", "frozen_pct", "motion", "brightness",
        "insert_pct", "tight_pct", "wide_pct", "low_high_dutch_pct"]


def picture(path):
    out = subprocess.run([FF, "-hide_banner", "-i", path, "-vf", "select='gt(scene,0.25)',metadata=print",
                          "-an", "-f", "null", "-"], capture_output=True, text=True).stderr
    cuts = len(re.findall(r"pts_time:", out))
    dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                               capture_output=True, text=True).stdout)
    raw = subprocess.run([FF, "-v", "error", "-i", path, "-vf", "fps=2,scale=72:128,format=gray", "-f", "rawvideo", "-"],
                         capture_output=True, check=True).stdout
    bright = float(np.frombuffer(raw, np.uint8).mean())
    frozen, motion, _ = measure(path)
    return {"s_per_shot": round(dur / (cuts + 1), 2), "frozen_pct": round(frozen * 100, 1),
            "motion": round(motion, 2), "brightness": round(bright, 1)}


def camera(camlog):
    rows = [l for l in Path(camlog).read_text().splitlines() if l.startswith("[CAMQA]")]
    if not rows:
        return {}
    size = Counter(r.split()[2] for r in rows)
    ang = Counter(re.search(r"angle=(\S+)", r).group(1) for r in rows)
    keys = sum(l.startswith("[CAMKEY]") for l in Path(camlog).read_text().splitlines())   # hand-keyed shots (2026-11-26): real shots too
    n = len(rows) + keys
    pct = lambda k: round(100 * k / n, 1)
    return {"shots_log": n, "insert_pct": pct(size["insert"]), "tight_pct": pct(size["close"] + size["extreme"]),
            "wide_pct": pct(size["wide"]), "low_high_dutch_pct": round(100 * (ang["low"] + ang["high"] + ang["dutch"]) / len(rows), 1)}   # keyframe angles are unknown


def ref_range():
    rows = [picture(p) for p in REFS]
    return {k: (min(r[k] for r in rows), max(r[k] for r in rows)) for k in rows[0]} if rows else {}


if __name__ == "__main__":
    if sys.argv[1] == "--ref":
        for p in sys.argv[2:]:
            print(p, picture(p))
        sys.exit(0)
    proj, title = Path(sys.argv[1]), sys.argv[2]
    row = {"date": datetime.date.today().isoformat(), "title": title}
    row.update(picture(str(proj / "full_video.mp4")))
    row.update(camera(proj / "qa" / "camlog.txt"))
    shots = json.loads((proj / "shots.json").read_text())
    if row.get("shots_log"):   # real shots from the camera log; scene detection also fires on big jumps INSIDE a shot
        row["s_per_shot_log"] = round(shots[-1]["end"] / row["shots_log"], 2)
    assert 0 < row["s_per_shot"] < 10 and 0 <= row["frozen_pct"] <= 100, row   # self-check: a broken measure fails loudly
    new = not CSV.exists()
    with CSV.open("a", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLS)
        if new:
            w.writeheader()
        w.writerow({k: row.get(k, "") for k in COLS})
    ref = ref_range()
    print(f"{'metric':<20}{'ours':>10}   GreenBroRants ({len(REFS)} refs)")
    for k in ["s_per_shot", "frozen_pct", "motion", "brightness"]:
        lo, hi = ref.get(k, ("?", "?"))
        print(f"{k:<20}{row[k]:>10}   {lo} - {hi}")
    print(f"{'s_per_shot_log':<20}{row.get('s_per_shot_log', '-'):>10}   (real shots; if s_per_shot is much lower, shots have jumps that read as cuts)")
    for k in ["insert_pct", "tight_pct", "wide_pct", "low_high_dutch_pct"]:
        print(f"{k:<20}{row.get(k, '-'):>10}   (eyeballed: insert ~25-33, tight = most people shots, low/high/dutch common)")
    print(f"appended to {CSV}")
