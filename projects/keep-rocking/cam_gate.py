"""Camera gate (camera v4, WORKFLOW §5): run in the project folder after the one rehearsal pass.
    python3 ../../studio/templates/cam_gate.py [camlog]     (default qa/camlog.txt; exit 1 if any beat fails)
    python3 studio/templates/cam_gate.py --selftest
Lists failing beats only (take stills of those), then crop offsets for off-centre ones (reframe.py WANT, after a take).
HEAD = chin to top of hat / hair as a share of frame height (Framer.headSpan), logged as head=; older logs have none."""
import re, sys
from collections import Counter

HEAD_MAX, REACT = 0.40, (0.50, 0.65)   # WORKFLOW §5.4
TOL = 0.02                             # measurement noise
NX = (0.3, 0.7)
STRIP_640 = 172                        # the 9:16 strip's width in 640ths of the full take (4096x1954 viewport)


def gate(text):
    """[(beat, size, [problems], nx or None)] for every shot line of a camera log, in order."""
    out, run, last = [], 0, None
    for line in text.splitlines():
        k = re.search(r"\[CAMKEY\] (\S+)", line)
        if k:
            bad = ["unchecked"] + (["inside"] if "clear=0" in line else [])
            out.append((k.group(1), "keys", bad, None)); run, last = 0, None
            continue
        m = re.search(r"\[CAMQA\] (\S+) (\S+) (\S+) (.*)", line)
        if not m:
            continue
        key, size = m.group(1), m.group(2)
        f = dict(re.findall(r"(\w+)=(\S+)", m.group(4)))
        bad = []
        if f.get("safe916") == "0": bad.append("cut-off")
        if "X" in f.get("occ", "") + f.get("seen", "") or f.get("blocked") == "true": bad.append("blocked")
        if f.get("clear") == "0": bad.append("inside")
        if float(f.get("htop", 9)) < 0.03: bad.append("head-at-top")
        if f.get("move") == "static": bad.append("static")
        nx = float(f.get("nx", -1))
        if nx != -1 and not NX[0] <= nx <= NX[1]: bad.append("off-centre")
        head = float(f.get("head", -1))
        if size != "insert" and head > 0:
            if line.lstrip().startswith("[REACT]"):
                if not REACT[0] - TOL <= head <= REACT[1] + TOL: bad.append("react-size")
            elif head > HEAD_MAX + TOL: bad.append("head-too-big")
        # more than two cuts in a row from one angle (§5.2); inserts break the run, 15 degrees of yaw is a new angle
        angle = None if size == "insert" or f.get("angle") == "keys" else (f.get("angle"), round(float(f.get("yaw", 0)) / 15))
        run = run + 1 if angle and angle == last else 1
        last = angle
        if angle and run > 2: bad.append("same-angle")
        out.append((key, size, bad, nx if "off-centre" in bad else None))
    return out


def selftest():
    q = "[CAMQA] {} medium Sam angle=eye_level yaw=0 move={} safe916={} occ=ok/ok seen=ok nx={} head={} clear={} blocked=false htop=0.2"
    log = "\n".join([q.format("1.1", "push_in", 1, 0.5, 0.3, 1), q.format("1.2", "static", 0, 0.9, 0.5, 0),
                     q.format("2.1", "push_in", 1, 0.5, 0.3, 1), "[REACT] " + q.format("2.2", "push_in", 1, 0.5, 0.55, 1), "x [CAMKEY] 3.1"])
    r = {k: b for k, _, b, _ in gate(log)}
    assert r["1.1"] == [] and r["2.2"] == ["same-angle"], r
    assert r["1.2"] == ["cut-off", "inside", "static", "off-centre", "head-too-big"], r
    assert r["2.1"] == ["same-angle"] and r["3.1"] == ["unchecked"], r
    print("selftest ok")


if __name__ == "__main__":
    if sys.argv[1:] == ["--selftest"]:
        selftest(); sys.exit(0)
    rows = gate(open(sys.argv[1] if len(sys.argv) > 1 else "qa/camlog.txt").read())
    assert rows, "no CAMQA/CAMKEY lines: not a camera log"
    fails = [r for r in rows if r[2]]
    for key, size, bad, _ in fails:
        print(key, size, ", ".join(bad))
    print(f"{len(rows)} shots, {len(fails)} failing:", dict(Counter(p for r in fails for p in r[2])))
    mix = Counter(r[1] for r in rows)
    print("size mix:", ", ".join(f"{k} {100 * n // len(rows)}%" for k, n in mix.most_common()), "(references: close >= 20%, wide and insert about 5%)")
    want = {k: (round((nx - 0.5) * STRIP_640),) * 2 for k, _, _, nx in rows if nx is not None}
    if want:
        print("reframe.py WANT =", want)
    sys.exit(1 if fails else 0)
