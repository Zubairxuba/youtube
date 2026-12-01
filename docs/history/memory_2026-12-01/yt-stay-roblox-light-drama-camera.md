---
name: yt-stay-roblox-light-drama-camera
description: "still true: stay on Roblox, no Blender; its light/camera ideas are superseded by WORKFLOW.md"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 39bb3b04-f5b8-4813-aa0b-86ed7c459063
  modified: 2026-11-23T14:21:16.513Z
---

> **2026-11-27:** still true: stay on Roblox, no Blender; its light/camera ideas are superseded by WORKFLOW.md. The current rules are only in `youtube/WORKFLOW.md`; do not apply the rules below.

User loves the Blender Short "Feet On The Ground" (youtube.com/shorts/mB6s0eHAiJU) and asked why Roblox videos look worse. After my diagnosis they said: **back to Blender is not an option; visuals are already improved; the only issues are light, good dramatic scenes, and camera/angles. No extra lights, just fix what failed and make one light plan cover the whole video.**

**Why:** Blender had hand-authored cameras, story-driven light, blurred backgrounds; Roblox had flat constant light, auto-camera with ~40% tight face shots, DepthOfField disabled.

**How to apply:** the mood track `K.look(name, seconds)` (calm/uneasy/scare/aftermath) and DOF on close/extreme/insert shots are built (IMPROVEMENTS.md log 2026-11-23 look test). Use `spec.blend` per line; add NO light objects. Motif props (string, flag, letter) must be big and plainly visible. Next in line: check DOF/moods in a Play dry run, then the Mailbox Flag script (premise 1, awaiting approval). See [[yt-camera-v2]], [[yt-roblox-pipeline]], [[yt-no-shadows-plain-ground]].

**Follow-up (user 2026-11-23, after The Mailbox Flag):** "the light is too bright and there are too much extra things" (shadows was only a reminder, already off: don't re-investigate). Fixed: moods ~28% darker (calm ~110), story-first `SET_KEEP` per video hides unneeded set pieces. Keep scenes sparse and mid-bright by default.
