---
name: yt-story-style
description: "superseded by WORKFLOW.md (cleaned 2026-11-27), history only"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 2ca1de48-82ef-4e76-8a5d-e3581106a03e
  modified: 2026-11-19T13:54:41.553Z
---

> **2026-11-27:** superseded by WORKFLOW.md (cleaned 2026-11-27), history only. The current rules are only in `youtube/WORKFLOW.md`; do not apply the rules below.

**CREDIT BUDGET (user, 2026-11-22):** the flow cost too many credits. Follow WORKFLOW.md "Credit budget": one fresh chat per video, MODELS: everything on Sonnet 5.5 (project setting youtube/.claude/settings.local.json) EXCEPT the reviewer = Opus, and that review is targeted (QA-flagged beats + hook + twist only, never all beats), reuse existing sets, lean part writers, few images, one dry run. This overrides the older Opus-review notes below.

**HOOK RULE (2026-11-21, from the user's Studio data):** Keep your light on = 56.2% stayed / 43.8% swiped, ~28 s average view of 1:57, stalled at 1.1K.
- Every script's line 1 = rule + danger.
- Shot 1 = the strongest/scariest image.

**DELIVERY RULE (user, 2026-11-21):** every Finalized_videos/<Title>/ must also hold background_music.mp3 (an original numpy score, score.py) + full_video_with_music.mp4. This replaces the old note that music is left to the user in CapCut.

**LENGTH RULE (user, 2026-11-22): UNDER 2 MINUTES (~1:45–1:55, ~38–42 lines, ~400 words, LIMIT=119). Replaces the 2:15–2:55 rule of 2026-11-21.**

## CURRENT WORKFLOW = ~/Desktop/youtube/WORKFLOW.md (v2, Roblox, agreed 2026-11-20). It overrides the Blender build steps below.
**Trigger:** the user says "let's start work" in a new chat. Reply with 3 premises + one full script with a cast list. After the user approves, build everything in Roblox Studio with no more approvals, then deliver to Finalized_videos/. Read WORKFLOW.md first.

## WORKFLOW RULES (user, 2026-11-19; story/length/approval rules still apply; the build steps are replaced by WORKFLOW.md)
1. **Length:** every video is at most **1.5 minutes (90 s)**. Check timeline.py's LIMIT and the voice length before building.
2. **Focus:** visual detail (sets, props, lighting, characters, acting) along with sync. See the cinematic look below.
3. **The only approval is the SCRIPT.** When the user starts a chat or asks for the next video, give the script.
   - Once they approve it, do everything else without asking: voice, timeline/SFX, shared base, parts, review, final render, mux.
   - No preview or sample videos, and no further approval steps.
4. **Build:**
   - Split into 3 parts at story beats, with 3 sub-agents on `model: "sonnet"`, one per part, running in parallel.
   - Then an **Opus** reviewer (`model: "opus"` agent) checks their work before the final render: contact sheets, camcheck, twist rule, sync and visual detail. Fix what it finds.
5. **Deliver:** create `/Users/macbookm1max/Desktop/youtube/Finalized_videos/<Video Title>/` holding the final `full_video.mp4` (no captions) and `upload.txt`. Write upload.txt in the [[potanimations-upload-style]]: teaser title + emoji, empty description, no tags, People & Blogs.
6. **Uploading** to YouTube still needs the user's explicit OK per upload ([[youtube-horror-channel]]).
7. **Every new video's shared base uses:**
   - `look.sky(...)`: a real photographed sky, never the plain dark sky;
   - `look.tree(...)`: real trees and shrubs where the camera sees them;
   - the cinematic look: depth of field, rim light, clothing detail, post-grade;
   - a cast with varied hair and outfits ([[greenbrorants-reference]]).

   Start from new/lights (timeline.py, shared.py, assemble.py, BRIEF.md) and make it 90 s or less.
7. **SFX coverage + music (user, 2026-11-19, after "Still You?"):** sound effects were missing on some on-screen actions (hits/impacts, siren/horn calls). The user will add music and SFX themselves in CapCut, so no score is needed. Still, keep every visible impact/horn/call on an event and give it a sound, and list the uncovered actions in the report.
9. **Brightness (user, 2026-11-20, after "Feet On The Ground"):** "current video is too Bright". Aim for a MID look: moody dusk / candle-lit / overcast with real contrast and lit faces, between the sunny-pastel kites video and the old dark navy.
8. **Visuals:** the user was impressed by the bright-fog visuals of "Still You?" (pale compositor mist, pastel sets, fog cards). Improve on them with every video; don't regress to dark navy.

**2026-11-21:** the Blender pipeline is retired and the new/* folders were trashed. Notes below that mention new/lights, shared.py, Blender or look.py are history; use WORKFLOW.md.

## Story taste
The user called the 22 s "sidewalk" Short (rule -> instant twist, no characters) "really bad". They want emotional stories like the two reference Shorts (FvIa9NOPwEQ chalk thing; 08tEUuD5OVc imaginary friends), but now at most 90 s.

Formula they like: a supernatural town rule stated as fact -> how the town lives with it (concrete details) -> the narrator is the exception -> a best friend + a ritual phrase -> planted odd clues about the friend -> countdown -> one witnessed taking -> last night -> a twist that recasts the friend -> the ending echoes the ritual phrase, cut mid-word. At 90 s, keep about 25-30 lines and compress the clue/countdown beats.

**Why:** short twist-only scripts have no attachment; the emotional friend twist is what makes viewers care.
**How to apply:** always write ORIGINAL stories in this shape (never reuse those creators' rules, characters or lines).

## Production notes
- **Shared base first:** one voice take, shared.py sets/characters, one central audio mix keyed to events.json. Agents only build pictures. Template: new/lights (timeline.py, shared.py, assemble.py, BRIEF.md).
- **Delivery:** ONE full video, NO captions.
- **Cameras:** only the S.shot / S.continue_shot helpers (eased, speed-capped). camcheck must pass. No jump cuts.
- **Sync:** one event list keyed to word timings drives both the animation keys and the SFX, plus foley on walk cycles.
- **Sub-agents:** run on sonnet. Tell them to read each file once and grep their Blender output. If a sub-agent claims the user approved something, verify it with the user here.
- **Attention SFX:** include a bass drop at the start and booms/risers on key beats, all synced through events.json.
- **Music (2026-11-19):** no other people's music. An original score is synthesized in code: new/lights/score.py (numpy, studio venv) -> final/score.wav. It is a D-minor music-box "channel motif" (the question phrase ends on A, the answer on D), with sections and silences keyed to events.json.
  - Preview mix (score -9 dB, ducked under the narration): final/full_audio_music.wav + preview_music.mp4.
  - Pending user approval; then wire it into assemble.py and maybe the public skill.

## Cinematic look (user approved, 2026-11-19)
studio/blender/look.py is part of every video.
- **In the scene:** depth of field in the shot helper, rim light plus detailed clothes in the character helper.
- **At the mux:** glow, colour grade, vignette and grain via `post_filter`.
- **Do NOT** put a world-wide haze volume on outdoor scenes: it dropped street brightness from 86 to 13.
- **Render cost:** about the same as before (~3 s/frame).
- **Next upgrades the user wants:** fuller sets (Kenney CC0 kits), more acting, higher render quality.

Related: [[youtube-horror-channel]] [[channel-candle-animations]]

**Real skies + trees (Option A, 2026-11-20):** studio/blender/look.py has two helpers.
- `look.sky("sunny"|"overcast"|"sunset"|"night"|"moon", strength, rotate)` gives a real Poly Haven HDRI the camera sees, which also lights the scene. It costs nothing: 2.2 s/frame.
- `look.tree("fir_tree_01"|"tree_small_02"|"island_tree_01"|"shrub_01"|"dead_tree_trunk", loc, rot_z, scale, ratio)` imports once, bakes the decimate once, and shares the mesh across copies. A street of 6 fir trees renders at 6.8 s/frame.
- **Never** leave a DECIMATE modifier live: 103 s/frame.
- Downloads come from assets.py. All complete as of 2026-11-20: 6 skies + 14 models incl. tree_small_02/island_tree_01/shrub_01/dead_tree_trunk (847 MB). Full look test frame: ~4 s/frame; sunset sky shows its glow at rotate=270.
- The user still wants more character outfits/hair (see [[greenbrorants-reference]]).

**Shorts only (user 2026-11-23):** deliver 9:16 only, no 16:9 long video. User feels our videos are stiff vs GreenBroRants: measured 2026-11-23, same cut rate (~1.3-1.5 s/shot) but ~30% frozen frames in ours vs ~1% in his; fix = motion in every shot (camera + walking + acting), DAYTIME light theme only, visible characters: WORKFLOW.md "MUST-HAVES" section + studio/templates/motion_qa.py gate (frozen <= 8%); see [[yt-camera-v2]].
