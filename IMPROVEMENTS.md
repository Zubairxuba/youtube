# Improvement loop (user 2026-11-23: improve the system after EVERY video)

Goal: **pass the Shorts feed's test batch**: stayed-to-watch 70%+ and views at 48 h above 3-5K (today 52-64% and 1.0-1.8K on 28 Shorts). The scoreboard is `channel/gate.py` (WORKFLOW §G). The full old backlog and the log up to 2026-12-01 are in `docs/history/IMPROVEMENTS_LOG.md`.

## The loop (part of every video)
1. **Before building:** `gate.py` names the block and arm; apply that arm and hold everything else.
2. **After delivery:** `benchmark.py` (a production check), the `retention.csv` row (with `build_min` and tool calls), one log line below, the git commit.
3. **At 48 h:** the user's Studio stayed % and views go into `retention.csv` (`gate.py` lists what is due).
4. **When a block closes:** the `gate.py` verdict; keep or drop; one line to the user; next block.

## System upgrade v4 (plan approved 2026-12-01, `~/.claude/plans/iterative-frolicking-dusk-*.md`)
| Phase | What | Status |
|---|---|---|
| 0 | Local git, whitelist `.gitignore`, a commit per video | DONE 2026-12-01 |
| 1 | `channel/gate.py` + new CSV columns; the user's Studio backfill | gate DONE; backfill waiting on the user's paste |
| 2 | A/B blocks, agenda B1-B4, freeze and pivot rules (WORKFLOW §G) | DONE 2026-12-01 |
| 6 | Lean docs: WORKFLOW v4, `roblox/KIT.md`, this file, memory down to 3 entries | DONE 2026-12-01 |
| 3C | Camera v4: compare with the references (`reference/camera_grammar.md`), moves by beat type, checked hand keys, a clearance check, the face guard, `cam_gate.py` | step 1 DONE; code for steps 2-5 written 2026-12-01, **not yet run in Studio**; step 6 (Most Coins rehearsal check) open |
| 3 | Fewer fix loops: `PartKit.lua` + `part.json` + `part_lint.py`, `roblox/SETS.md`, the shared `studio/pipeline/` + `run.py`, `score.py` from `events.json` | after 3C |
| 4 | `first2s.py`, the automated opening gate | after 3 |
| 5 | `run.py take --batch` (rules already in WORKFLOW §7) | after 4 |

## Open gaps (top 5; the rest are in the history log)
| # | Gap | Now | Target | Next step |
|---|-----|-----|--------|-----------|
| CAM | Off-centre and cut-off subjects, blocked camera or camera inside walls, static shots, faces too small (user 2026-12-01) | frozen 37%, motion 3.0 (Most Coins); hand keys unchecked | as the references (camera_grammar.md) | Phase 3C |
| LOOP | 350-960 tool calls in the big sessions, mostly rehearse, inspect and patch | Most Coins 246 calls / 142 active min (`channel/session_cost.py`; +132 in a parallel session) | ≤123 calls | Phase 3 |
| CHAR | Faces show too little: few face-filling reactions, no bold signature looks | react close-ups rare | a new face almost every shot | Block B4 |
| ANIM | Body motion still short of the references (seated and talk scenes freeze) | motion 1-3 | 4.6+ | rides on CAM moves + caused actions (§4.4) |
| HOOK | ~44% swipe away in the first seconds | stayed ~56% | 70% | Block B2 |

## Log (newest first, one entry per video or change)
- 2026-12-01 **Camera v4, offline part** (`reference/camera_grammar.md`): the biggest gap is a still picture (frozen 27-76% vs 0-4%) and a still camera (measured push-ins 4-11% of our shots = noise, vs 59-91% in GreenBroRants and Gneef; the by-eye labels had said the opposite and were corrected). Code: every shot pushes at constant speed, head limit 40% / react 52-60%, close cap 35%, hand keys naming a subject are checked, camera-in-wall test, walk-end check, `cam_gate.py` (Most Coins baseline: 101 of 101 beats fail: 60 static, 41 unchecked, 6 cut off).
- 2026-12-01 **System upgrade v4** (user: "upgrade to 10/10"): phases 0, 1 (gate), 2 and 6 done. Rated 5.5/10 before: strong tooling, but the rules changed 3 times in 2 days, the metric was a late proxy, and each video took ~3 h with 4 human stops.
