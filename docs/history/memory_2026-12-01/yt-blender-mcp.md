---
name: yt-blender-mcp
description: "2026-12-01 Blender MCP (ahujasid/blender-mcp) installed: add-on blender_mcp in Blender 5.3, server at user scope with DISABLE_TELEMETRY=true"
metadata:
  type: reference
---
Installed 2026-12-01 when the user asked about using Blender together with Roblox (no decision on a hybrid pipeline yet; I recommended a test of 2–4 Blender shots per video, see [[yt-stay-roblox-light-drama-camera]]).

- Add-on: `~/Desktop/youtube/studio/blender/mcp_addon/blender_mcp.py` (copy of upstream addon.py v2.0), enabled in Blender 5.3 user prefs as module `blender_mcp`. Listens on localhost:9876, auto-starts when Blender opens; add-on telemetry is off by default.
- Server: `claude mcp add -s user blender -e DISABLE_TELEMETRY=true -- uvx blender-mcp` (the server sends usage data unless this env var is set).
- Blender must be OPEN (GUI) for the tools to work; restart Claude Code to load them.
- Credits/time: for full renders prefer headless `blender -b -P script.py`; MCP for setup/looks only.
- **Tested end to end 2026-12-01:** tools mcp__blender__get_addon_status / get_scene_info / execute_blender_code / look all work (needs a fresh chat or /mcp reconnect to load). Eevee quick look ~1 s. Add-on is protocol 16 vs server 17 (warning only); update with `uvx mcp-for-blender install-addon` then restart Blender.
- **Roblox→Blender test shot 2026-12-01** (projects/most-coins/blender_test/): Studio File → "Export as glTF" (scriptable via System Events menu click; dialog buttons need mouse clicks; Skinning option exists) produced the WHOLE place (Explorer right-click 'Export Selection…' UNTESTED — may be selection-scoped) (280 MB, 38,730 nodes, 595 avatars), 3 meshes blocked by asset permissions, Studio crashed once on export. Blender GUI import of the full file hung/died; headless import 245 s, then prune by distance in a .blend (prune 0.5 s → 308 meshes). Lost on export: SurfaceGui text (signs blank), Roblox material textures (flat colours), metal/neon. Render: Eevee 1080x1920, 90 frames in 73 s headless. Total ~24 min wall incl. two failures. Untested next steps: Explorer 'Export Selection…', or move the shot's parts to an empty place. Verdict: shot not clearly better than Roblox; user to decide; recommended stay Roblox for Block 1.
