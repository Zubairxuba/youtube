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
| 3C | Camera v4: compare with the references (`reference/camera_grammar.md`), moves by beat type, checked hand keys, a clearance check, the face guard, `cam_gate.py` | steps 1-6 run 2026-12-02; **HOLD lifted** (user, option A): proof = first B1 video's rehearsal (head >= 30% on >= 20% of beats, no cut-off, empty or face-covered beat); gaps 2, 4 partly closed and 3 open on Most Coins |
| 3 | Fewer fix loops: `PartKit.lua` + `part.json` + `part_lint.py`, `roblox/SETS.md`, the shared `studio/pipeline/` + `run.py`, `score.py` from `events.json` | after 3C |
| 4 | `first2s.py`, the automated opening gate | after 3 |
| 5 | `run.py take --batch` (rules already in WORKFLOW §7) | after 4 |

## Open gaps (top 5; the rest are in the history log)
| # | Gap | Now | Target | Next step |
|---|-----|-----|--------|-----------|
| CAM | Off-centre and cut-off subjects, blocked camera or camera inside walls, static shots, faces too small (user 2026-12-01) | frozen 37%, motion 3.0 (Most Coins); hand keys unchecked | as the references (camera_grammar.md) | Phase 3C |
| LOOP | 350-960 tool calls in the big sessions, mostly rehearse, inspect and patch | Most Coins 246 calls / 142 active min (`channel/session_cost.py`; +132 in a parallel session) | ≤123 calls | Phase 3 |
| CHAR | Faces show too little: few face-filling reactions, no bold signature looks | react close-ups rare | a new face almost every shot | B4 folded into B1 (user 2026-12-02); plan `roblox/CHAR_PLAN.md`, prototype BoldFace + head scale in `reference/char_upgrade/` |
| ANIM | Body motion still short of the references (seated and talk scenes freeze) | motion 1-3 | 4.6+ | rides on CAM moves + caused actions (§4.4) |
| HOOK | ~44% swipe away in the first seconds | stayed ~56% | 70% | Block B2 |

## Log (newest first, one entry per video or change)
- 2026-12-02 **Bold faces wired** (`434bfdd`): `K.face` calls `K.boldFace` first (`K.BOLD = false` restores decals); Studio sources match the repo. Edit-mode lab, lit: Sam scared, Juno scared, Leo angry all read, HeadScale 1.35 applied (`reference/char_upgrade/7_bold_wired_sam_juno_leo.jpg`); Juno's first 'sideways' look was only the dark night light. Juno still reads at about 180 px tall. **Head scale now limited** (user 2026-12-02): `Director` calls `K.setHeads` with every actor named in a beat (`actor`/`actors`); the rest get `K.smallHead` (HeadScale 1, decal face; `K.boldFace` skips them). Edit test: 2 of 107 big, extra OK1 normal, repeat call does not shrink twice; Play not yet run. Not done: Play-mode render timing and shadows, face lint, bold outfits, `K.LOOKS` tuning, a take with real lip-sync.
- 2026-12-02 **Character upgrade started** (user: all three parts, inside B1): prototype in Studio (lab removed, not saved): bigger heads (HeadScale 1.35) and procedural bold faces (`roblox/src/BoldFace.lua`) read far better than today's thin decals; not yet wired into K.face or the cast. Plan, findings and tests: `roblox/CHAR_PLAN.md`.
- 2026-12-02 **Camera v4 measured and reviewed** (Most Coins; full log `qa/camlog_v4_full.txt`, a second full pass gave the same gate result 45/101): 30 s `video_capture` + `zoom_rate.py`: push-in >=2%/s on 75% of shots, any move 90%, median +5.0%/s (old camera 4-11% / 17-22% / 0; gbr 59-70%, gneef 91%). `benchmark.py --ref` on the capture: 1.36 s/shot, frozen 20.7% (old 36.5%, refs 0-4%), motion 3.54 (old 3.03, refs 5.8-6.2); a rehearsal capture, so a report only. Opus side-by-side on the 101 stills: gap 2 (readable faces) PARTLY (about 20% broken vs 52% before, refs 12%), gap 3 (tiny crowd wides) OPEN (about 14 of 101), gap 4 (close-ups) PARTLY (HEAD>=30 on about 9%, 6% clean, target 20%); clock-tower insert repeats 7 times. Gaps 1 and 5 are measured above, not from stills. Next-video rules from the review (already in BRIEF: 1 close-up in 5): a HEAD target per shot in PLAN.md, at most 1 crowd wide per act with a named front face, at most 1 insert in 10 and none repeated, tags and props never over a face. Not done: lifting the HOLD (user decision). Note: a short rehearsal pass overwrites `qa/camlog.txt`; copy it first.
- 2026-12-02 **Camera v4 run in Studio** (Most Coins, one rehearsal + 101 stills; pushed Kit/Framer/DirectorCam, place backed up as `Stage_v1_before_camv4_20261202.rbxl`): `cam_gate.py` 101 failing (60 static, 41 unchecked, 6 cut-off, 2 same-angle, 2 off-centre) -> 45 failing (41 unchecked, 4 cut-off). All 60 planned shots now push in (static 0, blocked 0, `[KEYFAIL]` 0, same-angle 0, off-centre 0), `safe916` 56 of 60 (target 100%). The 41 unchecked are old hand keys with no `actor =`/`focus =` in `MostCoins` Part data (new Parts must name them). The 4 cut-offs (8.3, 19.2, 28.2, 38.2) on the 9:16 crop: faces inside, edges clip a foreground body or a hat; gate is strict on face-filling reacts. Still open: close-ups 4% of shots vs 20%+ in the references, first-2-s check, Opus side-by-side, motion measure.
- 2026-12-01 **Camera v4, offline part** (`reference/camera_grammar.md`): the biggest gap is a still picture (frozen 27-76% vs 0-4%) and a still camera (measured push-ins 4-11% of our shots = noise, vs 59-91% in GreenBroRants and Gneef; the by-eye labels had said the opposite and were corrected). Code: every shot pushes at constant speed, head limit 40% / react 52-60%, close cap 35%, hand keys naming a subject are checked, camera-in-wall test, walk-end check, `cam_gate.py` (Most Coins baseline: 101 of 101 beats fail: 60 static, 41 unchecked, 6 cut off).
- 2026-12-01 **System upgrade v4** (user: "upgrade to 10/10"): phases 0, 1 (gate), 2 and 6 done. Rated 5.5/10 before: strong tooling, but the rules changed 3 times in 2 days, the metric was a late proxy, and each video took ~3 h with 4 human stops.
- 2026-12-02 **Skin tones lightened** (user: too brown): Leo (92,60,42)->(140,98,72), Mom (160,110,80)->(190,140,106), Dad (141,95,69)->(176,126,95), all 16 skin parts each in `workspace.Cast`; Sam, Juno, Hale, Ava unchanged. Saved in `roblox/Stage_v1.rbxl` (backup `Stage_v1_before_skin_20261202.rbxl`). **Moodier looks** (user: videos too light and bright): WORKFLOW §4.5 brightness lowered to day 60-80, night 35-60, first-2-s luma floor 85->70; new darker `K.LOOKS` presets still to tune on stills before the B1 builds. Outfits: bold per-story hero/best-friend outfits still to build (CHAR_PLAN §D).
