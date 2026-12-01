#!/bin/bash
# One-time / re-runnable setup + health check for the Blender MCP system.
# Usage: ./setup.sh            -> check only (changes nothing)
#        ./setup.sh install    -> also install the Blender addon (uvx mcp-for-blender install-addon)
set -u
cd "$(dirname "$0")"
ok(){ echo "  OK   $1"; }; bad(){ echo "  MISS $1"; }
echo "Blender MCP check"
command -v blender >/dev/null && ok "blender $(blender --version 2>/dev/null | head -1)" || bad "blender (brew install --cask blender)"
command -v uvx >/dev/null && ok "uvx $(command -v uvx)" || bad "uv (brew install uv)"
command -v ffmpeg >/dev/null && ok "ffmpeg" || bad "ffmpeg"
[ -f .mcp.json ] && ok ".mcp.json (telemetry off, python 3.11 pinned)" || bad ".mcp.json"
if [ "${1:-}" = "install" ]; then
  echo "Installing addon..."; uvx --python 3.11 mcp-for-blender install-addon
fi
ADD=$(ls "$HOME"/Library/Application\ Support/Blender/*/scripts/addons/blender_mcp.py 2>/dev/null | head -1)
[ -n "$ADD" ] && ok "addon file: $ADD" || bad "addon not installed (run ./setup.sh install)"
if (echo >/dev/tcp/127.0.0.1/9876) 2>/dev/null; then ok "Blender addon server is listening on :9876"
else bad "addon server not running: open Blender, press N, tab 'MCP for Blender', click Connect/Start"; fi
