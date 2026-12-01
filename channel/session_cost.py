#!/usr/bin/env python3
"""Cost of one Claude Code session: tool calls, active minutes, split by activity (WORKFLOW §1 targets).

  python3 channel/session_cost.py <session.jsonl>       (sessions: ~/.claude/projects/-Users-macbookm1max-Desktop-youtube/)
  python3 channel/session_cost.py --find <text>         list sessions whose tool calls mention <text> (e.g. a project slug)

Active minutes = gaps between tool calls, gaps over 15 min counted as idle. The time after a call goes to that call's group
(tool run + the model's next turn).
"""
import collections, json, sys
from datetime import datetime
from pathlib import Path

SESSIONS = Path.home() / ".claude/projects/-Users-macbookm1max-Desktop-youtube"
QA = ("assemble", "qa_take", "motion_qa", "cut_sync", "flashes", "score.py", "repair", "reframe")
STILLS = ("screen_capture", "video_capture", "stills.py", "dry_sheet", "strip.py")


def group(name, inp):
    s = json.dumps(inp)[:3000]
    if name in ("Write", "Edit", "MultiEdit"):
        return "write_lua" if inp.get("file_path", "").endswith(".lua") else "write_other"
    if any(k in name or k in s for k in STILLS):
        return "stills_review"
    if "Roblox" in name:
        return "studio_exec"
    if name == "Bash":
        if any(k in s for k in QA):
            return "assemble_qa"
        return "voice" if "voice" in s else "bash_other"
    if name in ("Agent", "advisor"):
        return "review_agents"
    return "read" if name == "Read" else "other"


def calls(path):
    out = []
    for line in open(path):
        try:
            d = json.loads(line)
        except ValueError:
            continue
        if d.get("type") != "assistant" or not d.get("timestamp"):
            continue
        content = (d.get("message") or {}).get("content")
        for c in content if isinstance(content, list) else []:
            if isinstance(c, dict) and c.get("type") == "tool_use":
                ts = datetime.fromisoformat(d["timestamp"].replace("Z", "+00:00"))
                out.append((ts, group(c["name"], c.get("input") or {})))
    return sorted(out, key=lambda x: x[0])


def cost(path):
    ev = calls(path)
    mins, n = collections.Counter(), collections.Counter(g for _, g in ev)
    for (a, g), (b, _) in zip(ev, ev[1:]):
        gap = (b - a).total_seconds()
        if gap <= 900:
            mins[g] += gap / 60
    return len(ev), sum(mins.values()), n, mins


def main():
    if sys.argv[1:2] == ["--find"]:
        for f in sorted(SESSIONS.glob("*.jsonl"), key=lambda p: p.stat().st_mtime):
            if sys.argv[2] in f.read_text(errors="ignore"):
                total, active, _, _ = cost(f)
                print(f"{f.name}  calls {total}  active {active:.0f} min")
        return
    total, active, n, mins = cost(Path(sys.argv[1]))
    print(f"calls {total}  active {active:.0f} min")
    for g, m in mins.most_common():
        print(f"  {g:14} {n[g]:4} calls {m:6.0f} min")


if __name__ == "__main__":
    main()
