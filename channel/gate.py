#!/usr/bin/env python3
"""The gate (WORKFLOW §G): baseline, block verdicts, videos due for 48 h numbers, next video's block/arm/slot.

  python3 channel/gate.py            report on channel/retention.csv
  python3 channel/gate.py --selftest

Rows: block = v1... (baseline) | v2 single | B1, B2, ... ; arm = A | B (B1 has only B).
Baseline = median stayed % of the v1 rows with metric studio_stayed (proxy rows if no Studio rows yet).
"""
import csv, math, statistics, sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

CSV = Path(__file__).with_name("retention.csv")
PKT = timezone(timedelta(hours=5))
PER_ARM = 6
# Set to "" when IMPROVEMENTS phase 3C (camera v4) is DONE.
HOLD = ""   # lifted 2026-12-02 (user chose A): the Last Picked rehearsal is the camera v4 proof, see WORKFLOW §4
# The test agenda (§G). Change only when a block closes or the user asks.
BLOCKS = [
    ("B1", "v3 package + 3 posts a day (one arm, vs baseline)", False),
    ("B2", "first 2 seconds: v3 opening (A) vs bold opening (B)", True),
    ("B3", "short (45-60 s) ride/challenge stories (one arm, vs baseline)", False),
    ("B4", "voice energy: held tempo 1.06 (A) vs tempo 1.16 / pause 0.06 (B)", True),
    ("B5", "character appeal CHAR: held (A) vs bold faces + bigger heads (B)", True),
]
CLOSED = {"B2"}   # ended unread: user switched to ride stories, 2026-12-08


