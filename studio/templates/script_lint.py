"""Script lint (user 2026-11-27: rule-world mind games, like the reference channels' top Shorts). Run on EVERY draft before showing it:
    python3 studio/templates/script_lint.py projects/<slug>/script_draft.txt
One spoken line per row. Exit 1 if any FAIL. WARN = judge by eye. The story itself is judged by the MANUAL list."""
import re, sys

NUMW = set("one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty thirty forty fifty sixty seventy eighty ninety hundred thousand million half double doubles twice".split())
STOP = set("this that with they them their there then than when what your have from just into about would could every because only like said says more over very back down will been were here world town".split())
WPS = 220 / 60        # 220 words a minute incl. pauses (user 2026-12-06; kit narrator measured 220-221)
# shortcut: B3 only, restore 110-160 s and the line-1 FAIL when B3 closes
MIN, LIMIT = 45.0, 60.0   # B3 (user 2026-12-08): short ride stories; was 110-160 s
# "In this world, ..." / "On my island, ..." / "Everyone ..." / "Every kid ..." / "You get/have/... every ..." / "Never ..." (WORKFLOW §3a.2)
RULE_LINE = re.compile(r"^((in|on|at) (this|my|our) [a-z' -]+, \S+|everyone \S+|every [a-z]+ \S+|you [a-z']+ .*\bevery\b|never \S+)")
TITLE_MAX = 45


def has_number(s):
    return bool(re.search(r"\d", s)) or bool(NUMW & set(re.sub(r"[^a-z ]", " ", s.lower()).split()))


def words_of(lines):
    return {w for l in lines for w in re.findall(r"[a-z']{4,}", l.lower())} - STOP


def lint(lines):
    text = " ".join(lines)
    words = len(text.split())
    est = words / WPS
    res = []

    def chk(level, name, ok, why=""):
        res.append(("PASS" if ok else level, name, "" if ok else why))

    chk("FAIL", f"length {words} words ~{est:.0f}s (limit {LIMIT:.0f}s)", est <= LIMIT, "too long: cut words")
    chk("WARN", "line 1 states the world rule", bool(RULE_LINE.match(lines[0].lower())),
        "open with one plain world rule: 'In this world, anything you hide doubles at midnight.'")
    chk("FAIL", f"length {words} words ~{est:.0f}s (min {MIN:.0f}s)", est >= MIN, f"too short: under {MIN:.0f} s (B3, WORKFLOW §G)")
    chk("WARN", f"{len(lines)} lines (10-20 target)", 10 <= len(lines) <= 20, "line count off")
    chk("WARN", "number in the first 40 words", has_number(" ".join(text.split()[:40])), "make the rule concrete with a number early")
    nums = sum(has_number(l) for l in lines)
    chk("WARN", f"number ladder (numbers in {nums} lines, want >= 2)", nums >= 2, "stakes should climb in numbers")
    quoted = sum('"' in l for l in lines)
    chk("WARN", f"dialogue ({quoted} lines with speech, want >= 3)", quoted >= 3, "let characters speak")
    third = max(3, len(lines) // 3)
    ev = " ".join(lines[1:3]).lower()
    chk("WARN", "lines 2-3 contain the event (a time/day word)", bool(re.search(r"\b(night|tonight|morning|today|yesterday|last|then|monday|tuesday|wednesday|thursday|friday|saturday|sunday|a\.m|p\.m|o'clock|midnight|noon)\b", ev)), "the rule should break by line 3 (~7 s)")
    chk("WARN", "something planted early returns in the last 6 lines", bool(words_of(lines[:third]) & words_of(lines[-6:])),
        "the ending should reuse a planted rule detail or line")
    return res


def title_checks(path, lines):
    """projects/<slug>/title.txt next to the draft: <= 45 chars, no hashtags, shares its rule words with line 1 (WORKFLOW §3c)."""
    import os
    tp = os.path.join(os.path.dirname(os.path.abspath(path)), "title.txt")
    if not os.path.exists(tp):
        return [("FAIL", "title.txt next to the draft", "write the rule-sentence title to projects/<slug>/title.txt")]
    t = open(tp, encoding="utf-8").read().strip()
    res = [("PASS" if len(t) <= TITLE_MAX else "FAIL", f"title {len(t)} chars (max {TITLE_MAX})", "" if len(t) <= TITLE_MAX else "shorten the title"),
           ("PASS" if "#" not in t else "FAIL", "no hashtags in the title", "" if "#" not in t else "remove hashtags")]
    tw = {w for w in re.findall(r"[a-z']{4,}", t.lower())} - STOP
    lw = {w for w in re.findall(r"[a-z']{4,}", lines[0].lower())} - STOP
    share = len(tw & lw) / max(1, len(tw))
    res.append(("PASS" if share >= 0.5 else "WARN", f"line 1 states the title's rule ({share:.0%} of title words)", "" if share >= 0.5 else "line 1 should say the title's rule"))
    return res


def main(path):
    lines = [l.strip() for l in open(path, encoding="utf-8") if l.strip()]
    res = lint(lines) + title_checks(path, lines)
    for lv, name, why in res:
        print(f"{lv:4} {name}" + (f"  -> {why}" if why else ""))
    print("MANUAL (WORKFLOW v3 §3): personal fear in line 1 | one rule | visible villain | event hits the hero by 0:10, no explanation block |"
          " the hero's own plan backfires | a planted line explains why | short sharp final line | shot 1 shows line 1.")
    sys.exit(1 if any(r[0] == "FAIL" for r in res) else 0)


if __name__ == "__main__":
    main(sys.argv[1])
