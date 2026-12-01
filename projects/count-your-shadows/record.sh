#!/bin/bash
# usage: record.sh <out.mp4> <seconds>   (Studio must be in Play). Hides Warp, brings Studio forward, records the 9:16 crop, unhides Warp after.
DIR="$(cd "$(dirname "$0")" && pwd)"
"$DIR/warp.sh" hide >/dev/null; sleep 0.8; open -a RobloxStudio; sleep 1.2
( ffmpeg -v error -y -f avfoundation -pixel_format nv12 -framerate 30 -capture_cursor 0 -i "Capture screen 0:none" -t "$2" \
    -vf "crop=1080:1920:1604:397" -c:v libx264 -preset veryfast -crf 14 -pix_fmt yuv420p "$1" > "${1%.mp4}.log" 2>&1
  "$DIR/warp.sh" show >/dev/null ) &
sleep 1; echo recording
