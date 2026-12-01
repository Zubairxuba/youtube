---
name: yt-face-room
description: "User 2026-11-27: camera was too close to faces in The Carousel; close-ups must be chest-up with the whole hat in frame"
metadata:
  node_type: memory
  type: feedback
  originSessionId: e8ac0fd4-99fe-48cc-810e-05dfe1b72c92
  modified: 2026-11-29T18:08:04.604Z
---

User, on a The Carousel close-up (2026-11-27): "camera is too close to face, we have to fix this in the next video". This overrides the older GreenBroRants "face-filling" close-up rules.

**Why:** the head filled about 45% of the frame height; it reads as cramped on a phone.

**Exception (user 2026-11-29):** reaction close-ups ARE allowed on the scare and the twist (about 1 shot in 5 at most, face up to about half the frame), after comparing with GreenBroRants. Every other shot keeps the rule below. Backlog CHAR in IMPROVEMENTS.md; WORKFLOW.md §5.5.

**How to apply:** close-ups are chest-up (head at most 28% of frame height). Guard `MAX_HEAD` in `youtube/roblox/src/DirectorCam.client.lua`; rule "FACE ROOM" in WORKFLOW.md. Check close shots in the next rehearsal. See [[yt-carousel-built]].

Also 2026-11-27: a face went blank ~1 s after a face change (Mom, line 6). Fix: 3D face rack (DirectorCam `placeRack`), outside the 9:16 strip. Verify on the next take.

2026-11-27 (The Calendar): the guard ignored hats (close-ups still 40-45%). Fixed in DirectorCam: head span incl. hat/hair, camera dollies back. Re-check Gingerbread's close shots before its take.
