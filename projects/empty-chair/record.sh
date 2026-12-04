#!/bin/bash
# usage: record.sh <out.mp4> <seconds>   (Studio must be in Play)
# Records Studio's WHOLE viewport (landscape) once; assemble.py cuts the 9:16 Short and the 16:9 long video from it.
# Hides Warp, parks the mouse pointer in the screen corner (it showed in the video), brings Studio forward.
DIR="$(cd "$(dirname "$0")" && pwd)"
VIEW="4096:2008:8:470"   # viewport on screen, stopping above the always-visible Dock (Dock top y 1243 pt = 2486 px; 2026-12-04)
"$DIR/warp.sh" hide >/dev/null; sleep 0.8
osascript -e 'tell application "System Events" to tell process "RobloxStudio" to set value of attribute "AXMinimized" of window 1 to false' >/dev/null 2>&1   # a minimized window renders white (2026-11-26)
osascript -e 'tell application "RobloxStudio" to activate'; sleep 1.5
/Users/macbookm1max/Desktop/youtube/studio/bin/parkmouse
( ffmpeg -v error -y -f avfoundation -pixel_format nv12 -framerate 30 -capture_cursor 0 -i "Capture screen 0:none" -t "$2" \
    -vf "crop=$VIEW" -c:v h264_videotoolbox -b:v 100M -pix_fmt yuv420p "$1" > "${1%.mp4}.log" 2>&1
  "$DIR/warp.sh" show >/dev/null ) &
sleep 1; echo recording
