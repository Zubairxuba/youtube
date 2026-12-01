---
name: yt-roblox-pipeline
description: "2026-11-20 user approved switching video production from Blender renders to Roblox Studio (like both reference channels) driven via Roblox's built-in Studio MCP; characters/visuals must match GreenBroRants/PotAnimations detail"
metadata:
  type: project
---
Both reference channels are **Roblox animations**. Their own About text says: Roblox Studio + Blender + CapCut (GreenBroRants), "me and my team" (PotAnimations).

On 2026-11-20 the user approved the new approach, to cut ~2-3 h/video. They also want much better characters (varied Roblox avatars: hair, outfits) and visual detail like the reference channels.

**Plan:**
- Roblox Studio (free) has a built-in MCP. Connect it via Assistant > … > Manage MCP Servers > "Enable Studio as MCP server" + Quick connect Claude Code. CLI binary: /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP.
- Tools: execute_luau, search_asset/insert_asset (Creator Store), generate_avatar, generate_animation, start_stop_play, screen_capture, save_place.
- Cutscenes are Luau, keyed to events.json. Record the Studio viewport live with ffmpeg (needs macOS Screen Recording permission). Keep the existing voice/SFX/audio mix + post grade.
- Step 1: a 10 s pilot (street at night, 2 avatars, one camera move) before converting the workflow.

**Pilot DONE 2026-11-20:** roblox/pilot/pilot.mp4 (11.8 s, 1080x1920, 30 fps). It took about 1 h including setup and learning.

Recipe that works:
- **MCP setup:** Roblox_Studio is added at user scope (`claude mcp add -s user`).
- **Free models:** insert_asset, then destroy every LuaSourceContainer (16 hidden scripts were found).
- **Avatars:** `Players:CreateHumanoidModelFromDescription` works in Edit. Put the hair inside `SetAccessories(..., true)`, or it gets dropped. Use Roblox-made catalog items; look up IDs via `catalog.roblox.com/v1/search/items/details` and verify them with `MarketplaceService:GetProductInfo`.
- **No player:** `Players.CharacterAutoLoads=false` and `workspace.StreamingEnabled=false`. Otherwise the client sees only sky.
- **Scripts:** created with multi_edit (Script in ServerScriptService + LocalScript camera in StarterPlayerScripts). Everything is keyed to the workspace attribute `Go` (server time). The LocalScript hides CoreGui, the topbar, chat and `MouseIconEnabled`.
- **Animations:** R15 ids idle 507766388, walk 507777826, wave 507770239.
- **Recording:** the built-in video_capture is only 15 fps 1568x960, so don't use it. Use: `open -a RobloxStudio`, then `ffmpeg -f avfoundation -pixel_format nv12 -framerate 30 -capture_cursor 0 -i "1:none" -vf crop=1080:1920:1604:397`. That crop is for the current Studio window layout, so recheck it if the layout changes.
- **Sync:** find the scene start from a light-flicker luma drop, then mix the SFX.
- Warp has Screen Recording permission.

**Open questions:**
- vertical 1080x1920 capture
- recording quality
- Roblox monetization/video terms (check before the first upload)

The Blender pipeline stays as a fallback. Workflow rules in [[yt-story-style]] still apply: script-only approval, ≤90 s, Finalized_videos.

**2026-11-21 camera/light upgrade (user: "frame not aligned with the characters, camera too close"):**
- **roblox/src/Framer.lua:** size-based framing (close = head to waist), head on the upper third, centred in the 9:16 strip.
  - The angle is fixed per cut, with occlusion swing-around; smooth follow; at least 2.2 studs from any face.
  - [CAMQA] per-beat log.
- **K.look presets** (day/golden/sunset/dusk/night): default bright.
- **QA gate:** studio/templates/qa_take.py (framing + brightness ≥ 92 avg, ≤ 10% dark).
- **Never author people shots with hand keyframes.**
- **2026-11-21 lesson:** an expired Studio login means HTTP 403 on everything fetched at play time. Avatars render INVISIBLE in Play (Edit looks fine), animations and the catalogue fail.
  - Pre-flight with GetProductInfo before each take.
  - Fix = the user saves the place, logs out/in of Studio, reopens it.
  - Also: K.offstage parked actors off the baseplate, so they fell and lost their root parts. Fixed (grid inside the baseplate).
- **Framing preference (user, 2026-11-21, asked twice: "zoom out, wider view, 9:16 should be perfect"):** in the 9:16 strip the WIDTH is the tight side.
  - Framer SPAN: extreme 1.0, close 1.38 (head to knees), medium 1.75 (full body), full 2.25, wide 4.4.
  - Walkers and 3+ people are auto-widened to at least "full". Face ≤ ~16% of the frame height (QA flags > 0.17; extreme > 0.24).
  - Occlusion uses a 4x3 ray grid. A frontal angle with only the legs behind a low fence beats a profile swing.
- **Never Wave Back final** = take 5 (blink-fixed, 28 cuts). Brightness 102, 3% dark.
- **2026-11-21:** every delivery now has BOTH 9:16 and 16:9 (one full-viewport take; assemble.py CROPS). The mouse pointer is parked by studio/bin/parkmouse before recording (a cursor appeared in a video).
