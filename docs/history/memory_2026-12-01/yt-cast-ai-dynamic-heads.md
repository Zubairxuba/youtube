---
name: yt-cast-ai-dynamic-heads
description: "superseded: classic avatars (WORKFLOW.md §4.3), history only"
metadata:
  node_type: memory
  type: project
  originSessionId: 39bb3b04-f5b8-4813-aa0b-86ed7c459063
  modified: 2026-11-23T23:21:26.879Z
---

> **2026-11-27:** superseded: classic avatars (WORKFLOW.md §4.3), history only. The current rules are only in `youtube/WORKFLOW.md`; do not apply the rules below.

**User decisions on 2026-11-24:**
- On the old cast: "the chest is too wide"; "zero dressing sense" in the boys' and men's outfits (flat classic Shirt/Pants).
- "We don't need CandleTown any more, we just need to show a story and the best casting animations."
- They asked for Roblox docs research to be gathered into the project.

**Done (not yet approved, nothing saved in any .rbxl):**
- **New stage:** `roblox/Stage_v1.rbxl` is a copy with the town moved to ServerStorage.OldTown. All scripts are kept.
  - Opening it from the shell needs `RobloxStudio -task EditFile -localPlaceFile <abs path>`; `open -a` failed.
- **Tested in Studio:**
  - layered 3D clothing plus slim scales;
  - Cartoony, Stylish and Rthro animation packs;
  - `generate_avatar` "Sam AI": about 6 min. MCP said timeout but the model still arrived. Pivot offset bug. FaceControls work.
- **Docs notes:** `ROBLOX_DOCS_NOTES.md` holds 3 research passes plus test results, including the do-first list.
- **cast_regulars.lua:** holds an unapproved flat-shirt edit. Rewrite it, don't run it.

**Built and tested later on 2026-11-24 (Stage_v1.rbxl SAVED):**
- **AI cast:** workspace.Cast holds Sam, Leo, Juno, Mom and PaleMan. The old cast is in ServerStorage.OldCast.
  - Prep with `roblox/src/cast_ai.lua`.
  - **Never rewrite rig attachments.** Odd poses come from `K.fidget`; use `K.noFidget`.
- **Kit additions:**
  - per-actor `Pack` attribute (K.PACKS);
  - acting clips at Action priority;
  - `K.talk(name, dur, clip)` real lip sync via `studio/lips.py` and `Lips.lua`;
  - stronger scared/worried FACS;
  - DirectorCam sets `cam.Focus`.
- **Generated animation:** `generate_animation` stumble = 72227659792559. It must be generated on the untouched rig.
- **Docs claim DISPROVED:** "OutdoorAmbient ignored with shadows off" is false in our place (A/B tested). Keep amb/out as they are.
- **Test clips:** `roblox/looktest/2026-11-24_ai_cast/` (acting_test_v3_9x16.mp4, the lineup, the reel, the idle check).
- **Fidget fix:** `K.place` skips `K.fidget` when the actor has a `Pack`. This is fixed in Kit and checked in Play.
- **Still pending the user's go:**
  - the `cast_regulars.lua` flat-shirt edit (unapproved);
  - WORKFLOW 3h still bans layered clothing;
  - IK untested;
  - Mom looks blocky;
  - Sam's jacket letter "A".

**Why:** the user judges characters by look and acting. Flat decal faces and stiff default animations were the gap.

**How to apply:**
- **Done and approved:** build the next video with this cast and kit, following WORKFLOW "AI CAST + ACTING KIT".
- **Before using Creator Store or AI assets in monetized videos:** the user must check Roblox's Terms of Use. The docs are silent on this.

Related: [[yt-stay-roblox-light-drama-camera]], [[yt-roblox-pipeline]], [[greenbrorants-reference]].

**APPROVED (user 2026-11-24): "use this as AI cast and the kit changes in the next video".**
- WORKFLOW.md has the new section "AI CAST + ACTING KIT", which overrides the old cast/face/clothes/backlot lines (now tagged SUPERSEDED).
- cast_regulars.lua is marked LEGACY.
- Mom was regenerated (v1 is in ServerStorage.AltCast).
- Sam keeps his face. His "S" is a welded `S_Patch` part with SurfaceGui text, because the AI can't draw letters (a 2nd Sam attempt is in AltCast).

- **2026-11-24 update:** user leans to DROP the AI cast after seeing [[butterbloxe-reference]] (all 3 references use classic blocky Roblox avatars). Roll Call (AI cast) had 4 views but was private/unlisted at first, so the cast is not proven to be the cause. Check before building the next video.

- **DECIDED 2026-11-24:** user said "switch to classic avatars from the next script". Next video uses classic blocky avatars (cast_regulars.lua + K.classicHead), no generate_avatar. WORKFLOW.md has a "CLASSIC AVATARS" section above the AI CAST one.

- **Sam look (user 2026-11-24, "teal hoodie is not good"):** yellow classic shirt with a smiley (catalog 5227483717) + orange aviator beanie; never teal. Shirt tip: LoadAsset the catalog id and copy the Shirt.ShirtTemplate.
