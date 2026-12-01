# Blender workflow folder

Everything for the Blender-based videos lives here. The Roblox system (`../roblox`, `../WORKFLOW.md`, `../IMPROVEMENTS.md`, `../CLAUDE.md`) is untouched.

| File | What |
|---|---|
| `.mcp.json` | MCP server config (project scope, telemetry off) |
| `setup.sh` | health check; `./setup.sh install` installs the addon |
| `CLAUDE.md` | rules Claude loads when started in this folder |
| `WORKFLOW.md` | the build process |
| `projects/<slug>/` | one folder per video (.blend, script, audio, renders) |
| `Finalized_videos/<Title>/` | deliverables |

**Start:** `cd ~/Desktop/youtube/blender && claude`, open Blender, start the MCP server in the N panel, then say "start blender work".
Source: https://github.com/ahujasid/mcp-for-blender (formerly blender-mcp).
