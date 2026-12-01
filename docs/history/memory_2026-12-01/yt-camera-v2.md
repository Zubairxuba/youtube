---
name: yt-camera-v2
description: "superseded by WORKFLOW.md §5 (steady camera), history only"
metadata:
  node_type: memory
  type: project
  originSessionId: 2ca1de48-82ef-4e76-8a5d-e3581106a03e
  modified: 2026-11-21T13:36:18.015Z
---

> **2026-11-27:** superseded by WORKFLOW.md §5 (steady camera), history only. The current rules are only in `youtube/WORKFLOW.md`; do not apply the rules below.

Camera v2 is the default (user OK 2026-11-21: "fix the staging first then make it default"). Rules: ~/Desktop/youtube/WORKFLOW.md §3c (the user calls the camera section "section 5"). Code: roblox/src/Framer.lua + DirectorCam.client.lua; QA studio/templates/qa_take.py on projects/<p>/qa/camlog.txt (auto-written via bridge); dry-run sheets sheet_sme.py with seg.mp4@From lists.

Never Wave Back passed: 121 shots, 0 fails, after staging fixes. Lessons:
- Most fails were STAGING, not camera maths: kit spacing pushed an actor over a fence onto a tree, actors under a porch, a lamp/pole 1.5 studs from an actor, tree canopy hulls hang low (z range of the mesh bbox).
- K.place now disables FallingDown/Ragdoll: offstage actors sat in FallingDown and toppled when placed.
- A numeric `angle =` in a beat is kept exactly (scenes use it to dodge poles).
- MCP video_capture crops ~10% off the top; dry runs only.

Finders Keepers (2026-11-22, 2:44, delivered): new school yard set (Holloway Elementary, x 176..248 z −45..115, the green Lost & Found trunk at (181.2, 15)); Framer fixes for insert tilt/label face and re-plan on turn; lessons in WORKFLOW.md §3f. Real take 1 valid, QA 3 cosmetic fails on line 15.

**Why:** the user wanted wider, unblocked, varied framing.
**How to apply:** fix QA fails in the Part files first. Related: [[yt-roblox-pipeline]], [[yt-story-style]].
