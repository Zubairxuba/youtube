# Blender video workflow (live Blender through MCP)

Separate from the Roblox system. Same channel (**Loophole, @Loophole**; was @CandleAnimations), same Short rules (9:16, under 2:00, no captions, twist ending, circular callback, GreenBroRants-style rapid cuts). Different engine: **Blender 5.3 driven live by Claude via the Blender MCP**.

## 0. Setup (once)  -> `./setup.sh` checks everything, `./setup.sh install` adds the addon
1. `blender/.mcp.json` registers the server: `uvx --python 3.11 mcp-for-blender`, **telemetry off** (`DISABLE_TELEMETRY=true`), port 9876. Start Claude from this folder (`cd blender && claude`) so it loads this config; approve the `blender` server when asked.
2. Install the addon: `! ./setup.sh install` (copies `blender_mcp.py` into Blender's addons folder, keeps a .bak). In Blender: Edit > Preferences > Add-ons > enable **MCP for Blender**.
3. Each session: open Blender, press `N` in the 3D view, tab **MCP for Blender**, click **Connect/Start MCP Server**. Run `./setup.sh` to confirm "listening on :9876".
4. In the sidebar tick **Poly Haven** (CC0, no key). Leave Sketchfab / Poly Pizza (CC-BY, needs credit) / AI generators off unless the story needs them; any non-CC0 asset goes in `upload.txt` credits.
5. **Always save the .blend before running code** (`execute_blender_code` runs arbitrary Python). Keep each video in `projects/<slug>/<slug>.blend`; save a `_v1`, `_v2` copy before big changes.

## 1. Script (the only approval)
Same as the Roblox flow: 3 one-line premises, then one full script (about 38-42 lines, under 2:00) + cast list (name, role, hair, outfit, skin, voice). Hook rule: line 1 = rule + danger; beat 1.1 = the scariest image. Check `Finalized_videos/` and `../Finalized_videos/` so premises don't repeat. After "approved": build everything without further stops.

## 2. Voice + timeline (reuse, don't rewrite)
Copy what you need from `../projects/the-spare-key/` (script.txt layout, timeline.py, assemble.py, score.py) and the voice tool `../studio/voice.py` into `projects/<slug>/`; run them from there. Output: narration.mp3, timings.json, events.json (sound cues), shots list with times. Proportional per-line word times (Whisper drifts).

## 3. Build in Blender via MCP (the loop)
Work in small steps; after each, **look** before moving on.
1. **Scene:** `execute_blender_code` creates blocky sets/characters. The old engine in `../skill-repo/skills/blocky-horror-shorts/engine/` (`common.py` boxes/materials/lights, `characters.py` rigs/faces/walks, `look.py` sky/DOF/post, `camcheck.py`) is the starting library: paste/adapt it into the .blend as a text block or import it from `projects/<slug>/engine/` (a copy).
2. **Assets:** `search_assets` / `import_asset` (Poly Haven HDRIs/textures/models first). Check `polyhaven_licence` custom prop = CC0.
3. **Characters:** blocky cast with decal faces; every line gets an action + face matching the words (see ../WORKFLOW.md §MUST-HAVES for the *intent*: moving shots, readable faces, daylight) but implemented here in Blender.
4. **Cameras:** one camera, keyframed per shot to match the shot list (cut = new keyframes with CONSTANT interpolation, or marker-bound cameras). Vertical 1080x1920. Tight faces for dialogue; move in nearly every shot.
5. **Check with `look`:** `angles` for staging, `camera` for each shot's first/last frame, `frames` for an animation strip. Fix framing, floating feet, faces outside the 9:16 safe area, dark frames.
6. Save, then next scene.

## 4. Render
- Preview: Eevee, low samples, `look frames`. Final: Eevee Next at 1080x1920 (or Cycles only if a shot needs it), PNG sequence or ffmpeg-H.264 straight from Blender. Render in the background so the UI stays free: `blender -b <file>.blend -a` (after the final save).
- The Mac must be idle for long renders.

## 5. Mix + deliver
Assemble with ffmpeg (narration + SFX from events.json + optional score, sidechain, loudnorm -14 LUFS), as `assemble.py` in the Spare Key project does. QA: a frame contact sheet (`../studio/templates/strip_sheet.sh`), brightness, sync, length < 2:00.
Deliver to `blender/Finalized_videos/<Title>/`: `full_video_with_music.mp4`, `full_video.mp4`, `background_music.mp3`, `upload.txt` (titles/descriptions in the PotAnimations + GreenBroRants styles, Gaming category / game title Roblox, plus asset credits). Never upload.

## 6. After each video
Add what you learned to the "Lessons" list below and tell the user what to improve next.

## Lessons (fill in as videos are built)
- (none yet)
