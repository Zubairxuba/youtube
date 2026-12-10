#!/bin/bash
# usage: vcgrid.sh <capture.mp4> <out.jpg> <story times...>   frames of a video_capture at story times (story start = first non-black frame), 9:16 centre crop
V=$1; OUT=$2; shift 2
S=${S:-$(ffmpeg -i "$V" -vf "scale=32:16,signalstats,metadata=print:key=lavfi.signalstats.YAVG" -f null - 2>&1 | grep -B1 "YAVG=[4-9][0-9]\|YAVG=1[0-9][0-9]" | grep -o "pts_time:[0-9.]*" | head -1 | cut -d: -f2)}
D=$(mktemp -d); i=0
for t in "$@"; do i=$((i+1)); ffmpeg -v error -y -ss $(python3 -c "print($S+$t)") -i "$V" -frames:v 1 -vf "crop=ih*9/16:ih,scale=200:-1" $D/$(printf %02d $i).png; done
ffmpeg -v error -y -pattern_type glob -i "$D/*.png" -vf tile=${#}x1 -frames:v 1 "$OUT"; rm -r $D; echo "story start $S s"