def num(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


def phi(z):
    return 0.5 * (1 + math.erf(z / math.sqrt(2)))


def baseline(rows):
    base = [r for r in rows if r["block"].startswith("v1") and num(r["stayed_pct"]) is not None]
    studio = [r for r in base if r["metric"] == "studio_stayed"]
    use, kind = (studio, "studio_stayed") if len(studio) >= 5 else (base, "proxy (paste Studio numbers to replace it)")
    vals = [num(r["stayed_pct"]) for r in use]
    if len(vals) < 2:
        return None, None, kind
    return statistics.median(vals), statistics.stdev(vals), kind


def verdict(block, two_arm, rows, base):
    """-> (state, text). state: RUNNING | PASS | DROP."""
    arms = {a: [r for r in rows if r["block"] == block and r["arm"] == a] for a in "AB"}
    done = {a: [r for r in v if num(r["stayed_pct"]) is not None] for a, v in arms.items()}
    need = ("A", "B") if two_arm else ("B",)
    have = ", ".join(f"{a} {len(done[a])}/{PER_ARM}" for a in need)
    if any(len(done[a]) < PER_ARM for a in need):
        return "RUNNING", f"measured {have}"
    b = [num(r["stayed_pct"]) for r in done["B"]]
    bv = [num(r["views_48h"]) for r in done["B"] if num(r["views_48h"]) is not None]
    single = max(b) >= 70 or (bv and max(bv) >= 5000)
    if not two_arm:
        ok = statistics.median(b) >= base + 5 or single
        return ("PASS" if ok else "DROP"), f"median {statistics.median(b):.1f} vs baseline {base:.1f} (+5 needed)"
    a = [num(r["stayed_pct"]) for r in done["A"]]
    av = [num(r["views_48h"]) for r in done["A"] if num(r["views_48h"]) is not None]
    views_win = bool(av and bv) and statistics.median(bv) >= 1.5 * statistics.median(av)
    ok = statistics.mean(b) >= statistics.mean(a) + 3 or views_win or single
    return ("PASS" if ok else "DROP"), f"mean B {statistics.mean(b):.1f} vs A {statistics.mean(a):.1f} (+3 needed)"


def due(rows, now):
    out = []
    for r in rows:
        if num(r["stayed_pct"]) is not None or not r.get("posted_at"):
            continue
        try:
            t = datetime.strptime(r["posted_at"], "%Y-%m-%d %H:%M").replace(tzinfo=PKT)
        except ValueError:
            try:  # date only (older rows): assume the latest slot
                t = datetime.strptime(r["posted_at"], "%Y-%m-%d").replace(hour=21, tzinfo=PKT)
            except ValueError:
                continue
        if now - t >= timedelta(hours=48):
            out.append(f"{r['title']} (posted {r['posted_at']}, {int((now - t).total_seconds() // 3600)} h ago)")
    return out


def next_video(rows):
    """The first block with fewer than PER_ARM built videos per arm; arms alternate A,B,A,B... so 3 slots rotate."""
    for block, desc, two_arm in BLOCKS:
        if block in CLOSED:
            continue
        built = [r for r in rows if r["block"] == block]
        cap = PER_ARM * (2 if two_arm else 1)
        if len(built) < cap:
            k = len(built)
            arm = ("A" if k % 2 == 0 else "B") if two_arm else "B"
            return block, desc, arm, k % 3 + 1
    return None, "all blocks built: pick the next variable with the user", None, None


def report(rows, now):
    base, sd, kind = baseline(rows)
    print(f"Baseline: {base:.1f}% stayed (median, {kind}); spread {sd:.1f} points per video" if base else "Baseline: not enough rows")
    if sd:
        se = sd * math.sqrt(2 / PER_ARM)
        print(f"A/B odds at {PER_ARM} per arm, +3 bar: a real +5 passes {1 - phi((3 - 5) / se):.0%}, no effect passes {1 - phi(3 / se):.0%}")
    for block, desc, two_arm in BLOCKS:
        if any(r["block"] == block for r in rows):
            st, txt = verdict(block, two_arm, rows, base or 0)
            if block in CLOSED:
                st = "CLOSED"
            print(f"{block} {st:8} {desc}: {txt}")
    d = due(rows, now)
    print("Due for 48 h numbers (ask the user):" if d else "Due for 48 h numbers: none")
    for x in d:
        print("  -", x)
    block, desc, arm, slot = next_video(rows)
    print(f"Next video: {block} arm {arm}, slot {slot} ({desc})" if block else f"Next video: {desc}")
    if HOLD:
        print(HOLD)


def load(path=CSV):
    with open(path, newline="") as f:
        rows = list(csv.DictReader(f))
    for r in rows:
        for k in ("posted_at", "arm", "slot"):
            r.setdefault(k, "")
            r[k] = r[k] or ""
    return rows


def selftest():
    def row(block, arm, stayed, views="", posted=""):
        return {"title": f"{block}{arm}{stayed}", "block": block, "arm": arm, "metric": "studio_stayed",
                "stayed_pct": str(stayed) if stayed is not None else "", "views_48h": str(views), "posted_at": posted}
    base = [row("v1 baseline", "", v) for v in (52, 54, 56, 56, 58, 60)]
    assert baseline(base)[0] == 56
    b1 = [row("B1", "B", v) for v in (60, 61, 62, 59, 63, 64)]
    assert verdict("B1", False, base + b1, 56)[0] == "PASS"
    assert verdict("B1", False, base + b1[:5], 56)[0] == "RUNNING"
    lo = [row("B1", "B", v) for v in (55, 56, 57, 56, 55, 58)]
    assert verdict("B1", False, base + lo, 56)[0] == "DROP"
    lo[0]["views_48h"] = "6000"
    assert verdict("B1", False, base + lo, 56)[0] == "PASS"
    a = [row("B2", "A", v, 1200) for v in (55, 56, 57, 55, 56, 57)]
    b = [row("B2", "B", v, 1300) for v in (59, 60, 58, 59, 60, 59)]
    assert verdict("B2", True, a + b, 56)[0] == "PASS"
    b2 = [row("B2", "B", v, 1300) for v in (56, 57, 57, 56, 58, 57)]
    assert verdict("B2", True, a + b2, 56)[0] == "DROP"
    b3 = [row("B2", "B", v, 2000) for v in (56, 57, 57, 56, 58, 57)]
    assert verdict("B2", True, a + b3, 56)[0] == "PASS"  # views 1.5x
    # next video: B1 fills first (all arm B), then B2 alternates A,B,A / B,A,B
    assert next_video(base)[:2] == ("B1", BLOCKS[0][1]) and next_video(base)[2:] == ("B", 1)
    built = base + b1 + [row("B2", "A", None), row("B2", "B", None), row("B2", "A", None)]
    assert next_video(built)[0] == "B3" and next_video(built)[2:] == ("B", 1)  # B2 is closed
    assert next_video(base + [row("single", "", 50)] * 3)[2:] == ("B", 1)  # rejected singles count toward no block
    now = datetime(2026, 12, 5, 12, 0, tzinfo=PKT)
    pend = [row("B1", "B", None, posted="2026-12-03 11:00"), row("B1", "B", None, posted="2026-12-04 18:00")]
    assert len(due(pend, now)) == 1
    print("selftest OK")


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        selftest()
    else:
        report(load(), datetime.now(PKT))
