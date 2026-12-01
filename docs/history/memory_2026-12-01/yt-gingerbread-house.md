---
name: yt-gingerbread-house
description: "The Gingerbread House (approved 2026-11-26): built, rehearsed and reviewed; waiting for the user's \"ready\" to film the take, then assemble and deliver"
metadata:
  node_type: memory
  type: project
  originSessionId: 8a1a3c9d-b46c-4973-b30b-8d861ccd8639
  modified: 2026-11-27T08:32:47.803Z
---

2026-11-26: "The Gingerbread House" approved and built in `youtube/projects/the-gingerbread-house/` (set `roblox/src/GB.lua`, place Stage_v1 saved, Parts/Gingerbread, Project attribute set). Rehearsals + targeted Opus visual review done; audio mixed (`final/full_audio.wav`), score and upload.txt written. Part.lua got small last edits after the final rehearsal (33.2 camera, mailbox burst).

**Why:** the take records the real screen ([[yt-carousel-built]]), so it waits for the user.

**How to apply:** when the user says ready: `roblox/bridge.py` running, Studio Play, `READY=yes ./auto_take.sh final/take.mp4 121 0`, copy qa/camlog.txt to camlog_take1.txt, `assemble.py video`, `assemble_music.sh`, qa_take + motion_qa, copy files like The Carousel's folder to `Finalized_videos/The Gingerbread House/`, benchmark.py, IMPROVEMENTS log (step 0 built = F1 talk gestures + drifting keyframes) + retention.csv row. Open: tick 6 and "Opus script review as a standing step" unconfirmed.

2026-11-27: rehearse again BEFORE asking for "ready": shared DirectorCam changed (face-room guard, [[yt-face-room]]); check close shots and that GB.lua crowd extras are in a no-collision group; after the take apply the WORKFLOW 3v checks (sync offset in its assemble.py is the old one, no burned-in captions).

2026-11-27 (I'm Fine build): shared `Director.server.lua` (sets `Staged` after setup) and `DirectorCam.client.lua` (stale-frame REPLAN, push-in no longer cancelled by the face guard) changed again: rehearse with these. Studio's Parts folder now holds ImFine only (older parts in ServerStorage.OldParts) and Project=im-fine.
