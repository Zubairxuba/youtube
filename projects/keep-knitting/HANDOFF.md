# Keep Knitting 🧶: hand-off (2026-12-10)
- Script APPROVED by the user 2026-12-10 (script.txt, 15 lines). Title in title.txt.
- Block B4 arm A (held voice), B3-style story. Build order 3 of 3; slot per gate.py.
- NEXT (fresh chat): gate.py, PLAN.md from studio/templates, one Opus plan review, build per WORKFLOW 4-6. Camera v5, hero Sam. Cost rules: see keep-pulling/HANDOFF.md (max 2 advisor rounds).
- Filmability note: scarf runs down the street at Sam's height, not town-scale; cat framed from Sam's shot.

## 2026-12-10 STYLE CHANGE (user, after Keep Shoveling 4/10): camera v6
- Characters travel (walk, carry, work across the room or street, enter and exit); no standing in front of the lens acting.
- Every shot has a motivated camera move (pan, truck, dolly, tilt); the hero stays readable near centre; no aerials or cameras inside props.
- Build a 10-15 s style sample first and get the user's rating before the full build. Expect motion_qa >= 3.5.

## 2026-12-11 DELIVERED (take 1) -> Finalized_videos/Keep Knitting 🧶/
- Post slot 3 (21:00 PKT), B4 arm A. 48 h after posting: Studio "Stayed to watch" % and views into channel/retention.csv.
- Checks: 0 contacts (bodies, props, set), sync median -0.013 s, motion 7.96 / frozen 0%, brightness 90, -14 LUFS both.
- Reusable for the next v6 video: SHM contactStep + story.setCheck/setOK/contactOK, Part.lua smoothFill (walk keys), 9:16 aim rule, capture in two halves with `go <s>`.
- Known weak spots: cat is a rigid sitting mesh (glides on 15.2), six people for "three hundred", busy closing shot.
