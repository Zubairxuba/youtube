---
name: yt-locker-thirteen-built
description: Locker Thirteen delivered 2026-11-24 (1:55); LK.lua hall/stairs sets; K.place pivot + solid floor fixes; sun hidden not roofed; Roll Call retake pending
metadata:
  type: project
---

Locker Thirteen delivered to `Finalized_videos/Locker Thirteen/` on 2026-11-24 (1:55, 40 lines, 6 takes). User's rule: **reuse existing (kit, RC set, project templates) instead of building from scratch**.

**Why:** user feedback after take 3 — sun visible inside the corridor, characters drop at every cut, feet inside the ground. Causes: `K.place` moved the model pivot (AI-cast pivot is ~2.4 below the root) and room Floors had CanCollide=false. Both fixed in Kit/RC/LK; the sun is hidden with `sunOff()` (a ceiling blocked the camera).

**How to apply:** new sets must have collidable floors/steps; never roof a set (blocks camera); keep actors facing the open space, not the wall; Roll Call (delivered earlier) still has the standing-actor bugs — offer a retake. Mac locks during long builds: check a frame of each take; never stop Play in the same call as a take. See [[yt-ai-cast-dynamic-heads]] / [[yt-cast-ai-dynamic-heads]] for the cast.

**Update 2026-11-24:** both Roll Call v2 and Locker Thirteen v2 retaken: tall walls (34) + high query-invisible Ceiling hide the sky (a low ceiling blocks the camera); qa_take.py now fails blank frames (camera inside a locker/wall). Roll Call retake done.
